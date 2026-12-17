local services = require("@self/Utilities/Services")
local utilities = require("@self/Utilities")
local imageparser = require("@self/Utilities/ImageParser")
local Creator = require("@self/Utilities/Creator")
local Components = require("@self/Components")
local Themes = require("@self/Themes")
local _Elements = require("@self/Elements")
local Enums = require("@self/Utilities/Enums")

local binder = require("@packages/binder")

local GUI = Creator:New("ScreenGui", {
	Name = "Starlight Interface Suite",
})
utilities:ParentUI(GUI)

local Library = {
	Version = "Gen2 v1.0",

	WatermarkTitle = "Starlight Gen2",
	Icon = 92936499827985,

	IsMinimized = false,
	SecureMode = false,
	Windows = {},
	Instance = GUI,

	HasKeySystem = false,
	IsKeyDone = true,

	ActiveWindow = nil,
	WatermarkActive = false,
	KeybindListActive = false,

	Keybind = Enum.KeyCode.Insert,
	RegisteredKeybinds = {} :: {
		[string]: {
			Keybind: Enum.KeyCode,
			Mode: Enums.KeybindType,
			Active: boolean,
		},
	},
	DPIScale = 1,

	Themes = Themes,
	CurrentTheme = Themes["Dark (Default)"],

	Backgrounds = {
		Snowfall = { Enabled = false },
		Darken = { Enabled = false },
		Blur = { Enabled = false },
	} :: {
		[any]: { Enabled: boolean },
	},

	OnDestroy = function() end,

	FileSystem = {
		Folder = "Starlight Interface Suite",
		FileExtension = ".starlight",
	},

	KeybindMaps = require("@self/Utilities/KeybindMaps"),
	Binder = binder,
	Creator = Creator,
	ImageManager = imageparser,
	Enums = Enums,
	Services = services,
	UtilityLibrary = utilities,
	ComponentLibrary = Components,
}
local RawLibrary = Library
Library = binder.Wrap(Library, {
	CurrentTheme = function(Value)
		if typeof(Value) == "string" then
			if Themes[Value] ~= nil then
				Value = Themes[Value]
			else
				warn(`Starlight Interface Suite | Theme "{Value}" does not exist.`)
				return
			end
		end
		if typeof(Value) ~= "table" then
			return
		end
		local Defaults = Themes["Dark (Default)"]
		for Key, DefaultValue in pairs(Defaults or {}) do
			if Value[Key] == nil then
				Value[Key] = DefaultValue
			end
		end
		RawLibrary.CurrentTheme = Value
		Creator:UpdateTheme({ CurrentTheme = Value })
	end,
	DPIScale = function(Value)
		local ScaleObject = GUI:FindFirstChild("DPIScale")
		if ScaleObject then
			ScaleObject.Scale = Value
		end
	end,
	IsMinimized = function(Value)
		local BackgroundObjects = RawLibrary.BackgroundObjects
		local Backgrounds = RawLibrary.Backgrounds
		if not Value then
			if BackgroundObjects then
				BackgroundObjects.Snowfall.Visible = Backgrounds.Snowfall.Enabled
				BackgroundObjects.Darkener.Visible = Backgrounds.Darken.Enabled
				BackgroundObjects.Blur.Enabled = Backgrounds.Blur.Enabled
			end
			if Components.Menu.Instance then
				Components.Menu.Instance.Visible = true
			end
			for _, Window in pairs(RawLibrary.Windows) do
				if Window.Instance and not Window.Minimized then
					Window.Instance.Visible = true
				end
			end
		else
			if BackgroundObjects then
				BackgroundObjects.Snowfall.Visible = false
				BackgroundObjects.Darkener.Visible = false
				BackgroundObjects.Blur.Enabled = false
			end
			if Components.Menu.Instance then
				Components.Menu.Instance.Visible = false
			end
			for _, Window in pairs(RawLibrary.Windows) do
				if Window.IsBypassLibraryMinimized then
					continue
				end
				if Window.Instance then
					Window.Instance.Visible = false
				end
			end
			local NotificationHolder = GUI:FindFirstChild("NotificationHolder")
			if NotificationHolder then
				NotificationHolder.Visible = true
				NotificationHolder.Visible = not Value
			end
			local TooltipsFolder = GUI:FindFirstChild("Tooltips")
			if TooltipsFolder then
				for _, Tooltip in pairs(TooltipsFolder:GetChildren()) do
					if Tooltip:IsA("Folder") then
						for _, Popup in pairs(Tooltip:GetChildren()) do
							if Popup:IsA("GuiObject") then
								Popup.Visible = false
							end
						end
					elseif Tooltip:IsA("GuiObject") then
						Tooltip.Visible = false
					end
				end
			end
			pcall(function()
				services.VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)

				services.VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
			end)
		end
	end,
}, nil, { "CurrentTheme" })
Library.Backgrounds = {
	Snowfall = binder.Wrap({ Enabled = false }, {
		Enabled = function(Value)
			if Library.BackgroundObjects and not Library.IsMinimized then
				Library.BackgroundObjects.Snowfall.Visible = Value
			end
		end,
	}),
	Darken = binder.Wrap({ Enabled = false }, {
		Enabled = function(Value)
			if Library.BackgroundObjects and not Library.IsMinimized then
				Library.BackgroundObjects.Darkener.Visible = Value
			end
		end,
	}),
	Blur = binder.Wrap({ Enabled = false }, {
		Enabled = function(Value)
			if Library.BackgroundObjects and not Library.IsMinimized then
				Library.BackgroundObjects.Blur.Enabled = Value
			end
		end,
	}),
}

