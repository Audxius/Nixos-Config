# overlays/unityhub.nix
final: prev: {
  unityhub = prev.unityhub.overrideAttrs (old: {
    # wrap the final binary so every child dotnet inherits the var
    postFixup = (old.postFixup or "") + ''
      wrapProgram $out/bin/unityhub \
        --set DOTNET_SYSTEM_GLOBALIZATION_INVARIANT 1
    '';
  });
}
