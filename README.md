<p align="center">
  <a href="https://deepwiki.com/egorchakov/nix-config"><img src="https://deepwiki.com/badge.svg" alt="Ask DeepWiki"></a>
</p>

> [!TIP]
> Missing patched inputs? Run `tack materialize` (or `nix run nixpkgs#tack -- materialize`).

## NixOS

```nu
nh os switch .
```

```nu
sudo nixos-rebuild switch --refresh --flake github:egorchakov/nix-config
```

## nix-darwin

```nu
nh darwin switch .
```

```nu
sudo nix run nix-darwin/master#darwin-rebuild -- switch --refresh --flake github:egorchakov/nix-config
```

## home-manager

```nu
nh home switch .
```

```nu
nix run home-manager/master -- switch --refresh --flake github:egorchakov/nix-config
```
