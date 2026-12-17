local binder = require("@packages/binder")
local Creator = require("@root/Utilities/Creator")
local utilities = require("@root/Utilities/Init")
local services = require("@root/Utilities/Services")
local Tooltips = require("@root/Components/Tooltips")

return function(
	Config: {
		Name: string,
		Placeholder: string?,
		CurrentValue: string?,
		ClearOnReturn: boolean?,
		MaxLength: number?,
		NumbersOnly: boolean?,
		LettersOnly: boolean?,
		Enabled: boolean?,
		Tooltip: string?,
		Callback: ((value: string) -> any)?,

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

	local activeConnections = {} :: { [number]: any }
	local activeOnceConnections = {} :: { [number]: any }
	local waitedForInput = true

	local Input = {
		Type = "INPUT",
		Config = Config,
		TextSubmitted = {
			Wait = function(self)
				waitedForInput = false
				repeat
					task.wait()
				until waitedForInput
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

	function Input.TextSubmitted:Fire(...)
		waitedForInput = true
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

	Input.TextSubmitted = binder.Wrap(Input.TextSubmitted, {}, nil, { "Connect", "Once", "Fire" })
	Input = binder.Wrap(Input, {}, nil, { "Type" })

	local ZIndex = BaseZIndex()
	local Tooltip

	Input.Instance = New("Frame", {
		Parent = Container.ElementContainer,
		Name = "Input_" .. Input.Config.Name,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 32),
		ZIndex = ZIndex + 3,
	}, {
		New("TextLabel", {
			Name = "Label",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, -150, 0, 20),
			ZIndex = ZIndex + 3,
			FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
			Text = Input.Config.Name,
			TextYAlignment = Enum.TextYAlignment.Center,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
		}, {
			New("UIPadding", {
				PaddingLeft = UDim.new(0, -2),
			}),
		}),

		New("Frame", {
			Name = "Box",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(140, 24),
			ZIndex = ZIndex + 3,
			ThemeData = {
				BackgroundColor3 = "ElementBackground",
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
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 7),
				PaddingRight = UDim.new(0, 7),
			}),
			New("TextBox", {
				Name = "Interact",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, 0, 0, 18),
				ZIndex = ZIndex + 4,
				ClearTextOnFocus = false,
				PlaceholderText = Input.Config.Placeholder or "",
				Text = Input.Config.CurrentValue or "",
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				MaxVisibleGraphemes = -1,
				ClipsDescendants = true,
				ThemeData = {
					TextColor3 = "PrimaryText",
					PlaceholderColor3 = "SecondaryText",
				},
			}, {
				New("UIPadding", {
					PaddingLeft = UDim.new(0, 1),
					PaddingRight = UDim.new(0, 1),
				}),
			}),
			New("Frame", {
				Name = "Underline",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.fromScale(0, 2),
				ZIndex = ZIndex + 4,
				ThemeData = {
					BackgroundColor3 = "Accent",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
			}),
		}),
	})

	if Input.Config.MaxLength then
		Input.Instance.Box.Interact.MaxLength = Input.Config.MaxLength
	end

	local function ShowError(hasError: boolean)
		if not hasError then
			return
		end
		local Label = Input.Instance.Label
		Label.Text = "Callback Error"
		Creator:AddThemeObject(Label, { TextColor3 = "Bad" }, Library)
		task.delay(1.5, function()
			if Input.Instance == nil then
				return
			end
			Label.Text = Input.Config.Name
			Creator:AddThemeObject(Label, { TextColor3 = "PrimaryText" }, Library)
		end)
	end

	local function Submit(value: string, clear: boolean?)
		if clear then
			Input.Instance.Box.Interact.Text = ""
		end
		local hasError = Input.TextSubmitted:Fire(value)
		ShowError(hasError)
	end

	local function Sanitize(value: string): string
		local Result = value
		if Input.Config.NumbersOnly then
			Result = Result:gsub("[^%d%.%-]", "")
		end
		if Input.Config.LettersOnly then
			Result = Result:gsub("[^%a%s]", "")
		end
		if Input.Config.MaxLength then
			Result = Result:sub(1, Input.Config.MaxLength)
		end
		return Result
	end

	local lastSubmitted = Input.Config.CurrentValue or ""
	local ZIndexConnections = {}

	Creator:AddSignal(Input.Instance.Box.Interact.Focused, function()
		if Input.Config.Enabled == false then
			return
		end
		Creator:AddThemeObject(Input.Instance.Box.Stroke, { Color = "Accent" }, Library)
		Input.Instance.Box.Stroke.Transparency = 0.2
		services.TweenService
			:Create(
				Input.Instance.Box.Underline,
				TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ Size = UDim2.fromScale(1, 2) }
			)
			:Play()
		Input.Instance.Box.BackgroundTransparency = 0.15
	end)
	Creator:AddSignal(Input.Instance.Box.Interact.FocusLost, function(EnterPressed: boolean)
		Creator:AddThemeObject(Input.Instance.Box.Stroke, { Color = "Stroke" }, Library)
		Input.Instance.Box.Stroke.Transparency = 0.5
		services.TweenService
			:Create(
				Input.Instance.Box.Underline,
				TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ Size = UDim2.fromScale(0, 2) }
			)
			:Play()
		Input.Instance.Box.BackgroundTransparency = 0
		local value = Input.Instance.Box.Interact.Text
		if EnterPressed or value ~= lastSubmitted then
			lastSubmitted = value
			Input.Config.CurrentValue = value
			Submit(value, Input.Config.ClearOnReturn == true)
		end
	end)
	Creator:AddSignal(Input.Instance.Box.Interact:GetPropertyChangedSignal("Text"), function()
		local Box = Input.Instance.Box.Interact
		local Sanitized = Sanitize(Box.Text)
		if Sanitized ~= Box.Text then
			Box.Text = Sanitized
			return
		end
		if Input.Config.CurrentValue ~= Sanitized then
			Input.Config.CurrentValue = Sanitized
		end
	end)
	Creator:AddSignal(Input.Instance.Box.MouseEnter, function()
		if Input.Config.Enabled == false then
			return
		end
		services.TweenService
			:Create(
				Input.Instance.Box,
				TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 0.25 }
			)
			:Play()
	end)
	Creator:AddSignal(Input.Instance.Box.MouseLeave, function()
		if Input.Config.Enabled == false then
			return
		end
		services.TweenService
			:Create(
				Input.Instance.Box,
				TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 0 }
			)
			:Play()
	end)

	local currentCallbackConnection = nil
	Input.Config = binder.Wrap(Input.Config, {
		Name = function(value)
			Input.Instance.Label.Text = value
		end,
		Placeholder = function(value)
			Input.Instance.Box.Interact.PlaceholderText = value or ""
		end,
		CurrentValue = function(value)
			local Text = tostring(value or "")
			if Input.Instance.Box.Interact.Text ~= Text then
				Input.Instance.Box.Interact.Text = Text
			end
		end,
		MaxLength = function(value)
			Input.Instance.Box.Interact.MaxLength = value or 0
		end,
		Enabled = function(value)
			local Box = Input.Instance.Box
			Box.Interact.Active = value ~= false
			Box.Interact.TextTransparency = value == false and 0.5 or 0
			Input.Instance.Label.TextTransparency = value == false and 0.5 or 0
			Box.BackgroundTransparency = value == false and 0.4 or 0
		end,
		Callback = function(value)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = Input.TextSubmitted:Connect(value)
		end,
	})
	binder.Apply(Config, Input.Config, { "Callback", "CurrentValue" })

	if Config.CurrentValue == nil then
		Input.Instance.Box.Interact.Text = ""
	end

	if Library.Windows.MainWindow then
		local connection = Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"):Connect(function()
			local Z = BaseZIndex()
			Input.Instance.ZIndex = Z + 3
			Input.Instance.Label.ZIndex = Z + 3
			Input.Instance.Box.ZIndex = Z + 3
			Input.Instance.Box.Interact.ZIndex = Z + 4
			Input.Instance.Box.Underline.ZIndex = Z + 4
		end)
		Creator:AddSignal(connection)
		table.insert(ZIndexConnections, connection)
	end

	if Config.Tooltip then
		Tooltip = Tooltips.AddTooltip(Input.Instance, Config.Tooltip)
	end

	function Input:Destroy()
		Input.Instance:Destroy()
		if Tooltip then
			Tooltip.Instance:Destroy()
			Tooltip = nil
		end
		for _, connection in pairs(ZIndexConnections) do
			connection:Disconnect()
		end
		Input = nil
	end

	return Input
end
