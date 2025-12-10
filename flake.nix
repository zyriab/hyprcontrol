{
  description = "Hyprcontrol dev env";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages."x86_64-linux";
    in
    {
      devShells."x86_64-linux".default = pkgs.mkShell {
        buildInputs = with pkgs; [
          gcc
          meson
          ninja
          pkg-config
          wireplumber
          llvm

          # Linting and formatting
          clang-tools # provides clang-format, clang-tidy
          cppcheck

          # Version control
          git

          # UI
          gtk4
          gtk4-layer-shell
        ];

        shellHook = ''
          # Aliases for common tasks
          alias fmt='clang-format -i src/*.c src/*.h 2>/dev/null || true'
          alias lint='clang-tidy src/*.c -- $(pkg-config --cflags gtk4 gtk4-layer-shell-0)'
          alias check='cppcheck --enable=all --suppress=missingIncludeSystem src/'
          alias build='meson compile -C build'
          alias run='./build/hyprcontrol'

          echo ""
          echo "Hyprcontrol development environment loaded!"
          echo ""
          echo "Available tools:"
          echo "  - GCC $(gcc --version | head -n1 | cut -d' ' -f4)"
          echo "  - Meson $(meson --version)"
          echo "  - clang-tidy $(clang-tidy --version | head -n1 | cut -d' ' -f4)"
          echo ""
          echo "💡 Quick commands:"
          echo "  - meson setup build   # Set up build (first time)"
          echo "  - build               # Compile the project"
          echo "  - run                 # Run the binary"
          echo "  - fmt                 # Format all code"
          echo "  - lint                # Run linter"
          echo "  - check               # Static analysis"
          echo ""
        '';
      };
    };
}
