# hypr-dots

A monochrome Hyprland desktop on Arch. Two monitors, one of them portrait, on the NVIDIA proprietary driver.

No color anywhere except where something is wrong. Borders, bar, launcher, and lock screen are all greys; the only hues in the whole setup are the warning and critical states in waybar, which is the point — if you see color, look at it.

## What's here

| | |
|---|---|
| `hypr/hyprland.conf` | monitors, keybinds, workspace pinning, animation curves |
| `hypr/hyprlock.conf` `hypridle.conf` `hyprpaper.conf` | lock, idle, wallpaper |
| `hypr/scripts/genwall.py` | generates the wallpapers (below) |
| `hypr/scripts/focuslog.sh` | logs one CSV row per window-focus change |
| `waybar/` | bar config and CSS |
| `kitty` `mako` `wofi` | terminal, notifications, launcher |
| `.local/bin/auto-brightness` | monitor brightness from solar elevation |

## Install

```sh
git clone https://github.com/MooseGrimm/hypr-dots ~/dev/hypr-dots
cd ~/dev/hypr-dots
./install.sh
python .config/hypr/scripts/genwall.py
hyprctl reload
```

The real files stay in the repo and `install.sh` symlinks them into `$HOME`, so editing `~/.config/hypr/hyprland.conf` edits the repo copy and `git status` sees it. Anything already sitting at a target path is moved to `<path>.bak` first. Running it twice is safe — a target that already points into the repo is skipped, so a second run creates no new backups.

Install against a throwaway tree instead of your live `$HOME`:

```sh
DOTFILES_HOME=/tmp/fake-home ./install.sh
```

## Read this before using it as-is

**Monitors are hardcoded.** `hyprland.conf` opens with a 3440x1440 ultrawide at 165Hz and a 2560x1440 rotated portrait beside it. Change those two lines first or you get the fallback `preferred, auto` behavior. Workspaces 1-5 are pinned to `DP-1` and 6-9 to `DP-2`; on one monitor, delete the `workspace =` block.

**The NVIDIA lines are load-bearing on that driver and useless otherwise.** `no_hardware_cursors = true` is there because the cursor flickers and vanishes without it on the proprietary stack. If you're on AMD or nouveau, drop the `env = ` block and the `cursor { }` block.

**Wallpapers.** A 1920x1080 placeholder ships in `hypr/wallpapers/` and both `hyprpaper.conf` and `hyprlock.conf` point at it, so a fresh clone has a wallpaper on first login. For your own resolutions run `genwall.py`, which builds an SVG and converts it with `rsvg-convert` (Arch: `librsvg`) into `~/Pictures/Wallpapers`. Sizes are the last two lines of the script; edit them, then repoint the two configs. There are no gradients in it on purpose: between `#0a0a0a` and `#1a1a1a` there aren't enough 8-bit steps for a smooth ramp, so a large soft gradient posterizes into visible bands. Flat fills and hairlines only.

**`auto-brightness` needs wiring.** It computes solar elevation with the NOAA algorithm and sets monitor brightness from it. Here it runs on a systemd user timer every 10 minutes; that unit isn't in this repo, so add your own timer or a cron entry.

**Plugins.** The overview binds (`SUPER+Tab`) need [gloview](https://github.com/gloriouslyunfinished/gloview) via `hyprpm`. Without it those three binds do nothing and the rest is unaffected. The clipboard binds need `cliphist` and `wl-clipboard`.

## Notes worth keeping

Two things in here cost more to find than they look:

The waybar `temperature` module **ignores a `states` block**. It loads clean, logs nothing, and the label just stays grey — verified by setting `critical` to 38 while the sensor read 43°C. So temperature gets a single `critical-threshold` while cpu, memory, and disk get two-tier `states`. Related: `hwmon` numbering shuffles across reboots, so the config uses the absolute PCI path instead.

Per-app opacity is commented out at the bottom of `hyprland.conf` rather than deleted. Hyprland fades the entire window including text and images, so an Electron app at `0.75` becomes hard to read. Kitty does background-only transparency properly and is set to `0.80` there instead.
