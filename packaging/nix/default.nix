# Crucible 0.2.0 for Nix.
#
# The default source is this checkout. Override `src` with a fetchTarball or
# fetchFromGitHub call to build a pinned release, for example:
#
#   nix-build packaging/nix --arg src '(builtins.fetchTarball { ... })'
#
# The project has no runtime dependencies beyond the JDK. Compiling with javac
# instead of Maven keeps the derivation offline and avoids a Maven repository
# hash; the resulting jar has the same dev.sifr.crucible.Main entry point as
# `mvn package`.
{
  pkgs ? import <nixpkgs> { },
  src ? pkgs.lib.cleanSourceWith {
    src = ../..;
    filter = path: type:
      let name = builtins.baseNameOf path;
      in !(builtins.elem name [ ".git" "target" "result" ".crucible" ])
         && !(type == "directory" && name == "sifr-crucible");
  },
}:

let
  jdk = pkgs.jdk25 or pkgs.jdk;
in
pkgs.stdenv.mkDerivation {
  pname = "sifr-crucible";
  version = "0.2.0";

  inherit src;

  nativeBuildInputs = [ jdk ];

  buildPhase = ''
    runHook preBuild

    mkdir -p build/classes
    find src/main/java -name '*.java' -print > build/sources.txt
    javac --release 25 -d build/classes @build/sources.txt
    jar --create --file build/sifr-crucible.jar \
      --main-class dev.sifr.crucible.Main -C build/classes .

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm0644 build/sifr-crucible.jar \
      "$out/share/java/crucible/sifr-crucible.jar"
    install -Dm0755 bin/sifr-crucible "$out/bin/sifr-crucible"
    install -Dm0644 README.md "$out/share/doc/sifr-crucible/README.md"
    install -Dm0644 CHANGELOG.md "$out/share/doc/sifr-crucible/CHANGELOG.md"
    install -Dm0644 LICENSE "$out/share/doc/sifr-crucible/LICENSE"

    runHook postInstall
  '';

  meta = with pkgs.lib; {
    description = "Deterministic local build orchestration for polyglot projects";
    homepage = "https://github.com/Sifr-Dev/Crucible";
    license = licenses.mit;
    platforms = platforms.unix;
    mainProgram = "sifr-crucible";
  };
}
