{
  lib,
  bun,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
  runtimeShell,
}:

buildNpmPackage (finalAttrs: {
  pname = "degoog";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "degoog-org";
    repo = "degoog";
    tag = finalAttrs.version;
    hash = "sha256-bO0JoA5/gw43Y6B1CwZaFo8IJlwyn9yVgTktlDnjpF8=";
  };

  nativeBuildInputs = [
    bun
  ];

  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-lJbRfRFOL884oMN/87TiKUe3G0rRxlaXBpFNrDhiZTU=";

  postInstall = ''
    # Built client assets are gitignored, so npm pack omits them; copy them in.
    cp -r src/public/. $out/lib/node_modules/degoog/src/public/

    mkdir -p $out/bin
    cat > $out/bin/degoog <<EOF
    #!${runtimeShell}
    export DEGOOG_DATA_DIR="\''${DEGOOG_DATA_DIR:-\''${XDG_DATA_HOME:-\$HOME/.local/share}/degoog}"
    mkdir -p "\$DEGOOG_DATA_DIR"
    cd $out/lib/node_modules/degoog
    exec ${lib.getExe bun} run start "\$@"
    EOF
    chmod +x $out/bin/degoog
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Search engine aggregator with a comprehensive plugin/extension system";
    homepage = "https://github.com/degoog-org/degoog";
    license = lib.licenses.agpl3Only;
    mainProgram = "degoog";
    maintainers = with lib.maintainers; [
      cybardev
    ];
    platforms = with lib.platforms; linux ++ darwin;
  };
})
