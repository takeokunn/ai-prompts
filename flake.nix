{
  description = "Instructions, skills, commands, and agent definitions for coding agents";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    prompt-generator = {
      url = "github:nerima-lisp/prompt-generator/71f4864aae866c752ce7efcd8396915a676ce06b";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      prompt-generator,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      generatorFor = system: nixpkgs.lib.getExe prompt-generator.packages.${system}.default;
    in
    {
      packages = forAllSystems (system: {
        default = nixpkgs.legacyPackages.${system}.runCommand "ai-prompts" { } ''
          ${generatorFor system} generate ${self}/src $out
        '';
      });

      # Generating the tree runs every source check, including the rules and phrases in
      # src/project.lisp. The mutants check fails when a seeded defect gets past those checks.
      checks = forAllSystems (system: {
        generate = self.packages.${system}.default;
        mutants = nixpkgs.legacyPackages.${system}.runCommand "ai-prompts-mutants" { } ''
          set -o pipefail
          ${generatorFor system} mutants ${self}/src | tee $out
        '';
        # The unit tests of the eval runner and of its environment wrapper. test_run.py also seeds defects into the decision rule of run.py
        # and fails when the rule's tests let one through.
        test_run = nixpkgs.legacyPackages.${system}.runCommand "ai-prompts-test-run" { } ''
          set -o pipefail
          ${nixpkgs.lib.getExe nixpkgs.legacyPackages.${system}.python3} -I -m unittest discover -v \
            -s ${self}/evals -p 'test_*.py' 2>&1 | tee $out
        '';
        # proofs/README.md. The rules of src/ are translated to Lean data and proven total, free of conflicts, and equal
        # to the decided answers.
        proofs = let pkgs = nixpkgs.legacyPackages.${system}; in pkgs.runCommand "ai-prompts-proofs"
          { nativeBuildInputs = [ pkgs.lean4 pkgs.python3 ]; } ''
          cp ${self}/proofs/{LongRun,Parallel,Landing}.lean .
          python3 -I ${self}/proofs/extract.py ${self}/src >Rules.lean
          cat ${self}/proofs/Policy.body.lean ${self}/proofs/Decided.lean >>Rules.lean
          pids=
          for name in LongRun Parallel Landing Rules; do
            lean -o "$name.olean" "$name.lean" >"$name.out" 2>&1 & pids="$pids $!"
          done
          failed=0
          for pid in $pids; do wait "$pid" || failed=1; done
          cat ./*.out
          [ "$failed" -eq 0 ]
          export LEAN_PATH=$PWD
          lean ${self}/proofs/Audit.lean
          leanchecker LongRun Parallel Landing Rules
          cat ./*.out >$out
        '';
        # The unit tests of the main-compare runner, which runs claude with a fake child instead of a paid one.
        main-compare = nixpkgs.legacyPackages.${system}.runCommand "ai-prompts-main-compare" { } ''
          set -o pipefail
          ${nixpkgs.lib.getExe nixpkgs.legacyPackages.${system}.python3} -I -m unittest discover -v \
            -s ${self}/evals/main-compare -p 'test_run.py' 2>&1 | tee $out
        '';
      });

      apps = forAllSystems (system: {
        eval-prompts = {
          type = "app";
          program = toString (nixpkgs.legacyPackages.${system}.writeShellScript "eval-prompts" ''
            exec ${nixpkgs.lib.getExe nixpkgs.legacyPackages.${system}.python3} ${self}/evals/run.py \
              --tree ${self.packages.${system}.default}/claude-code --cases ${self}/evals "$@"
          '');
        };
        # The sandbox of `nix flake check` has no network, so CI runs this beside it. Some publishers
        # reject lychee's default user agent with 403.
        check-links = {
          type = "app";
          program = toString (
            nixpkgs.legacyPackages.${system}.writeShellScript "check-links" ''
              exec ${nixpkgs.lib.getExe nixpkgs.legacyPackages.${system}.lychee} --no-progress --max-retries 2 \
                --user-agent curl/8 '${self.packages.${system}.default}/claude-code/**/*.md'
            ''
          );
        };
      });

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
