# Starlight Reborn Documentation

Welcome to the documentation for **Starlight Reborn**, a maintained continuation of the Starlight Interface Suite.

Repository: https://github.com/l1m00ns/starlight-reborn

## Quick Load (GitHub)

```luau
local Starlight = loadstring(game:HttpGet("https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/loader.luau"))()
```

- Loader URL: https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/loader.luau
- Bundle URL: https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/dist/Starlight.Interface.Suite.luau

## Guides

| Page | What it covers |
| --- | --- |
| [Getting Started](Getting-Started.md) | Requirements, cloning, building, loading, and a first window |
| [API Reference](API.md) | `Starlight` properties, methods, and enums |
| [Elements](Elements.md) | Button, Toggle, Slider, Input, Dropdown, Keybind, ColorPicker, Label, Image, Viewport, DependencyBox |
| [Components](Components.md) | Main window, tabs, groupboxes, tabboxes, modals, sub-windows, key system, notifications, tooltips |
| [Themes](Themes.md) | Built-in themes, theme keys, and custom themes |
| [Addons](Addons.md) | Addon format and how to contribute an addon |

## Other Links

- [Main README](../README.md)
- [Contributing Guide](../CONTRIBUTING.md)
- [Addon README](../addons/README.md)
- [Issues](https://github.com/l1m00ns/starlight-reborn/issues)
- [Pull Requests](https://github.com/l1m00ns/starlight-reborn/pulls)
- [License](../LICENSE)

## Minimal Example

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
local Groupbox = Tab:CreateGroupbox({
    Title = "General",
    Column = Starlight.Enums.GroupboxColumns.Left,
})

Groupbox:CreateButton({
    Name = "Click Me",
    Callback = function()
        Starlight:Notify({
            Title = "Hello from Starlight Reborn!",
            Duration = 3,
        })
    end,
})
```

Next: [Getting Started](Getting-Started.md).
