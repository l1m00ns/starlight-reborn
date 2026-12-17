local binder = require("@packages/binder")
local Creator = require("@root/Utilities/Creator")
local utilities = require("@root/Utilities/Init")
local services = require("@root/Utilities/Services")
local ImageParser = require("@root/Utilities/ImageParser")

return function(
	Config: {
		Name: string?,
		Placeholder: string?,
		Options: { [any]: string }?,
		Mode: ("Normal" | "Player" | "Team" | number)?,
		Searchable: boolean?,
		CurrentOption: string?,
		MaxVisible: number?,
		Callback: ((option: string, index: number?) -> any)?,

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

	local ModeMap = { Normal = 0, Player = 1, Team = 2 }
	local function NormalizeMode(value): string
		if typeof(value) == "number" then
			if value == 1 then
				return "Player"
			elseif value == 2 then
				return "Team"
			end
			return "Normal"
		end
		if ModeMap[value] ~= nil then
			return value
		end
		return "Normal"
	end
	local Mode = NormalizeMode(Config.Mode or "Normal")

	local activeConnections = {} :: { [number]: any }
	local activeOnceConnections = {} :: { [number]: any }
	local waitedForChange = true

	local Dropdown = {
		Type = "DROPDOWN",
		Config = Config,
		ValueChanged = {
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

	function Dropdown.ValueChanged:Fire(...)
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

	Dropdown.ValueChanged = binder.Wrap(Dropdown.ValueChanged, {}, nil, { "Connect", "Once", "Fire" })
	Dropdown = binder.Wrap(Dropdown, {}, nil, { "Type" })

	local ZIndex = BaseZIndex()
	local IsOpen = false
	local OptionList = {} :: { { Value: string, Index: number } }
	local SelectedValue = Config.CurrentOption
	local FilterText = ""
	local ItemButtons = {} :: { [number]: TextButton }
	local Searchable = Config.Searchable ~= false
	local MaxVisible = Config.MaxVisible or 5

	local function NormalizeOptions(OptionsOverride)
		OptionList = {}
		local Options = OptionsOverride or Config.Options
		if Mode == "Player" then
			for index, player in ipairs(utilities:GetPlayers(true)) do
				table.insert(OptionList, { Value = player.Name, Index = index })
			end
		elseif Mode == "Team" then
			for index, team in ipairs(utilities:GetTeams()) do
				table.insert(OptionList, { Value = team.Name, Index = index })
			end
		elseif typeof(Options) == "table" then
			local isArray = #Options > 0
			if isArray then
				for index, value in ipairs(Options) do
					table.insert(OptionList, { Value = tostring(value), Index = index })
				end
			else
				local Keys = {}
				for key in pairs(Options) do
					table.insert(Keys, key)
				end
				table.sort(Keys, function(a, b)
					return tostring(a) < tostring(b)
				end)
				for _, key in ipairs(Keys) do
					table.insert(OptionList, { Value = tostring(Options[key]), Index = key })
				end
			end
		end
	end
	NormalizeOptions()

	local DropdownInstance = New("Frame", {
		Parent = Container.ElementContainer,
		Name = "Dropdown_" .. tostring(Config.Name or "Element"),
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
			Text = Config.Name or "",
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
			Name = "Selector",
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
				PaddingRight = UDim.new(0, 24),
			}),
			New("TextLabel", {
				Name = "Value",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, 0, 0, 18),
				ZIndex = ZIndex + 4,
				Text = Config.CurrentOption or Config.Placeholder or "Select...",
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				ThemeData = {
					TextColor3 = "PrimaryText",
				},
			}),
			New("ImageLabel", {
				Name = "Arrow",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -7, 0.5, 0),
				Size = UDim2.fromOffset(12, 12),
				ZIndex = ZIndex + 4,
				Image = ImageParser.GetAsset("DropdownArrow"),
				ScaleType = Enum.ScaleType.Fit,
				ThemeData = {
					ImageColor3 = "PrimaryText",
				},
			}),
			New("TextButton", {
				Name = "Interact",
				Size = UDim2.fromScale(1, 1),
				ZIndex = ZIndex + 5,
				Text = "",
			}),
		}),
	})

	local PopupParent = Library.Instance:FindFirstChild("Tooltips")
		and Library.Instance.Tooltips:FindFirstChild("Popups")
		or Library.Instance

	local PopupZIndex = 2147483600
	local SearchBox
	local List
	local Popup

	Popup = New("Frame", {
		Name = "DropdownPopup_" .. tostring(Config.Name or "Element"),
		Parent = PopupParent,
		Visible = false,
		Size = UDim2.fromOffset(180, 40),
		ZIndex = PopupZIndex,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		New("UIStroke", {
			Transparency = 0.4,
			ThemeData = {
				Color = "Stroke",
			},
		}),
	})

	if Searchable then
		SearchBox = New("TextBox", {
			Name = "Search",
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.new(1, -12, 0, 24),
			ZIndex = PopupZIndex + 1,
			PlaceholderText = "Search...",
			Text = "",
			ClearTextOnFocus = false,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ThemeData = {
				BackgroundColor3 = "ElementBackground",
				TextColor3 = "PrimaryText",
				PlaceholderColor3 = "SecondaryText",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
			}),
			New("UIStroke", {
				Transparency = 0.5,
				ThemeData = {
					Color = "Stroke",
				},
			}),
		})
		SearchBox.Parent = Popup

		Creator:AddSignal(SearchBox:GetPropertyChangedSignal("Text"), function()
			FilterText = SearchBox.Text
			Dropdown:RenderList()
		end)
	end

	local SearchBarHeight = Searchable and 36 or 0

	List = New("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromOffset(6, 6 + SearchBarHeight),
		Size = UDim2.new(1, -12, 1, -12 - SearchBarHeight),
		ZIndex = PopupZIndex + 1,
		BackgroundTransparency = 1,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	List.Parent = Popup

	local EmptyLabel = New("TextLabel", {
		Name = "Empty",
		Position = UDim2.fromOffset(10, 10 + SearchBarHeight),
		Size = UDim2.new(1, -20, 1, -20 - SearchBarHeight),
		ZIndex = PopupZIndex + 1,
		Text = "No options",
		TextSize = 11,
		TextTransparency = 0.4,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Visible = false,
		ThemeData = {
			TextColor3 = "SecondaryText",
		},
	})
	EmptyLabel.Parent = Popup

	local function UpdateSelectorText()
		local ValueLabel = DropdownInstance.Selector.Value
		if SelectedValue and SelectedValue ~= "" then
			ValueLabel.Text = SelectedValue
			Creator:AddThemeObject(ValueLabel, { TextColor3 = "PrimaryText" }, Library)
		else
			ValueLabel.Text = Config.Placeholder or "Select..."
			Creator:AddThemeObject(ValueLabel, { TextColor3 = "SecondaryText" }, Library)
		end
	end

	local function PositionPopup()
		if not Popup.Visible then
			return
		end
		local Selector = DropdownInstance.Selector
		local Viewport = services.Camera.ViewportSize
		local PopupSize = Popup.AbsoluteSize
		local X = Selector.AbsolutePosition.X + Selector.AbsoluteSize.X - PopupSize.X
		local Y = Selector.AbsolutePosition.Y + Selector.AbsoluteSize.Y + 4
		if X < 8 then
			X = 8
		elseif X + PopupSize.X > Viewport.X - 8 then
			X = Viewport.X - 8 - PopupSize.X
		end
		if Y + PopupSize.Y > Viewport.Y - 8 and Selector.AbsolutePosition.Y - PopupSize.Y - 4 >= 8 then
			Y = Selector.AbsolutePosition.Y - PopupSize.Y - 4
		end
		Popup.Position = UDim2.fromOffset(X, Y)
	end

	function Dropdown:RenderList()
		for _, button in pairs(ItemButtons) do
			button:Destroy()
		end
		table.clear(ItemButtons)

		local Search = FilterText:lower()
		local VisibleOptions = {}
		for _, option in ipairs(OptionList) do
			if Search == "" or option.Value:lower():find(Search, 1, true) then
				table.insert(VisibleOptions, option)
			end
		end

		EmptyLabel.Visible = #VisibleOptions == 0
		for order, option in ipairs(VisibleOptions) do
			local isSelected = option.Value == SelectedValue
			local Button = New("TextButton", {
				Name = "Option",
				Parent = List,
				LayoutOrder = order,
				Size = UDim2.new(1, 0, 0, 24),
				ZIndex = PopupZIndex + 2,
				Text = option.Value,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextTransparency = 0,
				ThemeData = {
					TextColor3 = isSelected and "Accent" or "PrimaryText",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 4),
				}),
				New("UIPadding", {
					PaddingLeft = UDim.new(0, 7),
					PaddingRight = UDim.new(0, 7),
				}),
			})
			table.insert(ItemButtons, Button)

			Creator:AddSignal(Button.MouseEnter, function()
				Creator:AddThemeObject(Button, { BackgroundColor3 = "ElementBackground" }, Library)
				Button.BackgroundTransparency = 0.35
			end)
			Creator:AddSignal(Button.MouseLeave, function()
				Button.BackgroundTransparency = 1
			end)
			Creator:AddSignal(Button.MouseButton1Click, function()
				Dropdown:SetOption(option.Value, true)
				Dropdown:Close()
			end)
		end

		local VisibleRows = math.clamp(#VisibleOptions, 1, MaxVisible)
		local Height = SearchBarHeight + VisibleRows * 26 + 12
		Popup.Size = UDim2.fromOffset(180, Height)
		List.CanvasSize = UDim2.fromOffset(0, #VisibleOptions * 26)
		PositionPopup()
	end

	function Dropdown:Open()
		if IsOpen then
			return
		end
		IsOpen = true
		if Mode ~= "Normal" then
			NormalizeOptions()
		end
		FilterText = ""
		if SearchBox then
			SearchBox.Text = ""
		end
		Popup.Visible = true
		Creator:AddThemeObject(DropdownInstance.Selector.Stroke, { Color = "Accent" }, Library)
		DropdownInstance.Selector.Stroke.Transparency = 0.2
		Dropdown:RenderList()
	end

	function Dropdown:Close()
		if not IsOpen then
			return
		end
		IsOpen = false
		Popup.Visible = false
		Creator:AddThemeObject(DropdownInstance.Selector.Stroke, { Color = "Stroke" }, Library)
		DropdownInstance.Selector.Stroke.Transparency = 0.5
	end

	function Dropdown:SetOption(option: string, fireCallback: boolean?)
		SelectedValue = option
		Dropdown.Config.CurrentOption = option
		UpdateSelectorText()
		Dropdown:RenderList()
		if fireCallback then
			local hasError = Dropdown.ValueChanged:Fire(option)
			if hasError then
				local Label = DropdownInstance.Label
				Label.Text = "Callback Error"
				Creator:AddThemeObject(Label, { TextColor3 = "Bad" }, Library)
				task.delay(1.5, function()
					if DropdownInstance == nil then
						return
					end
					Label.Text = Dropdown.Config.Name or ""
					Creator:AddThemeObject(Label, { TextColor3 = "PrimaryText" }, Library)
				end)
			end
		end
	end

	UpdateSelectorText()
	Dropdown:RenderList()

	Creator:AddSignal(DropdownInstance.Selector.Interact.MouseButton1Click, function()
		if IsOpen then
			Dropdown:Close()
		else
			Dropdown:Open()
		end
	end)
	Creator:AddSignal(DropdownInstance.Selector.MouseEnter, function()
		if not IsOpen then
			services.TweenService
				:Create(
					DropdownInstance.Selector,
					TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 0.25 }
				)
				:Play()
		end
	end)
	Creator:AddSignal(DropdownInstance.Selector.MouseLeave, function()
		if not IsOpen then
			services.TweenService
				:Create(
					DropdownInstance.Selector,
					TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 0 }
				)
				:Play()
		end
	end)

	local OutsideConnection = services.UserInputService.InputBegan:Connect(function(input: InputObject)
		if not IsOpen then
			return
		end
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local MousePosition = Vector2.new(services.Mouse.X, services.Mouse.Y)
		if
			not utilities:MouseIsOverFrame(Popup, MousePosition)
			and not utilities:MouseIsOverFrame(DropdownInstance.Selector, MousePosition)
		then
			Dropdown:Close()
		end
	end)

	local RenderConnection = services.RunService.Heartbeat:Connect(function()
		if IsOpen then
			PositionPopup()
		end
	end)

	local currentCallbackConnection = nil
	Dropdown.Config = binder.Wrap(Dropdown.Config, {
		Name = function(value)
			DropdownInstance.Label.Text = value or ""
			DropdownInstance.Name = "Dropdown_" .. tostring(value or "Element")
		end,
		Placeholder = function()
			UpdateSelectorText()
		end,
		Options = function(value)
			NormalizeOptions(value)
			Dropdown:RenderList()
		end,
		Mode = function(value)
			Mode = NormalizeMode(value)
			NormalizeOptions()
			Dropdown:RenderList()
		end,
		Searchable = function(value)
			Searchable = value ~= false
			if SearchBox then
				SearchBox.Visible = Searchable
			end
		end,
		CurrentOption = function(value)
			SelectedValue = value
			Dropdown:RenderList()
			UpdateSelectorText()
		end,
		Callback = function(value)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = Dropdown.ValueChanged:Connect(value)
		end,
	})
	binder.Apply(Config, Dropdown.Config, { "Callback", "Options" })
	if Config.Callback then
		currentCallbackConnection = Dropdown.ValueChanged:Connect(Config.Callback)
	end

	if Library.Windows.MainWindow then
		Creator:AddSignal(
			Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
			function()
				local Z = BaseZIndex()
				DropdownInstance.ZIndex = Z + 3
				DropdownInstance.Label.ZIndex = Z + 3
				DropdownInstance.Selector.ZIndex = Z + 3
				DropdownInstance.Selector.Value.ZIndex = Z + 4
				DropdownInstance.Selector.Arrow.ZIndex = Z + 4
				DropdownInstance.Selector.Interact.ZIndex = Z + 5
			end
		)
	end

	Dropdown.Instance = DropdownInstance
	Dropdown.Popup = Popup

	function Dropdown:Destroy()
		Popup:Destroy()
		DropdownInstance:Destroy()
		OutsideConnection:Disconnect()
		RenderConnection:Disconnect()
		Dropdown = nil
	end

	return Dropdown
end
