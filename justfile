set default-list
set script-interpreter := ["nu"]
set shell := ["nu", "-c"]
set default-script
set lazy

deploy *ARGS:
    deploy {{ ARGS }} --no-demarcate-output -- --log-format internal-json o+e>| rom

deploy-ml *ARGS:
    deploy --groups ml {{ ARGS }}

deploy-kits *ARGS:
    deploy --groups kits {{ ARGS }}

[positional-arguments]
deploy-kits-via BUILDER *KITS:
    def main [builder: string, ...kits: string] {
        let nodes = (nix eval --json .#deploy.nodes
            --apply 'builtins.mapAttrs (_: node: { inherit (node) groups hostname sshUser; })'
            | from json)
        let kit_names = ($nodes | items {|name, node| if 'kits' in $node.groups { $name } } | compact)
        let selected = if ($kits | is-empty) { $kit_names } else { $kits | uniq }
        let unknown = ($selected | where {|kit| $kit not-in $kit_names })
        if not ($unknown | is-empty) { error make { msg: $"Unknown kits: ($unknown | str join ', ')" } }

        let builder_store = $"ssh-ng://($builder)"
        for kit in $selected {
            let node = ($nodes | get $kit)
            let profile = (nix build --eval-store auto --store $builder_store --no-link --print-out-paths
                $".#deploy.nodes.($kit).profiles.home.path" | str trim)
            (ssh -- $builder env
                '"NIX_SSHOPTS=-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o GlobalKnownHostsFile=/dev/null"'
                nix copy --no-check-sigs --to $"ssh-ng://($node.sshUser)@($node.hostname)" $profile)
        }

        deploy --targets ...($selected | each {|kit| $".#($kit).home" })
    }

bump-rerun version="stable":
    nix-update --flake --override-filename pkgs/rerun-bin.nix --version="{{ version }}" rerun-bin
