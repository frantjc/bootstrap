# bootstrap

Bootstrap Ubuntu linux systems with most of my tooling and games using [`mise bootstrap`](https://mise.jdx.dev/bootstrap.html).

This repository is my global mise config. `~/.config/mise` links to it, so `mise use -g`
and friends write here; commit what they change.

## Set up a machine

```sh
curl https://mise.run | sh
~/.local/bin/mise bootstrap \
  --from https://github.com/frantjc/bootstrap.git \
  --from-dir ~/src/github.com/frantjc/bootstrap \
  --config-dir .
# If using Flatpak, run it again: Flatpak apps need the Flathub remote,
# which can only be added once the first run has installed Flatpak.
mise bootstrap
# Pull in new changes to this repository and apply them.
mise bootstrap --update
```

## Enable extra modules

[`zsh`](conf.d/zsh), [`xdg`](conf.d/xdg), [`git`](conf.d/git) and
[`python`](conf.d/python) always apply. Each other folder in [`conf.d`](conf.d)
is an optional module:

```sh
mise -E dagger bootstrap --save-env
```

Name every extra module you want: `--save-env` remembers the selection in
`miserc.local.toml` for later runs, replacing the one saved before.
See [`mise bootstrap`](https://mise.jdx.dev/bootstrap.html) for the rest.

## Remove a module

Take it out of `env` in `miserc.local.toml`, then:

```sh
mise bootstrap unapply <name>
```

This removes the module's dotfiles, edits and system files. It doesn't
uninstall packages, tools or what its tasks installed. For those:

- apt and snap packages: `sudo apt-get remove`, `sudo snap remove`
- Flatpak apps: `flatpak uninstall --user`
