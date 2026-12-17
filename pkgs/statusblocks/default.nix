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
  version = "2.0.1";

  src = fetchgit {
    url = "https://github.com/le0flo/statusblocks";
    tag = finalAttrs.version;
    hash = "sha256-UEzz/L5jm7HkEoVRS/CEkAa2BV1m3/QenTZF+Wd/aPA=";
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
