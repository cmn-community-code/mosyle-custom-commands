{
  pkgs,
  lib,
  options,
  ...
}:

let
  devPackages = [
    pkgs.mdbook
    pkgs.mdbook-linkcheck2
    pkgs.git
    pkgs.just
    pkgs.shellcheck
    pkgs.jq
    pkgs.gh
    pkgs.kb-check
  ];

  languagePackages = lib.unique (
    lib.concatMap (definition: definition.value) (
      lib.filter (
        definition: lib.hasInfix "/modules/languages/" definition.file
      ) options.packages.definitionsWithLocations
    )
  );

  printPackages = title: ps: ''
    echo "${title}:"
    ${lib.concatMapStringsSep "\n" (
      p: ''printf "    %-28s %s\n" "${lib.getName p}" "${lib.getVersion p}"''
    ) (lib.sort (a: b: lib.toLower (lib.getName a) < lib.toLower (lib.getName b)) ps)}
    echo ""
  '';
in
{
  name = "cmn-installer";

  packages = devPackages;

  cachix.pull = [ "definedonce" ];

  languages = {
    javascript = {
      enable = true;
      package = pkgs.nodejs;
      bun.enable = true;
    };
  };

  enterShell = ''
    ${printPackages "Development packages" devPackages}
    ${printPackages "Language packages" languagePackages}
  '';
}
