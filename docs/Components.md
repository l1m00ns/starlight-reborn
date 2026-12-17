# Components

## Main Window

Created with `Starlight:CreateWindow(Config)`. See [API Reference](API.md#starlightcreatewindowconfig) for the config shape.

### Main window methods

#### `Window:CreateTab(Title: string)`

Adds a tab to the tab bar and returns a `Tab` object. The first tab is selected automatically.

```luau
local Tab = Window:CreateTab("Main")
```

#### `Window:CreateTag(Text: string, Color: Color3)`

Adds a small tag to the window top bar.

```luau
Window:CreateTag("Beta", Color3.fromRGB(120, 120, 255))
```

#### `Window:CreateModal(ModalConfig)`

Opens a modal dialog bound to the window. See [Modal](#modal).

```luau
local Modal = Window:CreateModal({
    Title = "Confirm action",
    Content = "Do you want to continue?",
    AllowBackgroundExit = true,
    Actions = {
        Primary = {
            Name = "Continue",
            Callback = function()
                print("continued")
            end,
        },
        Secondary = {
            Name = "Cancel",
            Callback = function() end,
        },
    },
})
```

#### `Window:Toggle()`

Shows or hides this window. The main window on/off state is also shown in the menu.

### Window config updates

Change these properties through `Window.Config` and the interface updates:

- `Title`, `Subtitle`, `Footer`

## Tab

Returned by `Window:CreateTab`.

### `Tab:Set(newTitle: string)`

Changes the tab title.

### `Tab:SetHeaderBox(Header: string, Content: string, Color: Color3?)`

Shows a header box at the top of the tab content. If `Color` is omitted, the box uses theme colors.

### `Tab:CreateGroupbox(GroupboxConfig)`

```luau
local Groupbox = Tab:CreateGroupbox({
    Title = "General",
    Icon = 92936499827985, -- optional asset ID or asset name
    Column = Starlight.Enums.GroupboxColumns.Left, -- Left or Right
})
```

A tab has two columns: `Left` and `Right`.

### `Tab:CreateTabbox(TabboxConfig)`

Creates a tab box inside the tab.

## Groupbox

A groupbox is an element container. It also supports:

### `Groupbox:Set(NewGroupboxConfig)`

Updates `Title`, `Icon`, or `Column` after creation.

```luau
Groupbox:Set({ Title = "Updated", Column = Starlight.Enums.GroupboxColumns.Right })
```

Use `CreateButton`, `CreateToggle`, `CreateSlider`, `CreateInput`, `CreateDropdown`, `CreateKeybind`, `CreateColorPicker`, `CreateLabel`, `CreateImage`, `CreateViewport`, and `CreateDependencyBox` on a groupbox. See [Elements](Elements.md).

## Tabbox

```luau
local Tabbox = Tab:CreateTabbox({
    Tabs = { "Visuals", "Colors" },
    SelectedTab = 1, -- index or tab name
    Column = Starlight.Enums.GroupboxColumns.Left,
})
```

### `Tabbox:CreateTab(title: string)`

Adds a new page tab and returns its `TabboxPage`. Use it as an element container:

```luau
local ExtraPage = Tabbox:CreateTab("Extras")

ExtraPage:CreateToggle({
    Name = "Extra Option",
    CurrentValue = false,
    Callback = function(value) end,
})
```

### TabboxPage

- `Page:Select()` switches to the page.
- It is an element container: call `CreateButton`, `CreateToggle`, and the other element methods on it.

## Modal

Created with `Window:CreateModal(ModalConfig)`.

```luau
ModalConfig = {
    Title = "Title",              -- required
    Content = "Message text",
    AllowBackgroundExit = false,  -- close when the background is clicked
    Actions = {
        Primary = { Name = "Confirm", Callback = function() end },
        Danger = { Name = "Delete", Callback = function() end },
        Secondary = { Name = "Cancel", Callback = function() end },
    },
}
```

The modal is destroyed when an action is clicked or when the background is clicked with `AllowBackgroundExit = true`. You can also call `Modal:Destroy()`.

## Sub-Windows

Created with `Starlight:CreateSubWindow(Config)`. Choose a template with `Starlight.Enums.SubWindowTypes`.

```luau
local Sub = Starlight:CreateSubWindow({
    Title = "Extra",
    Icon = 92936499827985,
    Template = Starlight.Enums.SubWindowTypes.Custom,
    TemplateOptions = {
        Size = UDim2.fromOffset(420, 320),
        AllowResize = true,
        StayOpenWhenDisabled = false,
    },
})
```

Common window fields:

- `Sub:Toggle()` shows or hides the window.
- `Sub.Config.Title` updates the title.
- `Sub.TemplateOptions` is a wrapped table; updates to `Size` are applied to the window.

### Templates

#### Custom (`SubWindowTypes.Custom`)

Empty resizable window. Flags: `Size`, `AllowResize`, `StayOpenWhenDisabled`.

#### Credits (`SubWindowTypes.Credits`)

Shows a scrollable list of cards.

```luau
local Credits = Starlight:CreateSubWindow({
    Template = Starlight.Enums.SubWindowTypes.Credits,
    TemplateOptions = {
        Subtitle = "The team behind this project",
        Cards = {
            {
                Name = "Author",
                Description = "Did the thing",
                Tag = { Title = "Dev", Color = Color3.fromRGB(120, 120, 255) },
            },
        },
    },
})

Credits:CreateCard({
    Name = "Another Card",
    Description = "Added later",
})
```

#### GridPicker (`SubWindowTypes.GridPicker`)

Grid of selectable images.

```luau
local Picker = Starlight:CreateSubWindow({
    Title = "Pick an item",
    Template = Starlight.Enums.SubWindowTypes.GridPicker,
    TemplateOptions = {
        Items = {
            { ID = "item1", Image = 92936499827985 },
            { ID = "item2", Image = 92936499827985 },
        },
        Callback = function(ID)
            print("selected:", ID)
        end,
        AllowResize = true,
        Size = UDim2.fromOffset(500, 420),
    },
})
```

#### ESPPreview (`SubWindowTypes.ESPPreview`)

Displays an ESP preview frame.

```luau
local Preview = Starlight:CreateSubWindow({
    Title = "ESP Preview",
    Template = Starlight.Enums.SubWindowTypes.ESPPreview,
    TemplateOptions = {
        Type = Starlight.Enums.EspItemTypes.Player, -- Player, Fixed, Custom
        ID = 0,
        Position = Vector3.new(0, 0, 0),
    },
})
```

`Preview.UpdateEvent` fires with the ESP frame's new position when the window moves.

## Key System

Created with `Starlight:AddKeySystem(Config)` before `Starlight:Initialise`.

Supported providers:

- `Starlight.Enums.KeyServices.Platoboost`: `ServiceParameters = { ServiceId = ..., Secret = ... }`
- `Starlight.Enums.KeyServices.Pelican`: `ServiceParameters = { ServiceId = ... }`
- `Starlight.Enums.KeyServices.Luarmor`: `ServiceParameters = { ServiceId = ... }`
- `Starlight.Enums.KeyServices.Junkie`: `ServiceParameters = { ServiceId = ..., Identifier = ..., Provider = ... }`

The key window hides itself and sets `Starlight.IsKeyDone = true` after a successful key check. `CreateWindow` and `CreateSubWindow` wait for this automatically.

While loading and on errors, the verify button shows loading and "Invalid Key" feedback.

## Notifications

```luau
local Notification = Starlight:Notify({
    Title = "Script loaded",
    Icon = 92936499827985,
    Duration = 4,
})
```

- Notifications appear in the top-right corner.
- They disappear after `Duration` seconds (default 4 seconds).
- Clicking a notification dismisses it.

## Tooltips

Tooltips are built into `Toggle`, `Input`, and `Keybind` through their `Tooltip` config field. An icon appears at the end of the row; hovering it shows the tooltip after a short delay.

Internal API: `Starlight.ComponentLibrary.Tooltips.AddTooltip(hoverObject, text?)`.

## Watermark, Menu, and Keybind List

- **Watermark**: shown with `Starlight:ToggleWatermark()`. Shows FPS, ping, and the library title. Drag it to move it.
- **Menu**: a small draggable button that toggles windows and the keybind list.
- **Keybind List**: shown with `Starlight:ToggleKeybindList()`. Lists active keybinds from `Starlight.RegisteredKeybinds`. It hides itself when there are no keybinds.

## Backgrounds

```luau
Starlight.Backgrounds.Snowfall.Enabled = true
Starlight.Backgrounds.Darken.Enabled = true
Starlight.Backgrounds.Blur.Enabled = true
```

Background effects hide automatically when the interface is minimized.

## Next Steps

- [Themes](Themes.md)
- [Addons](Addons.md)
