{
  description = "X-Moto dev environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (
        pkgs:
        let
          llvm = pkgs.llvmPackages;

          mkDevShell =
            stdenv: debugger:
            pkgs.mkShell.override { inherit stdenv; } {
              inputsFrom = [ pkgs.xmoto ];
              hardeningDisable = [ "fortify" ];

              packages = [
                pkgs.ccache
                pkgs.ninja
                pkgs.valgrind
                llvm.clang-tools
                debugger
              ];
            };
        in
        {
          default = mkDevShell pkgs.stdenv pkgs.gdb;
          clang = mkDevShell llvm.stdenv llvm.lldb;
        }
      );
    };
}