imageparser.Library = Library

-- order to create your script
-- :AddKeySystem
-- Library.Icon
-- Initialise
-- windows
-- blablabla

function Library:Initialise(Icon: string | number)
	if Library._Initialised then
		warn("Starlight Interface Suite | Library is already initialised")
		return
	end
	Library._Initialised = true

	local Backgrounds = Components.Backgrounds(GUI, Library)
	Library.BackgroundObjects = Backgrounds

	Creator:New("UIScale", {
		Parent = GUI,
		Name = "DPIScale",
		Scale = Library.DPIScale,
	}, nil, Library)

	Components.Tooltips.Init(Library)

	Components.Notification.Init(Library)

	if Icon then
		Library.Icon = Icon
	end

	Components.Watermark(Library)
	Library:ToggleWatermark(Library.WatermarkActive)

	Components.Menu.Init(Library)
	Components.KeybindList.Init(Library)

	Creator:AddSignal(services.UserInputService.InputBegan, function(Input: InputObject, GameProcessed: boolean)
		if GameProcessed then
			return
		end
		if Input.KeyCode == Library.Keybind then
			Library:Toggle()
		end
	end)
end
function Library:UpdateWatermarkIcon()
	local Watermark = GUI:FindFirstChild("Watermark")
	if not Watermark then
		return
	end
	pcall(
		imageparser.AddAsset,
		"LibraryIcon",
		typeof(Library.Icon) == "number" and Library.Icon or nil,
		typeof(Library.Icon) ~= "number" and Library.Icon or nil,
		typeof(Library.Icon) ~= "number",
		true
	)
	Watermark.Icon.Image = imageparser.GetAsset("LibraryIcon") or Watermark.Icon.Image
end

function Library:CreateWindow(Config: {
	Title: string,
	Subtitle: string,
	Tags: {
		[any]: {
			Title: string,
			Color: Color3,
		},
	},
	Footer: string,

	Icon: string | number,

	MinimizeKey: Enum.KeyCode,

	Discord: {
		Enabled: boolean,
		Invite: string,
		RememberJoins: boolean,
	},
})
	if Library.HasKeySystem then
		while not Library.IsKeyDone do
			task.wait()
		end
	end

	assert(Config.Title, "Starlight Interface Suite | Missing Title")
	if Library.Windows.MainWindow then
		task.spawn(
			error,
			"Starlight Interface Suite | Cannot Create More than One Main Window.\nStarlight Interface Suite | Consider using Library:CreateSubWindow instead"
		)
		return
	end

	local Window = Components.MainWindow(Config, Library)

	Library.Windows.MainWindow = Window
	table.insert(Library.Windows, Window)
	if Config.Theme then
		warn(
			"Starlight Interface Suite | Deprecated Arguments\nIncluding the Theme argument in your window, while works, is superseded by directly setting the CurrentTheme property of the Starlight Module. Consider Switching to that."
		)
		Library.CurrentTheme = Config.Theme
	end
	if Config.InitialDPIScale then
		warn(
			"Starlight Interface Suite | Deprecated Arguments\nIncluding the DPI Scale argument in your window, while works, is superseded by directly setting the DPIScale property of the Starlight Module. Consider Switching to that."
		)
		Library.DPIScale = Config.InitialDPIScale
	end

	if Config.Discord and Config.Discord.Enabled then
		utilities:RecursiveCreatePath(`{Library.FileSystem.Folder}/Discord Invites/`, false)

		if
			not isfile(
				`{Library.FileSystem.Folder}/Discord Invites/{Config.Discord.Invite}.{Library.FileSystem.FileExtension}`
			)
		then
			pcall(function()
				utilities:Request({
					Url = "http://127.0.0.1:6463/rpc?v=1",
					Method = "POST",
					Headers = {
						["Content-Type"] = "application/json",
						Origin = "https://discord.com",
					},
					Body = services.HttpService:JSONEncode({
						cmd = "INVITE_BROWSER",
						nonce = services.HttpService:GenerateGUID(false),
						args = { code = Config.Discord.Invite },
					}),
				})
			end)

			if Config.Discord.RememberJoins then
				writefile(
					`{Library.FileSystem.Folder}/Discord Invites/{Config.Discord.Invite}.{Library.FileSystem.FileExtension}`,
					"Starlight RememberJoins is true for this invite, this invite will not ask you to join again"
				)
			end
		end
	end

	Components.Menu.Update(Window)

	return Window
