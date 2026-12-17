# Themes

Starlight Reborn ships with built-in themes and supports custom themes.

## Switching Themes

Set `Starlight.CurrentTheme` to a built-in theme name or to a theme table:

```luau
Starlight.CurrentTheme = "Tokyo Night"
```

You can set it before or after `Initialise` and before or after creating windows. Missing keys in a custom theme are filled from `Dark (Default)`.

## Built-in Themes

- BBot
- Catppuccin Mocha
- Catpuccin Frappe
- Catpuccin Latte
- Catpuccin Macchiato
- Crimson
- Cyberpunk
- Dark (Default)
- Evergreen
- Fatality
- Glacier
- Hollywood Fluent
- Light
- Luna
- Matcha
- Nebula
- Neo
- Pacific
- Quartz
- Sorbet
- Starlight Gen1
- Tokyo Night
- Ubuntu
- Vaporwave
- Warmstone

Theme files live in [`src/Themes/`](../src/Themes/).

## Theme Keys

A theme table uses these Color3 values:

| Group | Keys |
| --- | --- |
| Backgrounds | `WindowBackground`, `GroupboxBackground`, `ElementBackground` |
| Outlines | `Stroke`, `FooterStroke` |
| Texts | `TooltipIcon`, `PrimaryText`, `SecondaryText`, `Header` |
| Misc | `Accent`, `Black`, `White`, `Shadow` |
| States | `Bad`, `Mid`, `Good` |

`Bad`, `Mid`, and `Good` are used for state feedback such as FPS and ping in the watermark.

## Creating a Custom Theme

### Inline table

```luau
Starlight.CurrentTheme = {
    WindowBackground = Color3.fromRGB(14, 13, 17),
    GroupboxBackground = Color3.fromRGB(17, 16, 21),
    ElementBackground = Color3.fromRGB(24, 23, 28),
    Stroke = Color3.fromRGB(58, 56, 68),
    FooterStroke = Color3.fromRGB(25, 24, 29),
    TooltipIcon = Color3.fromRGB(113, 107, 134),
    PrimaryText = Color3.fromRGB(185, 184, 193),
    SecondaryText = Color3.fromRGB(102, 101, 108),
    Header = Color3.fromRGB(234, 233, 245),
    Accent = Color3.fromRGB(159, 150, 193),
    Black = Color3.new(0, 0, 0),
    White = Color3.new(1, 1, 1),
    Shadow = Color3.fromRGB(19, 21, 24),
    Bad = Color3.fromRGB(171, 94, 94),
    Mid = Color3.fromRGB(181, 138, 87),
    Good = Color3.fromRGB(86, 171, 128),
}
```

Only the keys you want to change are required; the rest come from `Dark (Default)`.

### Registered theme

```luau
Starlight.Themes.ADD_NEW_THEME("My Theme", {
    Accent = Color3.fromRGB(255, 120, 200),
    WindowBackground = Color3.fromRGB(20, 16, 26),
})

Starlight.CurrentTheme = "My Theme"
```

Registered themes work anywhere a built-in theme name is accepted.

## Next Steps

- [API Reference](API.md)
- [Contributing Guide](../CONTRIBUTING.md)
