<img src="docs/brand/logo-256.png" width="96" alt="Mactivity's icon">

# Mactivity

Find out why your Mac is slow, what's draining its battery, and what it was doing last Tuesday. Mactivity is a native macOS system monitor that groups every process under the app it belongs to, keeps up to a year of history, and stays light in the menu bar. Free and open source.

**[Download](https://mactivity.app/download)** · [Try it in your browser](https://mactivity.app) · [What's new](https://mactivity.app/changelog)

![Mactivity's Overview: CPU, GPU, memory, disk, network and battery cards, memory and power by app, and the day so far](docs/readme/overview.png)

## Install

Download the signed and notarized app from [mactivity.app/download](https://mactivity.app/download), for Apple silicon Macs on macOS 26 or later. It updates itself through Sparkle; what changed in each version is at [mactivity.app/changelog](https://mactivity.app/changelog).

With Homebrew: `brew install --cask mactivity/tap/mactivity`.

Found a bug? [Open an issue](https://github.com/Mactivity/mactivity/issues) with your Mac model, macOS version, and what happened just before the problem.

## What it does

**Answers, not just figures**

- **Why is my Mac slow?** One click names the cause in plain words, from a runaway app or tight memory to Spotlight indexing, with a button to act on it. It also lists the times your Mac struggled in the last week.
- **Why is my battery draining?** How fast the charge is going beside your usual, the apps using the most power, and about how much longer the battery would last without each one.
- **Checkup.** A short list of what's worth doing: a disk filling up, an app that keeps crashing, a broken startup item.
- **Alerts.** A notification when an app hogs the CPU, keeps growing, or hammers the disk or network.

![Why is my Mac slow? lists memory running short, a busy processor, Xcode using three cores and Spotlight indexing, then the slowdowns of the last 7 days](docs/readme/why-slow.png)

**Everything on your Mac, by app**

- **Apps, not processes.** CPU, memory, energy, disk, network and GPU for each app, with its helpers added up underneath. Rows always add up to the system totals.
- **History.** Per-app figures for up to a year: click any moment to see what was running, or compare two days.
- **Storage.** A map of the disk, large and forgotten files, duplicates and developer caches. Cleanups go to the Trash, after you confirm.
- **Startup and Security.** What opens at login and who installed it, which apps can record the screen or read every file (with Full Disk Access on), and what each browser extension can reach.
- **Battery, sensors and devices.** Watts by app, battery health, temperatures, fans, displays, ports and AirPods.

**For developers**

- **Projects.** Dev servers by port and project folder, Docker containers, build times, and the space each project's build folders take.
- **Coding agents.** What each Claude Code, Codex or Gemini CLI session costs in processor and memory, by project.
- **Command line.** A read-only `mactivity` tool with JSON output, and `mactivity mcp` so a coding agent can check the Mac itself.

There are also four menu bar styles, Quick Search, desktop widgets, Shortcuts and Siri actions, and experimental per-app volume. It speaks 11 languages. The [roadmap](https://mactivity.app/roadmap) lists every feature.

## Principles

- **Nothing leaves the Mac.** The app makes one network call on its own: the update check. Host-name lookups and the Homebrew vulnerability check happen only if you turn them on.
- **It asks first.** Nothing is quit, stopped or moved to the Trash without a confirmation.
- **It stays light.** Under 0.25% of one core and under 30 MB of memory while it sits in the menu bar as an icon (M5 Pro, macOS 27).

## Free and open source

Mactivity is free: no license key, no account, no subscription. The source is here under the [MIT license](LICENSE). Versions 1.0 to 1.9 were sold with a license key; that ended in late 2026 and the licensing code was removed.

## Build

Requires Xcode 27 (macOS 27 SDK).

```bash
make setup   # xcodegen, swiftlint, swiftformat
make run     # generate the project, build, launch
make test    # package tests + hosted app tests
make lint
```

A Debug build is ad-hoc signed and needs no Apple account. `make release` archives, signs with Developer ID, notarizes, and staples a DMG; it needs your own `TEAM_ID` and `NOTARY_PROFILE` (see `scripts/release.sh` and `docs/APPLE-DEVELOPER.md`). The Sparkle feed and public key in `project.yml` are the official app's: change both if you ship a fork.

## Layout

`project.yml` (XcodeGen) is the source of truth for targets. The app target in `App/` is thin: nearly everything lives in the local package `Packages/MactivityKit`, one library target per area (Core, Sampling, Grouping, History, Alerts, Projects, Sensors, Audio, Export, Storage, Startup, Docker, Protections, PrivateAPIs, Readouts, Simulated, UI and the `mactivity` command). The read-only privileged helper is in `Helper/`.

## Docs

- `make lint` and `make test` hold the project's rules; a failing rule's message says what to do.
- `docs/releases/`: release notes for every version.
- `scripts/translations.py --help`: how strings reach the ten translations.
- `docs/APPLE-DEVELOPER.md`: one-time signing and notarization setup.

Comments in the code cite decisions as `D-123`. Those are entries in a private decision log that isn't part of this repository; the comment itself says what was decided. Some also cite a `spec` section or a `CLAUDE.md` rule from documents since removed; both are in the git history.

## License and credits

MIT, see [LICENSE](LICENSE). The name "Mactivity" and the app icon are not covered by the license: please give a fork its own name and icon.

Mactivity uses [GRDB](https://github.com/groue/GRDB.swift) for its history store and [Sparkle](https://github.com/sparkle-project/Sparkle) for updates, both MIT. Parts of the SMC, sensor and accessory-battery readers are adapted from [Stats](https://github.com/exelban/stats) by exelban (MIT), credited in those files' headers.