end

function Library:CreateSubWindow(
	Config: {
		Title: string,
		Icon: number | string,

		Template: Enums.SubWindowType,
		TemplateOptions: {
			-- CREDITS
			Subtitle: string,
			Cards: {
				[any]: {
					Name: string,
					Description: string,
					Tag: {
						Title: string,
						Color: Color3,
					},
				},
			},
		} | {
			-- ESP Preview
			Type: Enums.EspItemType?,
			ID: number?,
			Position: Vector3?,
		} | {
			-- GridPicker
			Items: {
				[any]: {
					ID: any,
					Image: number | string, -- will support viewports etc in the future
				},
			},
			Callback: (ID: any) -> nil,
			AllowResize: boolean?,
			Size: UDim2?,
		} | {
			-- Custom
			AllowResize: boolean?,
			Size: UDim2?,
			StayOpenWhenDisabled: boolean?,
		}?,
	}
)
	if Config.Template == nil then
		Config.Template = Enums.SubWindowTypes.Custom
	end

	if Library.HasKeySystem then
		while not Library.IsKeyDone do
			task.wait()
		end
	end

	local Window = Components.Window(Config, Library)

	table.insert(Library.Windows, Window)

	Components.Menu.Update(Window)

	return Window
end

function Library:AddKeySystem(
	Config: {
		Title: string,
		Subtitle: string,
		SaveKey: boolean,

		GetKey: {
			Mode: Enums.GetKeyType,
			Parameter: string, -- if Discord, then put invite code (no link, just like in creating mainwindow). Else if Link, put the full url - attempts to call OpenBrowserWindow and setclipboard.
		},

		ServiceProvider: Enums.KeyService,
		ServiceParameters: {
			--Platoboost
			ServiceId: number | string,
			Secret: string,
		} | {
			-- Pelican
			ServiceId: string,
		} | {
			--Luarmor
			ServiceId: string,
		} | {
			-- Junkie
			ServiceId: string,
			Identifier: string,
			Provider: string,
		},
	}
)
	Library.IsKeyDone = false
	Library.HasKeySystem = true

	local KeySys = Components.KeySystem(Config, Library)
	return binder.Wrap({
		Type = "KEY_SYSTEM",
	}, {}, KeySys, { "Type" })
end

function Library:Notify(...)
	local Notification = Components.Notification:Notify(...)
	return binder.Wrap({
		Type = "NOTIFICATION",
	}, {}, Notification, { "Type" })
end

function Library:Toggle()
	Library.IsMinimized = not Library.IsMinimized
	task.defer(function()
		if Components.Menu and Components.Menu.Refresh then
			Components.Menu.Refresh()
		end
	end)
end

function Library:ToggleWatermark(b: boolean?)
	Library.WatermarkActive = b == nil and not Library.WatermarkActive or b
	local Watermark = GUI:FindFirstChild("Watermark")
	if not Watermark then
		return
	end
	if Library.WatermarkActive then
		pcall(utilities.Unhide, utilities, Watermark)
	else
		utilities:Hide(Watermark)
	end
end
function Library:ToggleKeybindList(b: boolean?)
	Library.KeybindListActive = b == nil and not Library.KeybindListActive or b
	local KeybindList = Components.KeybindList
	if not KeybindList.Instance then
		return
	end
	if Library.KeybindListActive then
		utilities:Unhide(KeybindList.Instance)
		KeybindList:Update()
	else
		utilities:Hide(KeybindList.Instance)
	end
	task.defer(function()
		if Components.Menu and Components.Menu.Refresh then
			Components.Menu.Refresh()
		end
	end)
end

function Library:GetIcon(Name, Value)
	if typeof(Value) == "number" then
		pcall(imageparser.AddAsset, Name, Value, nil, false, true)
	else
		pcall(imageparser.AddAsset, Name, nil, tostring(Value), false, true)
	end
	return imageparser.GetAsset(Name)
end

function Library:Destroy()
	Library.OnDestroy()
	GUI:Destroy()
	Creator:Disconnect()
end
function Library:Unload()
	self:Destroy()
end

if Library.SecureMode then
	getrenv().error = function() end
	getrenv().warn = function() end
	getrenv().print = function() end
	-- future protection calls tba
end
if getgenv then
	getgenv().Starlight = Library
end

return Library
