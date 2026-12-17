# API Reference

All methods are on the `Starlight` library table returned by the compiled module.

## Lifecycle

### `Starlight:Initialise(Icon: string | number?)`

Initialises the interface: backgrounds, DPI scale, tooltips, notifications, watermark, menu, keybind list, and the global toggle keybind.

If `Icon` is provided, it is used as the library icon. Call this once, after `AddKeySystem` (if used) and before `CreateWindow`.

### `Starlight:Destroy()` / `Starlight:Unload()`

Runs `Starlight.OnDestroy`, destroys the ScreenGui, and disconnects Creator signals.

### `Starlight:UpdateWatermarkIcon()`

Updates the watermark icon with the current `Starlight.Icon` value.

## Windows

### `Starlight:CreateWindow(Config)`

Creates the main window. Only one main window is allowed.

```luau
Starlight:CreateWindow({
    Title = "My Script",        -- required
    Subtitle = "Starlight Reborn",
    Footer = "v1.0.0",
    Icon = 92936499827985,      -- Roblox asset ID or asset name
    MinimizeKey = Enum.KeyCode.K,
    Tags = {
        { Title = "Beta", Color = Color3.fromRGB(120, 120, 255) },
    },
    Discord = {
        Enabled = false,
        Invite = "invite-code",
        RememberJoins = false,
    },
})
```

Returns the main window object. See [Components](Components.md#main-window) for its methods.

> `Theme` and `InitialDPIScale` are deprecated. Set `Starlight.CurrentTheme` and `Starlight.DPIScale` instead.

### `Starlight:CreateSubWindow(Config)`

Creates an additional window with a template. See [Components](Components.md#sub-windows).

### `Starlight:AddKeySystem(Config)`

Adds a key system window. The library waits for `Starlight.IsKeyDone` before creating windows.

```luau
Starlight:AddKeySystem({
    Title = "Key System",
    Subtitle = "Enter your key",
    SaveKey = true,
    GetKey = {
        Mode = Starlight.Enums.GetKeyTypes.Discord,
        Parameter = "invite-code",
    },
    ServiceProvider = Starlight.Enums.KeyServices.Platoboost,
    ServiceParameters = {
        ServiceId = 0,
        Secret = "",
    },
})
```

`GetKey.Mode` accepts `Starlight.Enums.GetKeyTypes.Discord` or `.Link`. `ServiceProvider` accepts `Starlight.Enums.KeyServices.Luarmor`, `.Pelican`, `.Junkie`, or `.Platoboost`.

## Feedback

### `Starlight:Notify(data)`

Shows a notification and returns a notification object.

```luau
Starlight:Notify({
    Title = "Loaded",
    Icon = 92936499827985, -- optional icon ID or asset name
    Duration = 4,          -- seconds, optional
})
```

Clicking a notification dismisses it.

## Interface Toggles

### `Starlight:Toggle()`

Shows or hides the complete interface (windows, menu, backgrounds, notifications, tooltips). Equivalent to toggling `Starlight.IsMinimized`.

### `Starlight:ToggleWatermark(value: boolean?)`

Shows or hides the watermark when `value` is `true`/`false`, or toggles it when omitted.

### `Starlight:ToggleKeybindList(value: boolean?)`

Shows or hides the registered keybind list when `value` is `true`/`false`, or toggles it when omitted.

## Properties

| Property | Type | Description |
| --- | --- | --- |
| `Starlight.Version` | `string` | Library version string |
| `Starlight.WatermarkTitle` | `string` | Text in the watermark |
| `Starlight.Icon` | `number \| string` | Library icon asset |
| `Starlight.WatermarkActive` | `boolean` | Watermark visibility state |
| `Starlight.KeybindListActive` | `boolean` | Keybind list visibility state |
| `Starlight.Keybind` | `Enum.KeyCode` | Global toggle key (default `Enum.KeyCode.Insert`) |
| `Starlight.CurrentTheme` | `string \| table` | Built-in theme name or theme table |
| `Starlight.DPIScale` | `number` | UI scale |
| `Starlight.IsMinimized` | `boolean` | Interface hidden state |
| `Starlight.SecureMode` | `boolean` | Silences output when enabled |
| `Starlight.Windows` | `{ [any]: any }` | Created windows |
| `Starlight.ActiveWindow` | `any` | Currently active window |
| `Starlight.RegisteredKeybinds` | `table` | Keybind registry used by the keybind list |
| `Starlight.Backgrounds` | `table` | `Snowfall`, `Darken`, `Blur`; each has `.Enabled` |
| `Starlight.FileSystem` | `table` | `Folder` and `FileExtension` for saved files |
| `Starlight.OnDestroy` | `function` | Called by `Destroy` |
| `Starlight.Creator` | `table` | Instance/theme factory |
| `Starlight.Enums` | `table` | Enumerations (see below) |
| `Starlight.UtilityLibrary` | `table` | Shared utilities |
| `Starlight.ImageManager` | `table` | Image/asset manager |
| `Starlight.ComponentLibrary` | `table` | Internal components |
| `Starlight.Binder` | `table` | Table binder module |

### Backgrounds

```luau
Starlight.Backgrounds.Darken.Enabled = true
Starlight.Backgrounds.Blur.Enabled = true
Starlight.Backgrounds.Snowfall.Enabled = false
```

## Enums

Access through `Starlight.Enums`.

### `Starlight.Enums.SubWindowTypes`

`Custom = 0`, `Credits = 1`, `GridPicker = 2`, `ESPPreview = 3`

### `Starlight.Enums.GroupboxColumns`

`Left = 1`, `Right = 2`

### `Starlight.Enums.KeybindTypes`

`Always = 0`, `Toggle = 1`, `Hold = 2`, `Never = 3`, `Sync = 4`

### `Starlight.Enums.GetKeyTypes`

`Discord = 0`, `Link = 1`

### `Starlight.Enums.KeyServices`

`Luarmor = 0`, `Pelican = 1`, `Junkie = 2`, `Platoboost = 3`

### `Starlight.Enums.EspItemTypes`

`Player = 0`, `Fixed = 1`, `Custom = 2`

## Helpers

### `Starlight:GetIcon(name: string, value: number | string)`

Registers or updates a named asset in the image manager and returns the usable Roblox image string. Use the name as `Icon` in window/element configs.

```luau
local Icon = Starlight:GetIcon("MyIcon", 92936499827985)

Starlight:CreateWindow({
    Title = "My Script",
    Icon = Icon,
})
```

## Next Steps

- [Elements](Elements.md)
- [Components](Components.md)
- [Themes](Themes.md)
