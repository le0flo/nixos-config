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
  version = "2.0.0";

  src = fetchgit {
    url = "https://github.com/le0flo/statusblocks";
    tag = finalAttrs.version;
    hash = "sha256-JOm9prV8uv+sdhG6MJUOF5bfIiXzEHTEzXSw1l2KCs4=";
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
