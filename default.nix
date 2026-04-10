{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  imagemagick,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libGL,
  libnotify,
  libpulseaudio,
  libsecret,
  libxkbcommon,
  nspr,
  nss,
  pango,
  udev,
  vulkan-loader,
  libx11,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxtst,
  libxcb,
  vips,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pencil";
  version = "1.1.48";

  src = fetchurl {
    url = "https://www.pencil.dev/download/Pencil-linux-x64.tar.gz";
    hash = "sha256-ROm4J5lYqEw6On+vwI+94F6WqoA7Hn7F1YNVG3kGhpM=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    imagemagick
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libgbm
    libGL
    libnotify
    libpulseaudio
    libsecret
    libxkbcommon
    nspr
    nss
    pango
    udev
    vulkan-loader
    libx11
    libxscrnsaver
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxtst
    libxcb
    vips
  ];

  sourceRoot = "Pencil-${finalAttrs.version}-linux-x64";

  desktopItems = [
    (makeDesktopItem {
      name = "pencil";
      desktopName = "Pencil";
      comment = "Collaborative design and prototyping app";
      exec = "pencil %U";
      icon = "pencil";
      categories = [
        "Graphics"
        "Office"
      ];
      startupWMClass = "Pencil";
    })
  ];

  dontConfigure = true;
  dontBuild = true;

  autoPatchelfIgnoreMissingDeps = [
    "libvips-cpp.so.8.17.3"
    "libc.musl-x86_64.so.1"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/libexec/pencil $out/share/icons/hicolor/512x512/apps
    cp -r ./* $out/libexec/pencil/
    chmod 4755 $out/libexec/pencil/chrome-sandbox || true
    ln -s $out/libexec/pencil/pencil $out/bin/pencil-unwrapped

    if [ -f $out/libexec/pencil/resources/app.asar.unpacked/out/assets/icon.png ]; then
      icon_src=$out/libexec/pencil/resources/app.asar.unpacked/out/assets/icon.png
    else
      icon_src=$(find $out/libexec/pencil -path '*/icon.png' | head -n 1)
    fi

    if [ -n "$icon_src" ]; then
      convert "$icon_src" -resize 512x512 $out/share/icons/hicolor/512x512/apps/pencil.png
    fi

    makeWrapper $out/libexec/pencil/pencil $out/bin/pencil \
      --add-flags "--enable-features=UseOzonePlatform --ozone-platform-hint=auto" \
      --prefix XDG_DATA_DIRS : "$out/share"

    runHook postInstall
  '';

  meta = with lib; {
    description = "Collaborative GUI design and prototyping app";
    homepage = "https://www.pencil.dev/";
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
    license = licenses.unfreeRedistributable;
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "pencil";
  };
})
