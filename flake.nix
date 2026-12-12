{
  description = "Instructions, skills, commands, and agent definitions for coding agents";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    prompt-generator = {
      url = "github:nerima-lisp/prompt-generator/f8a56db4150fe21c277e6be3737427725d1d1778";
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
