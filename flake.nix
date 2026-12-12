{
  description = "Instructions, skills, commands, and agent definitions for coding agents";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    prompt-generator = {
      url = "github:nerima-lisp/prompt-generator/4e4e507358d74e78e09d8206954afe51f5fb5e31";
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
      # src/project.lisp.
      checks = forAllSystems (system: {
        generate = self.packages.${system}.default;
      });

      # The sandbox of `nix flake check` has no network, so CI runs this beside it. Some publishers
      # reject lychee's default user agent with 403.
      apps = forAllSystems (system: {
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
