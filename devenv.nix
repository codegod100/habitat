{ pkgs, ... }:

let
  root = toString ./.;
in

{
  packages = [
    pkgs.bash
    pkgs.go
    pkgs.jq
    pkgs.nodejs
    pkgs.pnpm
    pkgs.tailscale
  ];

  tasks."tailscale:serve" = {
    cwd = root;
    exec = "${pkgs.bash}/bin/bash ${root}/scripts/dev-tailscale-serve.sh";
    before = [
      "devenv:processes:backend"
      "devenv:processes:frontend"
    ];
  };

  processes.backend = {
    cwd = root;
    exec = "${pkgs.bash}/bin/bash ${root}/scripts/dev-backend.sh";
    ready.exec = "${pkgs.curl}/bin/curl -fsS http://127.0.0.1:8000/client-metadata.json >/dev/null";
  };

  processes.frontend = {
    cwd = root;
    after = [ "devenv:processes:backend" ];
    exec = "${pkgs.bash}/bin/bash ${root}/scripts/dev-frontend.sh";
    ready.exec = "${pkgs.curl}/bin/curl -fsS http://127.0.0.1:6000 >/dev/null";
  };

  enterShell = ''
    echo "Habitat dev shell ready"
    echo "Run: devenv up"
    echo
    echo "This shell includes go, node, pnpm, tailscale, and jq."
    echo "Tailscale Serve will be configured automatically before the app starts."
  '';
}
