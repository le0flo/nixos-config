{
  lib,
  stdenv,
  fetchgit,
  zig_0_17,
}:

let
  zig = zig_0_17;
in stdenv.mkDerivation (finalAttrs: {
  pname = "statusblocks";
  version = "1.1.1";

  src = fetchgit {
    url = "https://github.com/le0flo/statusblocks";
    tag = finalAttrs.version;
    hash = "sha256-QtJ0e3A1dOhfKR2+3vhFWihb5rUHZR4vOLfun74w8bw=";
  };

  nativeBuildInputs = [ zig ];

  zigBuildFlags = [ "-Doptimize=ReleaseSafe" ];

  meta = {
    description = "Minimal resource status fetcher";
    homepage = "https://github.com/le0flo/statusblocks";
    license = lib.licenses.gpl3;
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
