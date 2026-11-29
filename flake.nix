{
  description = "godot-cpp-template - Godot + C++23 / CMake / Ninja development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      devShells.${system}.default = (pkgs.mkShell.override { stdenv = pkgs.clangStdenv; }) {
        packages = with pkgs; [
          godot

          # C++ backend
          python3
          cmake
          ninja
          pkg-config

          # Debugging
          lldb

          # Basic tools
          git
          just
        ];

        shellHook = ''
          echo "godot-cpp-template development shell"
          echo "Godot: $(godot --version)"
          echo "Clang: $(clang --version | head -n1)"
        '';
      };
    };
}
