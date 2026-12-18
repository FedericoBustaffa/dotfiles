# Dotfiles

Dotfiles for Arch Linux configuration, including Hyprland.

## TODO

Planning to add more features to make the configuration less dependent on random
third-party components.

## Dotfiles sync

`scripts/dotsync.sh` syncs this repository and the Neovim config in
`~/nvim-config`. Each is committed and pushed separately, so a problem in one
doesn't stop the other. A missing `~/nvim-config` is skipped.

At startup, Hyprland fetches `origin/master` and fast-forwards clean checkouts
of both. It doesn't commit or push local edits at startup.

To also publish tracked edits at logout, enable the optional user service
from a running Hyprland session:

```sh
systemctl --user enable --now "$HOME/dotfiles/scripts/dotfiles-sync.service"
```

The service fetches `origin/master` at desktop login and fast-forwards clean
checkouts. At logout, shutdown, or reboot it commits tracked edits and pushes to
GitHub. Review and stage new files yourself before they can be included. The
service needs non-interactive GitHub SSH access. If the push fails (for example,
when offline or if branches diverge), your commit stays local; reconcile any
divergence and run `~/dotfiles/scripts/dotsync.sh` to retry. No force-pushes.

Check logs with `journalctl --user -u dotfiles-sync.service`.

## Display settings

Open **Super+Space → `> Display settings`**, or run
`python ~/dotfiles/scripts/display-settings.py`. Drag displays to snap them
edge-to-edge, select a resolution and scale, then apply and confirm the layout.
Unconfirmed changes revert automatically.

`~/.config/hypr/monitors.lua` is machine-local and ignored by Git. Fresh
checkouts use Hyprland's automatic display layout until you save one. **Before
pulling the migration on another computer**, back up its existing `monitors.lua`
outside the checkout (Git removes the formerly tracked copy when updating),
then restore it to `~/.config/hypr/monitors.lua` after pulling and running Stow.

For fixed workspace assignments on a workstation, put the rules in the optional,
Git-ignored `~/.config/hypr/workspaces-local.lua`. Display settings does not touch
that file. Leave it absent on a laptop that already manages its own docking and
lid behavior. For example, on a desktop with `DP-2` and `DP-1`:

```lua
for id = 1, 10 do
    hl.workspace_rule({ workspace = tostring(id), monitor = id <= 5 and "DP-2" or "DP-1" })
end
```

## Quickshell

- Bar
  - System
  - Workspaces
  - Clock
  - Calendar
  - Notification
  - Package updates
  - Volume and audio
  - Bluetooth
  - Network
  - Power profiles
  - Battery
  - Power menu
- Network
- Bluetooth
- Notification
- Power profiles
- Volume
- Brightness
- Backlight
- Power menu
- Lock screen

## Neovim

The Neovim configuration lives in its own repository,
[nvim-config](https://github.com/FedericoBustaffa/nvim-config).
`scripts/install.sh` clones it to `~/nvim-config` and links `~/.config/nvim` to
it. The dotfiles sync above covers it too.

On a machine that used the old copy in this repo, run:

```sh
git clone git@github.com:FedericoBustaffa/nvim-config.git ~/nvim-config
ln -sfn ~/nvim-config ~/.config/nvim
```

TODO:

- Better
- Debugger
