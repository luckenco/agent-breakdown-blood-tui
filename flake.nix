{
  description = "Pure-Blood terminal dashboard for analyzing AI coding agent usage across local harnesses";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    blood-src = {
      url = "github:anomalyco/blood/2d107f137191b2c89b36998034017627a48fbf34";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      blood-src,
      ...
    }:
    let
      bloodVersion = "0.0.19";
      bloodTarballs = {
        aarch64-darwin = {
          file = "blood-${bloodVersion}-macos-arm64.tar.gz";
          hash = "sha256-fLtV2uWdciTi0fscaiBKTTYBBcJY96ig5GNjfO2SISg=";
        };
        x86_64-linux = {
          file = "blood-${bloodVersion}-linux-x86_64.tar.gz";
          hash = "sha256-HtnBoi8mpd4EkBoM0qxOXchvx03BFRIx0wzAH4ihucg=";
        };
        aarch64-linux = {
          file = "blood-${bloodVersion}-linux-arm64.tar.gz";
          hash = "sha256-JI0XnE1CwjigWrhQi13iye4yeCKQUyJ06AVjk+RtHpA=";
        };
      };
      systems = builtins.attrNames bloodTarballs;
      forAllSystems = nixpkgs.lib.genAttrs systems;
      mkPackage =
        pkgs:
        let
          inherit (pkgs) lib;
          system = pkgs.stdenv.hostPlatform.system;
          tarball = bloodTarballs.${system};
          bloodTarball = pkgs.fetchurl {
            url = "https://github.com/anomalyco/blood/releases/download/v${bloodVersion}/${tarball.file}";
            inherit (tarball) hash;
          };
        in
        pkgs.clangStdenv.mkDerivation {
          pname = "agent-breakdown-blood-tui";
          version = "0.1.0";

          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.fileFilter (f: f.hasExt "blood") ./.;
          };

          nativeBuildInputs = [
            pkgs.gnutar
            pkgs.gzip
            pkgs.gnused
          ];

          dontConfigure = true;
          # Preserve Blood's built-in ad-hoc Mach-O signature on macOS.
          dontFixup = true;

          buildPhase = ''
            runHook preBuild

            mkdir -p "$TMPDIR/blood-toolchain" "$TMPDIR/home" "$TMPDIR/cache" "$TMPDIR/ws/app" "$TMPDIR/ws/pkg/ui"
            tar -xzf "${bloodTarball}" -C "$TMPDIR/blood-toolchain"

            cp *.blood "$TMPDIR/ws/app/"
            sed -i 's/, source: \.Blood//g' "$TMPDIR/ws/app/package.blood"

            for p in ansi bsqlite fuzzy terminal time tui; do
              cp -R "${blood-src}/pkg/$p" "$TMPDIR/ws/pkg/$p"
            done
            for p in doc tokens; do
              cp -R "${blood-src}/pkg/ui/$p" "$TMPDIR/ws/pkg/ui/$p"
            done
            chmod -R u+w "$TMPDIR/ws/pkg"

            cat > "$TMPDIR/ws/workspace.blood" <<'EOF'
            Workspace {
              members: [
                "app",
                "pkg/ansi",
                "pkg/bsqlite",
                "pkg/fuzzy",
                "pkg/terminal",
                "pkg/time",
                "pkg/tui",
                "pkg/ui/doc",
                "pkg/ui/tokens",
              ]
            }
            EOF

            export HOME="$TMPDIR/home"
            export XDG_CACHE_HOME="$TMPDIR/cache"
            export BLOOD_CC="${pkgs.clangStdenv.cc}/bin/clang"
            (cd "$TMPDIR/ws" && "$TMPDIR/blood-toolchain/blood" build agent_breakdown_blood_tui.main --release -o "$TMPDIR/agent-breakdown")

            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall

            install -Dm755 "$TMPDIR/agent-breakdown" "$out/bin/agent-breakdown"

            runHook postInstall
          '';

          meta = {
            description = "Pure-Blood terminal dashboard for analyzing AI coding agent usage across local harnesses";
            homepage = "https://github.com/luckenco/agent-breakdown-blood-tui";
            mainProgram = "agent-breakdown";
            inherit platforms;
          };
        };
      platforms = systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          pkg = mkPackage pkgs;
        in
        {
          default = pkg;
          agent-breakdown = pkg;
          agent-breakdown-blood-tui = pkg;
        }
      );

      overlays.default = final: _prev: {
        agent-breakdown = mkPackage final;
      };
    };
}
