{
  lib,
  fetchFromGitHub,
  makeDesktopItem,
  copyDesktopItems,
  buildDotnetModule,
  dotnetCorePackages,
  libusb1,
}:

buildDotnetModule (finalAttrs: {
  pname = "omnircm";
  version = "1.1.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "DefenderOfHyrule";
    repo = "OmniRCM";
    tag = "v${finalAttrs.version}";
    hash = "sha256-u3xeBibPUTepAl3SZpuSI2s4y8pU60zlMCO5p7FHzMQ=";
  };

  projectFile = "./OmniRCM.csproj";
  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;
  nugetDeps = ./deps.json;
  runtimeDeps = [
    libusb1
  ];

  executables = [ "OmniRCM" ];

  nativeBuildInputs = [ copyDesktopItems ];

  installPhase = ''
    runHook preInstall
    runHook dotnetInstallPhase
    runHook postInstall
  '';

  postInstall = ''
    install -Dm644 ${./70-switch.rules} $out/lib/udev/rules.d/70-switch.rules
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "OmniRCM";
      exec = "OmniRCM";
      desktopName = "OmniRCM";
      genericName = "A payload injector for the Nintendo Switch that aims to cover all user platforms.";
      icon = "${finalAttrs.src}/Assets/icon.png";
    })
  ];

  meta = {
    description = "Payload injector for the Nintendo Switch that aims to cover all user platforms.";
    homepage = "https://github.com/DefenderOfHyrule/OmniRCM/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "OmniRCM";
    maintainers = with lib.maintainers; [ hypnoticocelot ];
  };
})
