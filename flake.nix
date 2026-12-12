{
  description = "Instructions, skills, commands, and agent definitions for coding agents";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    prompt-generator = {
      url = "github:nerima-lisp/prompt-generator/v0.1.0";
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
      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = generatorFor system;
          meta.description = "Run prompt-generator: generate or check src against the Markdown";
        };
      });

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          generated = pkgs.runCommand "ai-prompts-generated" { } ''
            ${generatorFor system} check ${self}/src ${self}
            touch $out
          '';
          content = pkgs.runCommand "ai-prompts-content" { nativeBuildInputs = [ pkgs.python3 ]; } ''
            python3 -I ${self}/tests/check.py ${self}
            touch $out
          '';
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
