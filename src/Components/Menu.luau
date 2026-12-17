local Creator = require("@root/Utilities/Creator")
local imageparser = require("@root/Utilities/ImageParser")

local MenuModule = {
	Library = nil,
	Entries = {},
	Instance = nil,
}
local New = function(Class, Properties, Children)
	return Creator:New(Class, Properties, Children, MenuModule.Library)
end

local function ResolveIcon(Icon): string
	if typeof(Icon) == "number" then
		return "rbxassetid://" .. tostring(Icon)
	end
	if typeof(Icon) == "string" then
		if Icon:match("^%d+$") then
			return "rbxassetid://" .. Icon
		end
		return imageparser.GetAsset(Icon) or Icon
	end
	return imageparser.GetAsset("DefaultWindowIcon") or ""
end

function MenuModule.Init(Library)
	MenuModule.Library = Library
	MenuModule.Entries = {}

	MenuModule.Instance = New("TextButton", {
		Name = "Menu",
		Parent = Library.Instance,
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 0,
		Modal = true,
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.fromOffset(18, 42),
		ZIndex = 999999999,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
		New("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			Transparency = 0.78,
		}, {
			New("UIGradient", {
				Name = "Accent",
				Rotation = -90,
				ThemeData = {
					"Accent",
					"WindowBackground",
				},
			}),
		}),
		New("Frame", {
			Name = "DropShadowHolder",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			New("AntumbraShadow", {
				Size = UDim2.new(1, 24, 1, 24),
				ZIndex = 999999998,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("PenumbraShadow", {
				Size = UDim2.new(1, 12, 1, 12),
				ZIndex = 999999998,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("UmbraShadow", {
				Size = UDim2.new(1, 20, 1, 20),
				ZIndex = 999999998,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
		}),
		New("Frame", {
			Name = "TabBar",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.new(1, -12, 1, 0),
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 4),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
		}),
	})
end

local function UpdateHighlight(Entry)
	local Active
	if Entry.IsKeybindList then
		Active = MenuModule.Library.KeybindListActive == true
	else
		Active = Entry.Window.Instance ~= nil
			and Entry.Window.Instance.Visible
			and not Entry.Window.Minimized
	end
	Entry.Instance.BackgroundTransparency = Active and 0.8 or 1
	Creator:AddThemeObject(Entry.Icon, { ImageColor3 = Active and "Accent" or "PrimaryText" }, MenuModule.Library)
end

function MenuModule.Refresh()
	for _, Entry in pairs(MenuModule.Entries) do
		UpdateHighlight(Entry)
	end
end

function MenuModule.Update(Window)
	if not MenuModule.Instance then
		warn("Starlight Interface Suite | Menu is not initialised")
		return
	end

	for _, Entry in pairs(MenuModule.Entries) do
		if Entry.Window == Window then
			UpdateHighlight(Entry)
			return Entry
		end
	end

	local IsKeybindList = Window.IsKeybindList == true
	local Config = Window.Config or {}
	local Title = Config.Title or Window.Title or (IsKeybindList and "Keybind List" or "Window")
	local IconData = Config.Icon or Window.Icon

	local TabIcon = New("ImageButton", {
		Name = "Icon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(22, 22),
		ZIndex = 1000000001,
		Image = ResolveIcon(IconData),
		ScaleType = Enum.ScaleType.Crop,
		ThemeData = {
			ImageColor3 = "PrimaryText",
		},
	})

	local Index = #MenuModule.Entries + 1
	local Tab = New("Frame", {
		Name = "Window_" .. Title,
		Parent = MenuModule.Instance.TabBar,
		BackgroundTransparency = 1,
		LayoutOrder = Index,
		Size = UDim2.fromOffset(31, 30),
		ZIndex = 1000000000,
		ThemeData = {
			BackgroundColor3 = "Accent",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0.25, 0),
		}),
		New("UIStroke", {
			Transparency = 0.5,
			ThemeData = {
				Color = "Accent",
			},
		}),
		TabIcon,
	})

	local Entry = {
		Window = Window,
		Instance = Tab,
		Icon = TabIcon,
		IsKeybindList = IsKeybindList,
	}
	table.insert(MenuModule.Entries, Entry)

	Creator:AddSignal(TabIcon.MouseButton1Click, function()
		if IsKeybindList then
			MenuModule.Library:ToggleKeybindList()
		elseif Window.Toggle then
			Window:Toggle()
		end
		task.defer(function()
			MenuModule.Refresh()
		end)
	end)

	MenuModule.Instance.Size = UDim2.fromOffset(12 + #MenuModule.Entries * 35, 42)
	UpdateHighlight(Entry)
	return Entry
end

return MenuModule
