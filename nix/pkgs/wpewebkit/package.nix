{
  lib,
  clangStdenv,
  fetchurl,
  bison,
  cmake,
  gettext,
  glib,
  gperf,
  ninja,
  perl,
  pkg-config,
  python3,
  ruby,
  unifdef,
  fontconfig,
  freetype,
  harfbuzzFull,
  icu,
  lcms2,
  libdrm,
  libepoxy,
  libgbm,
  libGL,
  libgcrypt,
  libgpg-error,
  libinput,
  libjpeg,
  libpng,
  libsoup_3,
  libtasn1,
  libwebp,
  libxkbcommon,
  libxml2,
  sqlite,
  udev,
  zlib,
}:

# WPE WebKit for a kiosk: only WPEPlatform's DRM and headless platforms, without media, a11y, sandbox or dev tooling.
clangStdenv.mkDerivation (finalAttrs: {
  pname = "wpewebkit";
  version = "2.54.3";

  outputs = [
    "out"
    "dev"
  ];

  # The GTK tarball has no OptionsWPE.cmake, so WPE needs its own release tarball.
  src = fetchurl {
    url = "https://wpewebkit.org/releases/wpewebkit-${finalAttrs.version}.tar.xz";
    hash = "sha256-eHr9Mq4j6sBhYhRlOQ9EpGLodKnrq6C2VSHXI3+opeQ=";
  };

  # The DRM seat drops absolute pointer motion, which only QEMU's tablet sends. The boards' FT5206s send touch events.
  patches = [ ./drm-absolute-pointer.patch ];

  nativeBuildInputs = [
    bison
    cmake
    gettext
    glib
    gperf
    ninja
    perl
    pkg-config
    python3
    ruby
    unifdef
  ];

  buildInputs = [
    fontconfig
    freetype
    harfbuzzFull
    icu
    lcms2
    libdrm
    libepoxy
    libgbm
    libGL
    libgcrypt
    libgpg-error
    libinput
    libjpeg
    libpng
    libtasn1
    libwebp
    libxkbcommon
    libxml2
    sqlite
    udev
    zlib
  ];

  propagatedBuildInputs = [
    glib
    libsoup_3
  ];

  cmakeFlags = [
    "-DPORT=WPE"
    "-DENABLE_BUBBLEWRAP_SANDBOX=OFF"
    "-DENABLE_DOCUMENTATION=OFF"
    "-DENABLE_GAMEPAD=OFF"
    "-DENABLE_INTROSPECTION=OFF"
    "-DENABLE_JOURNALD_LOG=OFF"
    "-DENABLE_PDFJS=OFF"
    "-DENABLE_SPELLCHECK=OFF"
    "-DENABLE_WEBDRIVER=OFF"
    "-DENABLE_WPE_LEGACY_API=OFF"
    "-DENABLE_WPE_PLATFORM_WAYLAND=OFF"
    "-DENABLE_XSLT=OFF"
    "-DUSE_ATK=OFF"
    "-DUSE_AVIF=OFF"
    "-DUSE_GSTREAMER=OFF"
    "-DUSE_JPEGXL=OFF"
    "-DUSE_LIBBACKTRACE=OFF"
    "-DUSE_LIBHYPHEN=OFF"
    "-DUSE_SYSPROF_CAPTURE=OFF"
    "-DUSE_WOFF2=OFF"
  ];

  postPatch = ''
    patchShebangs .
  '';

  requiredSystemFeatures = [ "big-parallel" ];

  meta = {
    description = "Web content rendering engine, WPE port";
    homepage = "https://wpewebkit.org/";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.linux;
  };
})
