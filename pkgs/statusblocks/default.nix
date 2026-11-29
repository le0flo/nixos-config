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
  version = "1.0.2";

  src = fetchgit {
    url = "https://github.com/le0flo/statusblocks";
    tag = finalAttrs.version;
    hash = "sha256-N0xVfMo+JZ3qEJuuYkMBulGRT2z3dIe0n7d37BEMSWA=";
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
