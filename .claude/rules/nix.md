# Nix: declarative only

Everything on this machine comes from this flake. Never change it imperatively.

- **Never use `nix profile install`, `nix-env -i` or `nix-channel`**, even when upstream docs say to (devenv's getting-started guide does). A profile install is locked to the nixpkgs it was installed from: it never updates, and because `~/.nix-profile/bin` comes before `/etc/profiles/per-user/*/bin` on PATH, it hides the newer copy from the config. That happened with devenv.
- **To install a tool**, add it to the config: `home.packages` in the matching `modules/home/*.nix` for user tools, `environment.systemPackages` in `modules/system/` for system-wide ones. The user rebuilds with `rebuild`.
- **To try a tool once**, use `nix shell nixpkgs#foo` or `nix run nixpkgs#foo`. They install nothing.
- **Channels are disabled** (`nix.channel.enable = false` in `modules/system/default.nix`). Don't bring them back. `<nixpkgs>` resolves to the flake's nixpkgs.
- `nix profile list` should stay empty. If something shows up there, tell the user rather than leaving it.
