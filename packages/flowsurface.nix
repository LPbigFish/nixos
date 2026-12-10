{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  fontconfig,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  vulkan-loader,
  wayland,
  xdg-utils,
}:

let
  releases = {
    x86_64-linux = {
      arch = "x86_64";
      hash = "sha256-tRyPD7vb0sAfbqSnsryOFbolE27gXF3O9/2PIUV0WzU=";
    };
    aarch64-linux = {
      arch = "aarch64";
      hash = "sha256-7nbcAlbNNqrg/ztWzIihlIZesC0CNtodIJ3NWWazny4=";
    };
  };

  release =
    releases.${stdenvNoCC.hostPlatform.system}
      or (throw "Flowsurface binaries support only x86_64-linux and aarch64-linux");

  # Iced/winit and wgpu load these libraries at runtime using dlopen.
  runtimeLibraries = [
    fontconfig
    libGL
    libxkbcommon
    vulkan-loader
    wayland
    libx11
    libxcursor
    libxi
    libxrandr
  ];
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "flowsurface-bin";
  version = "0.9.0";

  src = fetchurl {
    url = "https://github.com/flowsurface-rs/flowsurface/releases/download/v${finalAttrs.version}/flowsurface-${release.arch}-linux.tar.gz";
    inherit (release) hash;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    stdenv.cc.cc.lib
  ];

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    tar --no-same-owner -xzf "$src" -C "$out" ./bin ./share

    substituteInPlace "$out/share/applications/com.flowsurface.flowsurface.desktop" \
      --replace-fail 'Exec=flowsurface' "Exec=$out/bin/flowsurface"

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/flowsurface" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibraries}" \
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}"
  '';

  meta = {
    description = "Native desktop charting platform for crypto markets";
    homepage = "https://flowsurface.com";
    downloadPage = "https://github.com/flowsurface-rs/flowsurface/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "flowsurface";
    platforms = builtins.attrNames releases;
  };
})
