# Elements

Elements are created from an element container: a `Groupbox`, a `TabboxPage`, or a `DependencyBox`. Every container has these methods:

`CreateButton(Config)`, `CreateToggle(Config)`, `CreateSlider(Config)`, `CreateInput(Config)`, `CreateDropdown(Config)`, `CreateKeybind(Config)`, `CreateColorPicker(Config)`, `CreateLabel(Config)`, `CreateImage(Config)`, `CreateViewport(Config)`, `CreateDependencyBox(state, autoUpdate)`.

Each element has `Instance` and `Config` fields. Most elements expose events with `:Connect`, `:Once`, and `:Wait`, plus a `Callback` option in the config.

## Button

```luau
Button = Groupbox:CreateButton({
    Name = "Run",
    DoubleClick = false, -- require a second click to confirm
    Callback = function()
        print("clicked")
    end,
})
```

- `Button.Clicked:Connect(fn)`, `:Once(fn)`, `:Wait()`
- Setting `Callback` replaces the click callback.
- With `DoubleClick = true`, the first click changes the label to "Are you sure?".

## Toggle

```luau
Toggle = Groupbox:CreateToggle({
    Name = "Auto Farm",
    CurrentValue = false,
    Tooltip = "Optional tooltip",
    Enabled = true,
    Callback = function(value)
        print("toggle:", value)
    end,
})
```

- `Toggle.OnChecked:Connect(fn)`, `:Once(fn)`, `:Wait()`
- `Toggle.Config.CurrentValue` is the current boolean.
- `Enabled = false` disables interaction.

## Slider

```luau
Slider = Groupbox:CreateSlider({
    Name = "Speed",
    Range = { 1, 100 },   -- array: min, optional middle points, max
    Increment = 1,
    CurrentValue = 16,
    Suffix = "studs",
    HideMax = false,
    Snapping = false,
    Callback = function(value)
        print("slider:", value)
    end,
})
```

- `Slider.ValueChanged:Connect(fn)`, `:Once(fn)`, `:Wait()`
- `Slider:SetValue(number)`
- Click the value label to type an exact value.

## Input

```luau
Input = Groupbox:CreateInput({
    Name = "Webhook",
    Placeholder = "https://...",
    CurrentValue = "",
    ClearOnReturn = false,
    MaxLength = 200,
    NumbersOnly = false,
    LettersOnly = false,
    Enabled = true,
    Tooltip = "Optional tooltip",
    Callback = function(value)
        print("input:", value)
    end,
})
```

- `Input.TextSubmitted:Connect(fn)`, `:Once(fn)`, `:Wait()`
- The callback runs when the user presses Enter or leaves the box.

## Dropdown

```luau
Dropdown = Groupbox:CreateDropdown({
    Name = "Mode",
    Placeholder = "Select a mode",
    Options = { "Fast", "Balanced", "Safe" }, -- array or dictionary
    Mode = "Normal", -- "Normal", "Player", or "Team"
    Searchable = true,
    CurrentOption = "Balanced",
    MaxVisible = 5,
    Callback = function(option)
        print("selected:", option)
    end,
})
```

- `Dropdown.ValueChanged:Connect(fn)`, `:Once(fn)`, `:Wait()`
- `Dropdown:SetOption(option, fireCallback?)`
- `Mode = "Player"` lists players in the server; `"Team"` lists teams.

## Keybind

```luau
Keybind = Groupbox:CreateKeybind({
    Name = "Aimbot Key",
    CurrentKey = Enum.KeyCode.E,
    Mode = Starlight.Enums.KeybindTypes.Toggle, -- Always, Toggle, Hold, Never, Sync
    Tooltip = "Optional tooltip",
    Callback = function(active, key, mode)
        print("keybind:", active, key, mode)
    end,
})
```

- Click the key button and press a key to change it; press Escape to cancel.
- Click the mode button to cycle Toggle, Hold, Always, Never, Sync.
- `Keybind.Activated:Connect(fn)`, `:Once(fn)`, `:Wait()`
- `Keybind:SetActive(boolean)`
- Registered keybinds appear in `Starlight.RegisteredKeybinds` and the keybind list.

## ColorPicker

```luau
ColorPicker = Groupbox:CreateColorPicker({
    Name = "ESP Color",
    CurrentColor = Color3.fromRGB(255, 255, 255),
    Rainbow = false,
    Callback = function(color)
        print("color:", color)
    end,
})
```

- Click the color preview to open the picker (SV square, hue bar, hex input, rainbow toggle).
- `ColorPicker.ValueChanged:Connect(fn)`, `:Once(fn)`, `:Wait()`
- `ColorPicker:SetColor(Color3)` and `ColorPicker:GetColor()`.

## Label

```luau
Groupbox:CreateLabel("Simple text")

Groupbox:CreateLabel({
    Name = "Info",
    Text = "Feature is ready",
    Description = "Extra details below the title",
    Color = Color3.fromRGB(180, 180, 200),
})
```

`CreateLabel` returns an object with `Instance` and `Destroy()`.

## Image

```luau
Groupbox:CreateImage({
    Name = "Banner",
    Image = 92936499827985, -- asset ID or registered asset name
    Size = 120,             -- height in pixels
    ScaleType = Enum.ScaleType.Fit,
    Callback = function()
        print("image clicked")
    end,
})
```

## Viewport

```luau
Groupbox:CreateViewport({
    Name = "Preview",
    Object = someModel,          -- optional instance to display
    CFrame = CFrame.new(0, 0, -6),
    Distance = 6,
    Size = 140,                  -- height in pixels
    Rotate = true,
    Callback = function(cframe)
        print("rotation:", cframe)
    end,
})
```

Displays a 3D object in a `ViewportFrame`. Drag to rotate when `Rotate` is true.

## DependencyBox

A `DependencyBox` is a container that shows or hides its children based on a state.

```luau
local FeatureToggle
FeatureToggle = Groupbox:CreateToggle({
    Name = "Enable Feature",
    CurrentValue = false,
})

local Dependency = Groupbox:CreateDependencyBox(function()
    return FeatureToggle.Config.CurrentValue == true
end)

Dependency:CreateSlider({
    Name = "Amount",
    Range = { 1, 10 },
    CurrentValue = 5,
})

FeatureToggle.OnChecked:Connect(function()
    Dependency:UpdateVisibility()
end)
```

Accepted states:

- A function returning a boolean: `function() return condition end`
- A boolean
- A table with a `Value` boolean

If you pass a table and `autoUpdate = true`:

```luau
local Dependency = Groupbox:CreateDependencyBox({ Value = false }, true)
Dependency.State.Value = true -- updates visibility automatically
```

`Dependency:UpdateVisibility()` is also available as `Dependency:UpdateVisbility()` for compatibility.

## Next Steps

- [Components](Components.md)
- [Themes](Themes.md)
