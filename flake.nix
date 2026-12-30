{
  description = "steuerFlow: Mermaid-Flussdiagramme fuer Steuerzahler";

  inputs = {
    nullkomma.url = "https://flakehub.com/f/dataheld/nullkomma/0.1.*";
    nixpkgs.follows = "nullkomma/nixpkgs";
    maxheld = {
      url = "https://flakehub.com/f/dataheld/maxheld/0.1.*";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.nullkomma.lib.mkFlake { inherit inputs; } {
      nullkomma.brand = inputs.maxheld;
      nullkomma.quarto.enable = true;
      nullkomma.quarto.brand.enable = true;
      nullkomma.cloudflareSite = {
        enable = true;
        domain = "maxheld.de";
        name = "steuerflow";
      };
      nullkomma.privacy = {
        title = "Datenschutz";
        languages = [
          {
            code = "de";
            label = "Deutsch";
          }
        ];
      };
      # Adopts the Worker deployed before cloudflare_worker;
      # drop after one deploy.
      perSystem.terranix.terranixConfigurations.deploy.modules = [
        {
          import = [
            {
              to = "cloudflare_worker.site";
              id = "\${var.account_id}/steuerflow";
            }
          ];
        }
      ];
      # typos only supports English, not the site's German prose and node names.
      perSystem.treefmt.settings.formatter.typos.excludes = [
        "index.qmd"
        "diagrams/*.mmd"
      ];
    };
}
