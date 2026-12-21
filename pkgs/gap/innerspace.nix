{
  stdenv,
  lib,
  fetchurl,
  llvmPackages,
  gnustep-make,
  gnustep-libobjc,
  libblocksruntime,
  wrapGNUstepAppsHook,
  gnustep-back,
  gnustep-base,
  gnustep-gui,
  gorm,
  libx11,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "innerspace";
  version = "0.2.0";

  src = fetchurl {
    url = "http://download.savannah.nongnu.org/releases/gap/InnerSpace-${finalAttrs.version}.tar.gz";
    hash = "sha256-ZBNkLWXEXwhE9d8Erk9+N3HXNeYQD2ggRihGA7LZr5U=";
  };

  postPatch = ''
  grep -rlF '$(GNUSTEP_SYSTEM_ROOT)' --include='GNUmakefile*' . |
    while IFS= read -r f; do
      substituteInPlace "$f" \
        --replace-warn '$(GNUSTEP_SYSTEM_ROOT)/Library/Makefiles' '$(GNUSTEP_MAKEFILES)' \
        --replace-warn '$(GNUSTEP_SYSTEM_ROOT)/Library/Headers' '$(GNUSTEP_SYSTEM_HEADERS)' \
        --replace-warn '$(GNUSTEP_SYSTEM_ROOT)/Library/Libraries' '$(GNUSTEP_SYSTEM_LIBRARIES)' \
        --replace-warn '$(GNUSTEP_SYSTEM_ROOT)' '$(GNUSTEP_SYSTEM_DIR)'
    done

  entryFile="$(grep -l 'NSApplicationMain' *.m | head -n1)"
  if [ -z "$entryFile" ]; then entryFile=InnerSpace.m; fi
  cat >> "$entryFile" <<'EOF'
  #import <AppKit/AppKit.h>
  @implementation NSTextFieldCell (InnerSpaceOldGormCompat)
  - (void) setEchosBullets: (BOOL)flag {}
  - (BOOL) echosBullets
  {
    return YES;
  }
  @end
  EOF
  '';

  nativeBuildInputs = [
    llvmPackages.clang

    gnustep-make
    gnustep-libobjc
    libblocksruntime

    wrapGNUstepAppsHook
  ];

  buildInputs = [
    gnustep-back
    gnustep-base
    gnustep-gui
    libx11
  ];

  buildPhase = ''
  runHook preBuild

  make \
    CC="clang" \
    CXX="clang++" \
    OBJC="clang" \
    LIBRARY_COMBO="ng-gnu-gnu"

  runHook postBuild
  '';

  installPhase = ''
  runHook preInstall

  make install \
    GNUSTEP_LOCAL_APPS="$out/lib/GNUstep/Applications" \
    GNUSTEP_LOCAL_TOOLS="$out/bin" \
    GNUSTEP_LOCAL_LIBRARY="$out/lib/GNUstep" \
    GNUSTEP_LOCAL_HEADERS="$out/include" \
    GNUSTEP_LOCAL_LIBRARIES="$out/lib" \
    GNUSTEP_LOCAL_DOC="$out/share/GNUstep/Documentation" \
    GNUSTEP_LOCAL_DOC_MAN="$out/share/man" \
    GNUSTEP_LOCAL_DOC_INFO="$out/share/info"

  runHook postInstall
  '';

  meta = {
    description = "InnerSpace is a screensaver";
    homepage = "https://gap.nongnu.org/innerspace/index.html";
    license = lib.licenses.gpl2Plus;
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
