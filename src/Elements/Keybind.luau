local binder = require("@packages/binder")
local Creator = require("@root/Utilities/Creator")
local utilities = require("@root/Utilities/Init")
local services = require("@root/Utilities/Services")
local Enums = require("@root/Utilities/Enums")
local KeybindMaps = require("@root/Utilities/KeybindMaps")
local Tooltips = require("@root/Components/Tooltips")
local KeybindList = require("@root/Components/KeybindList")

return function(
	Config: {
		Name: string,
		CurrentKey: Enum.KeyCode?,
		Mode: Enums.KeybindType?,
		Tooltip: string?,
		Callback: ((active: boolean, key: Enum.KeyCode, mode: Enums.KeybindType) -> any)?,

		ConfigFlag: any?,
		IgnoreConfig: boolean?,
	},
	Container,
	Library
)
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	local function BaseZIndex()
		return Library.Windows.MainWindow and Library.Windows.MainWindow.Instance.ZIndex or 0
	end

	local Methods = {
		[Enums.KeybindTypes.Always] = "Always",
		[Enums.KeybindTypes.Toggle] = "Toggle",
		[Enums.KeybindTypes.Hold] = "Hold",
		[Enums.KeybindTypes.Never] = "Never",
		[Enums.KeybindTypes.Sync] = "Sync",
	}
	local ModeCycle = {
		Enums.KeybindTypes.Toggle,
		Enums.KeybindTypes.Hold,
		Enums.KeybindTypes.Always,
		Enums.KeybindTypes.Sync,
		Enums.KeybindTypes.Never,
	}

	local CurrentKey = Config.CurrentKey or Enum.KeyCode.Insert
	local Mode = Config.Mode or Enums.KeybindTypes.Toggle
	local Listening = false
	local Active = Mode == Enums.KeybindTypes.Always
	local RegistryName = Config.Name

	local activeConnections = {} :: { [number]: any }
	local activeOnceConnections = {} :: { [number]: any }
	local waitedForChange = true

	local Keybind = {
		Type = "KEYBIND",
		Config = Config,
		Activated = {
			Wait = function()
				waitedForChange = false
				repeat
					task.wait()
				until waitedForChange
			end,
			Once = function(self, callback: () -> any)
				local connection = { Connected = true }
				connection.Disconnect = function()
					if not connection.Connected then
						return
					end
					connection.Connected = false
					table.remove(activeOnceConnections, table.find(activeOnceConnections, connection))
				end
				connection.Callback = function(...)
					local result = callback(...)
					connection:Disconnect()
					return result
				end
				table.insert(activeOnceConnections, connection)
				return connection
			end,
			Connect = function(self, callback: () -> any)
				local connection = { Connected = true, Callback = callback }
				connection.Disconnect = function()
					if not connection.Connected then
						return
					end
					connection.Connected = false
					table.remove(activeConnections, table.find(activeConnections, connection))
				end
				table.insert(activeConnections, connection)
				return connection
			end,
		},
	}

	function Keybind.Activated:Fire(...)
		waitedForChange = true
		local hasError = false
		for _, connection in pairs(activeConnections) do
			if connection.Connected and not utilities:SafeCallback(connection.Callback, ...) then
				hasError = true
			end
		end
		for _, connection in ipairs(table.clone(activeOnceConnections)) do
			if connection.Connected and not utilities:SafeCallback(connection.Callback, ...) then
				hasError = true
			end
		end
		return hasError
	end

	Keybind.Activated = binder.Wrap(Keybind.Activated, {}, nil, { "Connect", "Once", "Fire" })
	Keybind = binder.Wrap(Keybind, {}, nil, { "Type" })

	local function GetKeyLabel(key: Enum.KeyCode): string
		return KeybindMaps[key] or (tostring(key):gsub("^Enum%.KeyCode%.", ""))
	end

	local function SyncRegistry()
		if not Library.RegisteredKeybinds then
			Library.RegisteredKeybinds = {}
		end
		Library.RegisteredKeybinds[RegistryName] = {
			Keybind = CurrentKey,
			Mode = Mode,
			Active = Active,
		}
		if KeybindList and KeybindList.Instance then
			KeybindList:Update()
		end
	end

	local ZIndex = BaseZIndex()

	local KeyButton
	local ModeButton
	local Label

	KeyButton = New("TextButton", {
		Name = "Key",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(74, 20),
		ZIndex = ZIndex + 4,
		Text = GetKeyLabel(CurrentKey),
		TextSize = 11,
		TextTransparency = 0,
		TextXAlignment = Enum.TextXAlignment.Center,
		ThemeData = {
			BackgroundColor3 = "ElementBackground",
			TextColor3 = "PrimaryText",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		New("UIStroke", {
			Name = "Stroke",
			Transparency = 0.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
	})

	ModeButton = New("TextButton", {
		Name = "Mode",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -80, 0.5, 0),
		Size = UDim2.fromOffset(54, 20),
		ZIndex = ZIndex + 4,
		Text = Methods[Mode] or "Toggle",
		TextSize = 11,
		TextTransparency = 0.25,
		TextXAlignment = Enum.TextXAlignment.Center,
		ThemeData = {
			BackgroundColor3 = "ElementBackground",
			TextColor3 = "PrimaryText",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		New("UIStroke", {
			Name = "Stroke",
			Transparency = 0.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
	})

	Label = New("TextLabel", {
		Name = "Label",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, -160, 0, 20),
		ZIndex = ZIndex + 3,
		FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
		Text = Config.Name or "",
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextYAlignment = Enum.TextYAlignment.Center,
		ThemeData = {
			TextColor3 = "PrimaryText",
		},
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, -2),
		}),
	})

	local KeybindInstance = New("Frame", {
		Parent = Container.ElementContainer,
		Name = "Keybind_" .. tostring(Config.Name or "Element"),
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		ZIndex = ZIndex + 3,
	}, {
		Label,
		ModeButton,
		KeyButton,
	})

	local function UpdateVisuals()
		KeyButton.Text = Listening and "..." or GetKeyLabel(CurrentKey)
		ModeButton.Text = Methods[Mode] or "Toggle"
		if Listening then
			Creator:AddThemeObject(KeyButton, { TextColor3 = "Accent" }, Library)
			Creator:AddThemeObject(KeyButton.Stroke, { Color = "Accent" }, Library)
			KeyButton.Stroke.Transparency = 0.1
		else
			Creator:AddThemeObject(KeyButton, { TextColor3 = Active and "Accent" or "PrimaryText" }, Library)
			if Active and Mode ~= Enums.KeybindTypes.Never then
				Creator:AddThemeObject(KeyButton.Stroke, { Color = "Accent" }, Library)
				KeyButton.Stroke.Transparency = 0.2
			else
				Creator:AddThemeObject(KeyButton.Stroke, { Color = "Stroke" }, Library)
				KeyButton.Stroke.Transparency = 0.5
			end
		end
		if Mode == Enums.KeybindTypes.Never then
			ModeButton.TextTransparency = 0.5
		else
			ModeButton.TextTransparency = 0.25
		end
	end

	local function FireCallback()
		local hasError = Keybind.Activated:Fire(Active, CurrentKey, Mode)
		if hasError then
			Label.Text = "Callback Error"
			Creator:AddThemeObject(Label, { TextColor3 = "Bad" }, Library)
			task.delay(1.5, function()
				if KeybindInstance == nil then
					return
				end
				Label.Text = Keybind.Config.Name or ""
				Creator:AddThemeObject(Label, { TextColor3 = "PrimaryText" }, Library)
			end)
		end
	end

	local function SetActive(value: boolean)
		if Active == value then
			return
		end
		Active = value
		UpdateVisuals()
		SyncRegistry()
	end

	Creator:AddSignal(KeyButton.MouseButton1Click, function()
		Listening = not Listening
		UpdateVisuals()
	end)
	Creator:AddSignal(ModeButton.MouseButton1Click, function()
		local Index = table.find(ModeCycle, Mode) or 1
		Keybind.Config.Mode = ModeCycle[(Index % #ModeCycle) + 1]
	end)

	Creator:AddSignal(services.UserInputService.InputBegan, function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if Listening then
			if input.KeyCode ~= Enum.KeyCode.Unknown then
				Listening = false
				if input.KeyCode ~= Enum.KeyCode.Escape then
					Keybind.Config.CurrentKey = input.KeyCode
				end
				UpdateVisuals()
			end
			return
		end
		if input.KeyCode == Enum.KeyCode.Unknown or input.KeyCode ~= CurrentKey then
			return
		end
		if Mode == Enums.KeybindTypes.Toggle then
			SetActive(not Active)
			FireCallback()
		elseif Mode == Enums.KeybindTypes.Hold then
			SetActive(true)
			FireCallback()
		elseif Mode == Enums.KeybindTypes.Always or Mode == Enums.KeybindTypes.Sync then
			Active = true
			UpdateVisuals()
			FireCallback()
			if Mode == Enums.KeybindTypes.Sync then
				Active = false
				UpdateVisuals()
			end
			SyncRegistry()
		end
	end)

	Creator:AddSignal(services.UserInputService.InputEnded, function(input: InputObject)
		if Mode == Enums.KeybindTypes.Hold and input.KeyCode == CurrentKey and Active then
			SetActive(false)
			FireCallback()
		end
	end)

	local Tooltip
	local currentCallbackConnection = nil
	Keybind.Config = binder.Wrap(Keybind.Config, {
		Name = function(value)
			if Library.RegisteredKeybinds and Library.RegisteredKeybinds[RegistryName] then
				Library.RegisteredKeybinds[RegistryName] = nil
			end
			RegistryName = value
			Label.Text = value
			KeybindInstance.Name = "Keybind_" .. tostring(value)
			SyncRegistry()
		end,
		CurrentKey = function(value)
			if typeof(value) == "EnumItem" then
				CurrentKey = value
				SetActive(false)
				UpdateVisuals()
				SyncRegistry()
			end
		end,
		Mode = function(value)
			Mode = value
			Active = Mode == Enums.KeybindTypes.Always
			UpdateVisuals()
			SyncRegistry()
		end,
		Tooltip = function(value)
			if Tooltip then
				Tooltip.UpdateText(value)
			end
		end,
		Callback = function(value)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = Keybind.Activated:Connect(value)
		end,
	})
	binder.Apply(Config, Keybind.Config, { "Callback", "CurrentKey", "Mode" })
	if Config.Callback then
		currentCallbackConnection = Keybind.Activated:Connect(Config.Callback)
	end

	if Config.Tooltip then
		Tooltip = Tooltips.AddTooltip(KeybindInstance, Config.Tooltip)
	end

	UpdateVisuals()
	SyncRegistry()

	if Library.Windows.MainWindow then
		Creator:AddSignal(
			Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
			function()
				local Z = BaseZIndex()
				KeybindInstance.ZIndex = Z + 3
				Label.ZIndex = Z + 3
				ModeButton.ZIndex = Z + 4
				KeyButton.ZIndex = Z + 4
			end
		)
	end

	Keybind.Instance = KeybindInstance

	function Keybind:SetActive(value: boolean)
		SetActive(value)
	end
	function Keybind:Destroy()
		if Library.RegisteredKeybinds then
			Library.RegisteredKeybinds[RegistryName] = nil
		end
		if Tooltip then
			Tooltip.Instance:Destroy()
			Tooltip = nil
		end
		KeybindInstance:Destroy()
		if KeybindList and KeybindList.Instance then
			KeybindList:Update()
		end
		Keybind = nil
	end

	return Keybind
end
