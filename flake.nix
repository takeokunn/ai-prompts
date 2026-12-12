{
  description = "Instructions, skills, commands, and agent definitions for coding agents";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    prompt-generator = {
      url = "github:nerima-lisp/prompt-generator/cd8d240f646d00188fa7116d2bc7da292586b23d";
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

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
