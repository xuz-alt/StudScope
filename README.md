# StudScope

A small, read-only Roblox Studio plugin for comparing scene complexity before and after edits. Intended for builders working on islands, maps, and effects-heavy worlds. Independent community project; not affiliated with Roblox.

**Status:** v0.1.0 Preview — Basic installation, Workspace scanning, baseline comparison and object selection have been successfully tested in Roblox Studio. Large-scale scene testing is still pending.

## Download
[Download StudScope v0.1.0](https://github.com/xuz-alt/StudScope/releases/tag/v0.1.0)
## Screenshots
<img width="1273" height="841" alt="StudScope_Studio_Test" src="https://github.com/user-attachments/assets/9f93e5e5-0258-424a-ba26-4b0a7087ae79" />

## Verified Studio tests

- Local plugin installation.
- Workspace scanning.
- Detection of newly added parts.
- Before-and-after scene comparison.
- Selection of unanchored parts.
- No visible errors after resolving duplicate installations.

StudScope is free, open-source and released under the MIT License.

## Features

- Scan Workspace or selected objects, including nested models without counting overlapping selections twice.
- Inventory parts, meshes, unanchored parts, invisible collidable parts, shadow casters, enabled emitters, nominal emitter rate, lights and sounds.
- Select up to 100 examples per metric in Explorer for manual review.
- Save a Workspace baseline in memory and compare counts after edits.
- No automatic modifications, external requests, telemetry, or asset uploads.

These are static review hints, not warnings that objects are necessarily wrong. Invisible colliders can be intentional; unanchored parts may be needed; emitter rate is not measured GPU cost. Use Studio's Scene Analysis and MicroProfiler for runtime profiling. Scans are snapshots of a changing scene, not atomic measurements.

## Install locally (test in an empty place first)

1. Open Roblox Studio in Edit mode. In ServerStorage insert a Script named StudScope.
2. Replace its contents with `StudScope.plugin.lua` in this repository.
3. Select the script in Explorer, open Plugins and choose **Save as Local Plugin** (or use the script context menu if shown).
4. Save it, then delete the original temporary Script from ServerStorage. Do not ship the plugin script in your game.
5. Open Plugins > StudScope. Scan Workspace. For baseline comparison, scan, save baseline, change something manually, and scan again.

Official Studio plugin guide: https://create.roblox.com/docs/studio/plugins

## Development

`src/scan.lua` contains the core scanner; `src/plugin.lua` contains the Studio UI. Build the standalone script with `python tools/build.py`. Run core tests from the repository root with `lua tests/test_scan.lua` (or `texlua tests/test_scan.lua`). The mocks do not validate Roblox APIs. See TESTING.md for the manual Studio checklist.

## Contributing

Report bugs with a minimal reproducible example, Studio version, expected and actual behavior. Do not share private game source, credentials, or assets. PRs with tests are welcome. Planned: real Studio validation, better filtering, exportable local reports, accessibility and large-scene profiling. No artificial adoption metrics.

## License

MIT (see LICENSE). No GROW A PLANET! game code or assets included.
