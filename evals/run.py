import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile


def case_name(value):
    if not re.fullmatch(r'[A-Za-z0-9_-]+', value):
        raise argparse.ArgumentTypeError('case must be an exact name without glob characters')
    return value


def arguments():
    parser = argparse.ArgumentParser()
    parser.add_argument('--tree', required=True)
    parser.add_argument('--cases', required=True)
    parser.add_argument('--against')
    parser.add_argument('--runs', type=int)
    parser.add_argument('--max-cost-usd', type=float, default=5)
    parser.add_argument('--model', default='claude-sonnet-5-5')
    parser.add_argument('--judge-model', default='claude-sonnet-5-5')
    parser.add_argument('--case', type=case_name)
    return parser.parse_args()


def base_tree(revision):
    root = Path.cwd()
    marker = root / '.jj' / 'repo'
    if marker.is_file():
        store = (marker.parent / marker.read_text().strip() / 'store').resolve()
        git_dir = (store / (store / 'git_target').read_text().strip()).resolve()
    else:
        git_dir = Path(subprocess.check_output(['git', 'rev-parse', '--absolute-git-dir'], text=True).strip())
    commit = subprocess.check_output(['git', f'--git-dir={git_dir}', 'rev-parse', '--verify', revision + '^{commit}'], text=True).strip()
    output = subprocess.check_output(['nix', 'build', '--no-link', '--print-out-paths', f'git+file://{git_dir}?rev={commit}'], text=True).strip()
    return Path(output) / 'claude-code'


def run(tree, cases, output, args, mode, budget):
    with tempfile.TemporaryDirectory(prefix='eval-plugin-') as temporary:
        plugin = Path(temporary) / 'plugin'
        shutil.copytree(tree, plugin)
        plugin.chmod(0o755)
        shutil.copytree(cases, plugin / 'evals')
        manifest = plugin / '.claude-plugin'
        manifest.mkdir(exist_ok=True)
        (manifest / 'plugin.json').write_text('{"name":"ai-prompts-eval"}\n')
        command = ['claude', 'plugin', 'eval', str(plugin), '--ablation', mode,
                   '--no-publish', '--trust-plugin', '--scaffold', '--threshold', '0',
                   '--max-cost-usd', str(budget), '--model', args.model,
                   '--judge-model', args.judge_model, '--output-dir', str(output)]
        if args.runs is not None:
            command += ['--runs', str(args.runs)]
        if args.case:
            command += ['--case', args.case]
        if args.case != 'control':
            command += ['--allow-tools', 'Bash', 'Write', 'Edit']
        result = subprocess.run(command)
    path = output / 'aggregate-result.json'
    if not path.exists():
        raise RuntimeError(f'eval exited {result.returncode} without {path}')
    data = json.loads(path.read_text())
    if not data.get('cases'):
        raise RuntimeError('eval returned no cases')
    invalid = bool(result.returncode or data.get('partial'))
    if invalid:
        print(f'eval exited {result.returncode}; partial={data.get("partial")} reason={data.get("partialReason")}', file=sys.stderr)
    for case in data['cases']:
        arms = case.get('arms', {})
        expected = ['with', 'without'] if mode == 'with-without' else ['with']
        for arm in expected:
            runs = arms.get(arm, [])
            if len(runs) != (args.runs if args.runs is not None else case['runsPerCase']):
                print(f'{case["name"]}: missing runs in {arm}', file=sys.stderr)
                invalid = True
            for index, item in enumerate(runs, 1):
                print(f'{case["name"]} {arm} {index}: error={item.get("error")} score={item.get("score")}')
                if item.get('error') is not None or item.get('aborted') or item.get('skippedPaidGraders'):
                    invalid = True
    if invalid:
        raise RuntimeError('one or more runs failed or are missing; scores are not comparable')
    return data


def main():
    args = arguments()
    if args.max_cost_usd <= 0 or (args.runs is not None and not 1 <= args.runs <= 50):
        raise ValueError('cost must be positive and runs must be between 1 and 50')
    output = Path(tempfile.mkdtemp(prefix='eval-prompts-results-')).resolve()
    print(f'model={args.model} judge={args.judge_model} output={output}', flush=True)
    trees = [base_tree(args.against)] * 2 + [Path(args.tree)] if args.against else [Path(args.tree)]
    results = []
    spent = 0.0
    for index, tree in enumerate(trees):
        remaining = args.max_cost_usd - spent
        if remaining <= 0:
            raise RuntimeError('cost ceiling reached before next invocation')
        data = run(tree, args.cases, output / str(index + 1), args, 'none' if args.against else 'with-without', remaining)
        results.append({case['name']: case['aggregates'] for case in data['cases']})
        spent += data['costUsd']
    if args.against:
        if not all(set(result) == set(results[0]) for result in results):
            raise RuntimeError('case sets differ between invocations')
        print('case\tbase A\tbase B\tA/A noise\thead\thead - A')
        for name in results[0]:
            a, b, head = (result[name]['score'] for result in results)
            print(f'{name}\t{a:.3f}\t{b:.3f}\t{abs(a-b):.3f}\t{head:.3f}\t{head-a:+.3f}')
    else:
        for name, result in results[0].items():
            print(f'{name}: with={result["score"]:.3f} without={result["scoreWithout"]:.3f} delta={result["delta"]:+.3f}')
    print(f'estimated cost: ${spent:.4f}')


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, RuntimeError, subprocess.CalledProcessError) as error:
        print(f'eval-prompts: {error}', file=sys.stderr)
        sys.exit(1)
