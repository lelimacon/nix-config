# Malloy CLI (https://github.com/malloydata/malloy-cli), from npm.
# The npm package bundles everything into `dist/index.js` except DuckDB's native
# binding, which npm installs as a per-platform optional dependency.
{
  pkgs,
}:
let
  version = "0.0.59";
  duckdbVersion = "1.5.5-r.4"; # from the package's `optionalDependencies`.

  duckdbBindings =
  {
    aarch64-darwin = { platform = "darwin-arm64"; hash = "sha256-1WP0AT4OEwMlW50tpj8DcIbB9yFIerOf2eE0nojauBQ="; };
    aarch64-linux = { platform = "linux-arm64"; hash = "sha256-9cXiiV8Xzo9oYy54SMKniov6+XCd/bhsCpZ1A1trz98="; };
    x86_64-linux = { platform = "linux-x64"; hash = "sha256-/XMWOs9PCSoOHPfa6e8wS3e+jewh1hXsUMC3H4c5SvY="; };
  };
  binding = duckdbBindings.${pkgs.stdenv.hostPlatform.system};
  bindingName = "@duckdb/node-bindings-${binding.platform}";
in
pkgs.stdenv.mkDerivation
{
  pname = "malloy-cli";
  inherit version;

  src = pkgs.fetchzip
  {
    url = "https://registry.npmjs.org/@malloydata/cli/-/cli-${version}.tgz";
    hash = "sha256-7uAu5QSIvXnd1hSyXF0RneL0NF5X/CmsXWeuU8nCyKs=";
  };

  duckdb = pkgs.fetchzip
  {
    url = "https://registry.npmjs.org/${bindingName}/-/node-bindings-${binding.platform}-${duckdbVersion}.tgz";
    inherit (binding) hash;
  };

  nativeBuildInputs = [ pkgs.makeWrapper ]
    ++ pkgs.lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.autoPatchelfHook;
  buildInputs = pkgs.lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.stdenv.cc.cc.lib;

  installPhase =
  ''
    runHook preInstall

    lib=$out/lib/malloy-cli
    mkdir -p $lib/node_modules/@duckdb
    cp -r dist package.json $lib/
    cp -r $duckdb $lib/node_modules/${bindingName}
    chmod -R u+w $lib/node_modules

    # `--no-deprecation` hides a `punycode` warning from a bundled dependency.
    makeWrapper ${pkgs.nodejs}/bin/node $out/bin/malloy-cli \
      --add-flags "--no-deprecation $lib/dist/index.js"

    runHook postInstall
  '';
}
