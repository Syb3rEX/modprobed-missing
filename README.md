# modprobed-missing

Find and record the drivers your `localmodconfig` kernel is missing, so the next build has them.

## The problem

[modprobed-db](https://github.com/graysky2/modprobed-db) keeps a list of every kernel module
that was ever **loaded** on your machine, and `make LSMOD=<list> localmodconfig` builds a
kernel with only those modules. That makes custom kernels (Xanmod, Zen, CachyOS, your own)
build several times faster.

The catch: once you run such a kernel, the drivers it left out are simply gone. Plug in a
device it has no driver for and nothing happens: no error, no log, and modprobed-db can't
record a module that never loaded. Drivers that your distribution's kernel has **built in**
(not as modules) are never recorded either, so a custom kernel that builds them as modules
silently drops them.

## What modprobed-missing does

Every device the kernel sees publishes an ID (its `modalias`), even when no driver claims it.
modprobed-missing takes each device that has no driver, looks its ID up in the module
catalogue of a **full kernel installed alongside** (e.g. Arch's stock `linux`), and if the
running kernel has no driver for it, adds the module name to modprobed-db's list and shows a
desktop notification. Rebuild your kernel and the device works.

It changes nothing but that list: no modules are loaded, nothing runs as root.

## Requirements

- `modprobed-db`, with its list already populated (`modprobed-db store`)
- a full kernel installed next to your custom one; it is only used as a catalogue and never
  has to be booted. modprobed-missing picks the installed kernel with the most modules, or
  use `-k <version>`
- `kmod` (`modprobe`, `modinfo`); `notify-send` (libnotify) for notifications

## Install

Arch Linux: `packaging/arch/PKGBUILD` (`makepkg -si` in that folder).

Anywhere else:

```sh
sudo make install          # /usr/bin, systemd user units, docs
systemctl --user enable --now modprobed-missing.timer
```

The timer runs it 2 minutes after login and every 10 minutes; a run takes well under a second.

## Usage

```
modprobed-missing -n      check now, show the result, change nothing
modprobed-missing -n -v   same, plus every device without a driver and why it was skipped
modprobed-missing -s      modules on the list that the running kernel doesn't have yet
modprobed-missing         check and record (what the timer runs; quiet when nothing is new)
modprobed-missing -k 6.18.2-arch1-1 ...   resolve against a specific kernel
```

Example on a system where a USB Wi-Fi stick was plugged into a kernel without its driver:

```
$ modprobed-missing -n
missing driver: ath9k_htc (for 1-4:1.0)
$ modprobed-missing        # records it, notification: "Kernel driver recorded"
$ modprobed-missing -s
On the list but not in 7.3.8-zen4-xanmod1-1 (rebuild your kernel to get them):
  ath9k_htc
```

## False matches

Some drivers claim generic IDs and are never needed. Two are ignored by default:
`fjes` (a Fujitsu NIC that matches the motherboard-resources ID every PC has) and
`acpi_cpufreq` (unused when `amd_pstate` drives the CPU). Add your own, one module per line,
to `~/.config/modprobed-missing.ignore`.

Many devices have no driver in any kernel (CPU bridges, firmware entries); those are never
reported. `-v` shows each of them with the reason it was skipped.

## Configuration

| Setting | Default |
|---|---|
| list file | modprobed-db's `DBPATH`, else `~/.local/share/modprobed-db/modprobed.db`, else `~/.config/modprobed.db`; override with `MODPROBED_MISSING_DB` |
| reference kernel | installed kernel with the most modules; override with `-k` or `MODPROBED_MISSING_KERNEL` |
| ignore file | `~/.config/modprobed-missing.ignore` |

## License

MIT, like modprobed-db.
