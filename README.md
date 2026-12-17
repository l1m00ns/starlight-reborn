<div align="center">

  <h1>Starlight Reborn</h1>

  <p><strong>Simply Better than Others.</strong></p>

[![Stars](https://img.shields.io/github/stars/l1m00ns/starlight-reborn?label=Stars&logo=GitHub)](https://github.com/l1m00ns/starlight-reborn/stargazers)
[![Latest Release](https://img.shields.io/github/v/release/l1m00ns/starlight-reborn?include_prereleases&label=Latest%20Release)](https://github.com/l1m00ns/starlight-reborn/releases/latest)
[![Last Commit](https://img.shields.io/github/last-commit/l1m00ns/starlight-reborn?label=Last%20Modified)](https://github.com/l1m00ns/starlight-reborn/commits/main)
[![License](https://img.shields.io/badge/License-CC--BY--NC%204.0-lightgrey)](LICENSE)

![Image](./assets/Starlight%20Cover%20Image.png?raw=true)

***

**Documentation:** [Index](docs/README.md) · [Getting Started](docs/Getting-Started.md) · [API Reference](docs/API.md) · [Elements](docs/Elements.md) · [Components](docs/Components.md) · [Themes](docs/Themes.md) · [Addons](docs/Addons.md)

**Repository:** https://github.com/l1m00ns/starlight-reborn

***

## The Pitch

Starlight is an open-source, retained-mode, user-centric full interface suite. It is designed to be easy for developers and beautiful for users. Its API is mostly typed: once you learn one component, you can use most of the rest without reading the full reference. It also includes useful helper libraries for asset handling, keybinds, key systems, notifications, tooltips, and more.

Starlight Reborn is maintained by [l1m00ns](https://github.com/l1m00ns). It is a continuation of **Starlight Interface Suite** by [Nebula Softworks](https://github.com/Nebula-Softworks/Starlight-Interface-Suite), with completed element stubs, fixed components, and updated documentation.

### Why Starlight Reborn?

- Clean design
- Reliable behavior
- Production-ready components
- Open source
- Batteries included
- All elements implemented: inputs, dropdowns, color pickers, keybinds, labels, images, viewports

## Preview

![Image](./assets/Preview.png?raw=true)

## Structure

A Rokit project made with modular Luau scripts, compiled for usage with Darklua and Lune.

| Path | Purpose |
| --- | --- |
| `src/` | Library source code |
| `src/Components/` | Windows, tabs, modals, notifications, tooltips, key system |
| `src/Elements/` | UI elements (buttons, toggles, sliders, dropdowns, ...) |
| `src/Themes/` | Built-in themes |
| `src/Utilities/` | Creator, services, enums, image parser, key services |
| `docs/` | Full documentation |
| `addons/` | Community addons |
| `test/` | Example scripts |
| `build/` | Darklua/Lune build configuration |
| `assets/` | Repository visual assets |

## Installation and Usage

### Load from GitHub (executor)

```luau
local Starlight = loadstring(game:HttpGet("https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/loader.luau"))()
```

The loader downloads and runs the compiled bundle from GitHub:

- Loader: https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/loader.luau
- Bundle: https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/dist/Starlight.Interface.Suite.luau

You can also load the bundle directly:

```luau
local Starlight = loadstring(game:HttpGet("https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/dist/Starlight.Interface.Suite.luau"))()
```

### Build from source

See [Getting Started](docs/Getting-Started.md) for requirements, build steps, and loading.

```bash
git clone https://github.com/l1m00ns/starlight-reborn.git
cd starlight-reborn
rokit install
pnpm install
pnpm build
```

The compiled bundle is written to `dist/Starlight.Interface.Suite.luau`.

## Quick Example

```luau
local Starlight = loadstring(game:HttpGet("https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/loader.luau"))()

Starlight:Initialise(92936499827985)

local Window = Starlight:CreateWindow({
    Title = "My Script",
    Subtitle = "Starlight Reborn",
    Footer = "v1.0.0",
    Icon = 92936499827985,
})

local Tab = Window:CreateTab("Main")
local General = Tab:CreateGroupbox({
    Title = "General",
    Column = Starlight.Enums.GroupboxColumns.Left,
})

General:CreateToggle({
    Name = "Enable Feature",
    CurrentValue = false,
    Tooltip = "Turns the feature on or off",
    Callback = function(value)
        print("Feature:", value)
    end,
})

General:CreateSlider({
    Name = "Speed",
    Range = { 1, 100 },
    Increment = 1,
    CurrentValue = 16,
    Suffix = "studs",
    Callback = function(value)
        print("Speed:", value)
    end,
})
```

More examples: [API Reference](docs/API.md), [Elements](docs/Elements.md), [Components](docs/Components.md).

## Documentation

The documentation lives in this repository under [`docs/`](docs/README.md):

- [Getting Started](docs/Getting-Started.md): GitHub loader, build, load, and first window
- [API Reference](docs/API.md): `Starlight` methods, properties, enums
- [Elements](docs/Elements.md): every element and its config
- [Components](docs/Components.md): windows, tabs, groupboxes, tabboxes, modals, sub-windows, key systems, notifications
- [Themes](docs/Themes.md): built-in themes and custom themes
- [Addons](docs/Addons.md): addon system and how to write an addon

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, build commands, and pull request guidance. Use `selene.toml` for linting and format with StyLua.

- [Report a bug](https://github.com/l1m00ns/starlight-reborn/issues/new?template=bug_report.yml)
- [Propose a feature](https://github.com/l1m00ns/starlight-reborn/issues/new?template=feature_request.yml)
- [Private security report](https://github.com/l1m00ns/starlight-reborn/security/advisories/new)

## Star History

<p align="center">
 <picture align="center">
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=l1m00ns/starlight-reborn&type=date&theme=dark&legend=bottom-right" align="center" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=l1m00ns/starlight-reborn&type=date&legend=bottom-right" align="center"/>
   <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=l1m00ns/starlight-reborn&type=date&legend=bottom-right" align="center" />
 </picture>
</p>

## Credits

- **Nebula Softworks** — original Starlight Interface Suite design and programming
- **l1m00ns** — Starlight Reborn maintenance and fixes
- **biggaboy212** — Binder module used for updating tables
- **dawid-scripts** — Project layout
- **7kayoh** — Acrylic module
- **seaofvoices & Lune** — Compiler and tooling

## License

Licensed under CC-BY-NC 4.0. See [LICENSE](LICENSE).

> Copyright © 2025-2026 Nebula Softworks and Starlight Reborn contributors. All rights reserved.

</div>
