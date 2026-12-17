local binder = require("@packages/binder")
local Creator = require("@root/Utilities/Creator")
local utilities = require("@root/Utilities/Init")
local services = require("@root/Utilities/Services")

return function(
	Config: {
		Name: string,
		Range: { [any]: number }?,
		Increment: number?,
		Suffix: string?,
		HideMax: boolean?,
		Snapping: boolean?,
		CurrentValue: number?,
		Callback: ((number) -> any?)?,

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
	local waitedForChange = true

	local Slider = {
		Type = "SLIDER",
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

	function Slider.ValueChanged:Fire(...)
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

	Slider.ValueChanged = binder.Wrap(Slider.ValueChanged, {}, nil, { "Connect", "Once", "Fire" })
	Slider = binder.Wrap(Slider, {}, nil, { "Type" })

	local ZIndex = BaseZIndex()

	local Range = Config.Range or { 0, 100 }
	if #Range < 2 then
		Range = { 0, 100 }
	end
	local Increment = Config.Increment or 1
	if Increment <= 0 then
		Increment = 1
	end
	local Suffix = Config.Suffix or ""
	local HideMax = Config.HideMax == true
	local Snapping = Config.Snapping == true
	local IsDragging = false
	local CurrentValue = math.clamp(tonumber(Config.CurrentValue or Range[1]) or Range[1], Range[1], Range[#Range])
	Config.CurrentValue = CurrentValue

	Slider.Instance = New("TextLabel", {
		Parent = Container.ElementContainer,
		Name = "SLIDER_" .. tostring(Slider.Config.Name or "Element"),
		Size = UDim2.new(1, 0, 0, 32),
		ZIndex = ZIndex + 3,
		FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
		ThemeData = {
			TextColor3 = "PrimaryText",
		},
		Text = Slider.Config.Name or "",
	}, {
		New("UIPadding", {
			PaddingLeft = UDim.new(0, -2),
			PaddingRight = UDim.new(0, 4),
			PaddingTop = UDim.new(0, 4),
		}),

		New("TextLabel", {
			Name = "Value",
			Active = true,
			AnchorPoint = Vector2.new(1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromScale(1, 0),
			ZIndex = ZIndex + 3,
			RichText = true,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Top,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
			Text = tostring(CurrentValue),
		}),
		New("TextBox", {
			Name = "ValueEditable",
			AnchorPoint = Vector2.new(1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromScale(1, 0),
			ZIndex = ZIndex + 4,
			RichText = true,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Top,
			ClearTextOnFocus = true,
			Visible = false,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
			Text = tostring(CurrentValue),
		}),

		New("Frame", {
			Name = "SliderItem",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 0.65,
			Position = UDim2.new(0.5, 0, 0, 20),
			Size = UDim2.new(1, -2, 0, 4),
			ZIndex = ZIndex + 3,
			ThemeData = {
				BackgroundColor3 = "GroupboxBackground",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			New("UIStroke", {
				Transparency = 0.5,
				ThemeData = {
					Color = "Stroke",
				},
			}),

			New("TextButton", {
				Name = "Interact",
				ZIndex = ZIndex + 5,
				Size = UDim2.fromScale(1, 1),
			}),

			New("Frame", {
				Name = "PART_Progress",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(0, 1),
				ZIndex = ZIndex + 4,
				ThemeData = {
					BackgroundColor3 = "Accent",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 4),
				}),

				New("Frame", {
					Name = "DropShadowHolder",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
				}, {
					New("Glow", {
						Size = UDim2.new(1, 22, 1, 22),
						ZIndex = ZIndex + 3,
						ImageTransparency = 0.9,
						SliceCenter = Rect.new(83, 83, 486, 517),
						ThemeData = {
							ImageColor3 = "Accent",
						},
					}),
				}),

				New("Frame", {
					Name = "Knob",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromOffset(8, 8),
					ZIndex = ZIndex + 5,
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
					New("Frame", {
						Name = "DropShadowHolder",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
					}, {
						New("Glow", {
							Size = UDim2.new(1, 14, 1, 14),
							ZIndex = ZIndex + 4,
							ImageTransparency = 0.7,
							SliceCenter = Rect.new(100, 100, 500, 500),
							ThemeData = {
								ImageColor3 = "Black",
							},
						}),
					}),
					New("TextButton", {
						Name = "Interact",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.new(1, 7, 1, 7),
						ZIndex = ZIndex + 6,
					}),
				}),
			}),
		}),
	})

	local function GetFraction(value: number): number
		local Min, Max = Range[1], Range[#Range]
		if Max == Min then
			return 0
		end
		return math.clamp((value - Min) / (Max - Min), 0, 1)
	end

	local function UpdateValueText()
		local MaxText = (not HideMax) and ("/" .. tostring(Range[#Range])) or ""
		local SuffixText = Suffix ~= "" and (Suffix .. " ") or ""
		Slider.Instance.Value.Text =
			`{CurrentValue}<font size="10"> {SuffixText}{MaxText}</font>`
	end

	local function ShowCallbackError()
		local Label = Slider.Instance
		Label.Text = "Callback Error"
		Creator:AddThemeObject(Label, { TextColor3 = "Bad" }, Library)
		task.delay(1.5, function()
			if Slider.Instance == nil then
				return
			end
			Label.Text = Slider.Config.Name or ""
			Creator:AddThemeObject(Label, { TextColor3 = "PrimaryText" }, Library)
		end)
	end

	local function UpdateVisuals(animate: boolean?)
		local Target = UDim2.fromScale(GetFraction(CurrentValue), 1)
		local Progress = Slider.Instance.SliderItem.PART_Progress
		if animate then
			services.TweenService
				:Create(
					Progress,
					TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ Size = Target }
				)
				:Play()
		else
			Progress.Size = Target
		end
		UpdateValueText()
		if not Slider.Instance.ValueEditable:IsFocused() then
			Slider.Instance.ValueEditable.Text = tostring(CurrentValue)
		end
	end

	local function SnapValueToIncrement(value: number): number
		local Min, Max = Range[1], Range[#Range]
		local Steps = math.floor((value - Min) / Increment + 0.5)
		local Snapped = Min + Steps * Increment
		Snapped = math.clamp(Snapped, Min, Max)
		return math.floor(Snapped * 10000000 + 0.5) / 10000000
	end

	local function ComputeValueFromPercentage(percentage: number): number
		percentage = math.clamp(percentage, 0, 1)
		local Count = #Range
		local NewValue
		if Count <= 2 then
			NewValue = Range[1] + (Range[#Range] - Range[1]) * percentage
		else
			local nearestNode = math.floor(percentage * (Count - 1) + 0.5) / (Count - 1)
			if Snapping and math.abs(percentage - nearestNode) <= 0.02 then
				percentage = nearestNode
			end
			local scaled = percentage * (Count - 1)
			local section = math.clamp(math.floor(scaled) + 1, 1, Count - 1)
			local localPercent = scaled - (section - 1)
			NewValue = Range[section] + (Range[section + 1] - Range[section]) * localPercent
		end
		NewValue = SnapValueToIncrement(NewValue)
		return math.clamp(NewValue, Range[1], Range[#Range])
	end

	local currentCallbackConnection = nil
	Slider.Config = binder.Wrap(Slider.Config, {
		CurrentValue = function(value: number)
			value = tonumber(value) or CurrentValue
			value = math.clamp(value, Range[1], Range[#Range])
			CurrentValue = value
			UpdateVisuals(true)
			if Slider.ValueChanged:Fire(value) then
				ShowCallbackError()
			end
		end,
		Name = function(value: string)
			Slider.Instance.Text = value
			Slider.Instance.Name = "SLIDER_" .. tostring(value or "Element")
		end,
		Callback = function(value: (number) -> any?)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = Slider.ValueChanged:Connect(value)
		end,
		Range = function(value: { [any]: number })
			if value and #value >= 2 then
				Range = value
				Config.Range = value
				CurrentValue = math.clamp(CurrentValue, Range[1], Range[#Range])
				Config.CurrentValue = CurrentValue
				UpdateVisuals(true)
			end
		end,
		Increment = function(value: number)
			Increment = (tonumber(value) and tonumber(value) > 0) and value or 1
			CurrentValue = SnapValueToIncrement(CurrentValue)
			Config.CurrentValue = CurrentValue
			UpdateVisuals(true)
		end,
		Suffix = function(value: string)
			Suffix = value or ""
			UpdateValueText()
		end,
		HideMax = function(value: boolean)
			HideMax = value == true
			UpdateValueText()
		end,
		Snapping = function(value: boolean)
			Snapping = value == true
		end,
	})
	binder.Apply(Config, Slider.Config, { "Callback", "CurrentValue" })
	if Config.Callback then
		currentCallbackConnection = Slider.ValueChanged:Connect(Config.Callback)
	end
	UpdateVisuals(false)

	local function UpdateFromMouse()
		local Track = Slider.Instance.SliderItem
		local X = services.Mouse.X
		local Percentage = (X - Track.AbsolutePosition.X) / math.max(1, Track.AbsoluteSize.X)
		local NewValue = ComputeValueFromPercentage(Percentage)
		if NewValue ~= CurrentValue then
			Slider.Config.CurrentValue = NewValue
		end
	end

	local function StartDrag(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			IsDragging = true
			UpdateFromMouse()
		end
	end
	local function EndDrag(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			IsDragging = false
		end
	end

	Creator:AddSignal(Slider.Instance.SliderItem.Interact.InputBegan, StartDrag)
	Creator:AddSignal(Slider.Instance.SliderItem.Interact.InputEnded, EndDrag)
	Creator:AddSignal(Slider.Instance.SliderItem.PART_Progress.Knob.Interact.InputBegan, StartDrag)
	Creator:AddSignal(Slider.Instance.SliderItem.PART_Progress.Knob.Interact.InputEnded, EndDrag)
	Creator:AddSignal(services.UserInputService.InputEnded, EndDrag)
	Creator:AddSignal(services.RunService.RenderStepped, function()
		if IsDragging then
			UpdateFromMouse()
		end
	end)

	Creator:AddSignal(Slider.Instance.MouseEnter, function()
		services.TweenService
			:Create(
				Slider.Instance.SliderItem.PART_Progress.DropShadowHolder.DropShadow,
				TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ ImageTransparency = 0.7 }
			)
			:Play()
		services.TweenService
			:Create(
				Slider.Instance.SliderItem.PART_Progress.Knob.DropShadowHolder.DropShadow,
				TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ ImageTransparency = 0.3 }
			)
			:Play()
	end)
	Creator:AddSignal(Slider.Instance.MouseLeave, function()
		services.TweenService
			:Create(
				Slider.Instance.SliderItem.PART_Progress.DropShadowHolder.DropShadow,
				TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ ImageTransparency = 0.9 }
			)
			:Play()
		services.TweenService
			:Create(
				Slider.Instance.SliderItem.PART_Progress.Knob.DropShadowHolder.DropShadow,
				TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ ImageTransparency = 0.7 }
			)
			:Play()
	end)

	Creator:AddSignal(Slider.Instance.Value.InputBegan, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		Slider.Instance.Value.Visible = false
		Slider.Instance.ValueEditable.Visible = true
		Slider.Instance.ValueEditable.Text = tostring(CurrentValue)
		Slider.Instance.ValueEditable:CaptureFocus()
	end)

	Creator:AddSignal(Slider.Instance.ValueEditable:GetPropertyChangedSignal("Text"), function()
		if not Slider.Instance.ValueEditable:IsFocused() then
			return
		end
		local text = Slider.Instance.ValueEditable.Text
		local filtered = text:gsub("[^%d%.%-]", "")

		local isNegative = filtered:sub(1, 1) == "-"
		filtered = filtered:gsub("%-", "")
		if isNegative then
			filtered = "-" .. filtered
		end
		local decimal = filtered:find("%.")
		if decimal then
			local beforedecimal = filtered:sub(1, decimal)
			local afterdecimal = filtered:sub(decimal + 1):gsub("%.", "")
			filtered = beforedecimal .. afterdecimal
		end

		if text ~= filtered then
			Slider.Instance.ValueEditable.Text = filtered
			return
		end
		local number = tonumber(filtered)
		if not number then
			return
		end
		number = math.clamp(SnapValueToIncrement(number), Range[1], Range[#Range])
		Slider.Config.CurrentValue = number
	end)
	Creator:AddSignal(Slider.Instance.ValueEditable.FocusLost, function()
		Slider.Instance.ValueEditable.Visible = false
		Slider.Instance.Value.Visible = true
		Slider.Instance.ValueEditable.Text = tostring(CurrentValue)
		UpdateVisuals(false)
	end)

	if Library.Windows.MainWindow then
		Creator:AddSignal(
			Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
			function()
				local Z = BaseZIndex()
				Slider.Instance.ZIndex = Z + 3
				Slider.Instance.Value.ZIndex = Z + 3
				Slider.Instance.ValueEditable.ZIndex = Z + 4
				Slider.Instance.SliderItem.ZIndex = Z + 3
				Slider.Instance.SliderItem.Interact.ZIndex = Z + 5
				Slider.Instance.SliderItem.PART_Progress.ZIndex = Z + 4
				Slider.Instance.SliderItem.PART_Progress.DropShadowHolder.DropShadow.ZIndex = Z + 3
				Slider.Instance.SliderItem.PART_Progress.Knob.ZIndex = Z + 5
				Slider.Instance.SliderItem.PART_Progress.Knob.DropShadowHolder.DropShadow.ZIndex = Z + 4
			end
		)
	end

	function Slider:SetValue(value: number)
		Slider.Config.CurrentValue = value
	end
	function Slider:Destroy()
		Slider.Instance:Destroy()
		Slider = nil
	end

	return Slider
end
