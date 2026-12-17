# Getting Started

## Requirements

For normal use:

- A Roblox executor that supports `loadstring` and the usual filesystem functions (`readfile`, `writefile`, `isfile`, `makefolder`).
- The compiled library file, or a hosted copy of it.

For development and building:

- [Git](https://git-scm.com/)
- [Rokit](https://github.com/rojo-rbx/rokit) (manages Darklua, Lune, Rojo, Wally)
- [pnpm](https://pnpm.io/)
- Optional: [StyLua](https://marketplace.visualstudio.com/items?itemName=JohnnyMorganz.stylua) and [Selene](https://marketplace.visualstudio.com/items?itemName=Kampfkarren.selene-vscode) VS Code extensions
- Optional: Roblox Studio with Rojo for in-Studio testing

## Clone the Repository

```bash
git clone https://github.com/l1m00ns/starlight-reborn.git
cd starlight-reborn
rokit install
pnpm install
```

## Build

Build the bundled library:

```bash
pnpm build
```

This creates:

- `dist/Starlight.Interface.Suite.luau` — bundled Luau script
- `dist/Starlight.Interface.Suite.rbxm` — Rojo model

For a development bundle that is easier to inspect:

```bash
pnpm dev-bundle
```

The development bundle is written to `dist/main.luau`. The `pnpm dev-server` command starts a local server at `http://localhost:8642/dist/main.luau`.

> `dist/` is ignored by Git. Do not commit build output.

## Loading the Library

### GitHub loader (recommended)

The repository contains a ready-to-use loader. Add this line to your script:

```luau
local Starlight = loadstring(game:HttpGet("https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/loader.luau"))()
```

The loader downloads the prebuilt bundle from GitHub and returns the `Starlight` library.

You can also load the compiled bundle directly:

```luau
local Starlight = loadstring(game:HttpGet("https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/dist/Starlight.Interface.Suite.luau"))()
```

URLs:

- Loader: https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/loader.luau
- Bundle: https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/dist/Starlight.Interface.Suite.luau

### Local file

If you built the library yourself, load the local bundle with `readfile`:

```luau
local Starlight = loadstring(readfile("Starlight.Interface.Suite.luau"))()
```

> After you change files in `src/`, rebuild the bundle (`pnpm build`) and commit the updated `dist/Starlight.Interface.Suite.luau` so the GitHub loader serves the new version.

## First Window

Call `Initialise` before creating windows. If you use a key system, call `AddKeySystem` before `Initialise`.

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

General:CreateDropdown({
    Name = "Mode",
    Options = { "Fast", "Balanced", "Safe" },
    CurrentOption = "Balanced",
    Callback = function(option)
        print("Mode:", option)
    end,
})
```

## Controls

- `Starlight.Keybind` (default `Enum.KeyCode.Insert`) toggles the whole interface through `Starlight:Toggle`.
- A main window can have its own `MinimizeKey` in `CreateWindow`.
- `Starlight:ToggleWatermark()` shows or hides the watermark.
- `Starlight:ToggleKeybindList()` shows or hides the registered keybind list.
- The menu (opened from the small button near the top of the screen) mirrors the main window and keybind list toggles.

## Next Steps

- [API Reference](API.md)
- [Elements](Elements.md)
- [Components](Components.md)
- [Themes](Themes.md)
