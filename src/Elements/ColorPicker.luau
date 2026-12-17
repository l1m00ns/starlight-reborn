local binder = require("@packages/binder")
local Creator = require("@root/Utilities/Creator")
local utilities = require("@root/Utilities/Init")
local services = require("@root/Utilities/Services")

return function(
	Config: {
		Name: string,
		CurrentColor: Color3?,
		Rainbow: boolean?,
		Callback: ((color: Color3) -> any)?,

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

	local ColorPicker = {
		Type = "COLORPICKER",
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

	function ColorPicker.ValueChanged:Fire(...)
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

	ColorPicker.ValueChanged = binder.Wrap(ColorPicker.ValueChanged, {}, nil, { "Connect", "Once", "Fire" })
	ColorPicker = binder.Wrap(ColorPicker, {}, nil, { "Type" })

	local ZIndex = BaseZIndex()
	local CurrentColor = Config.CurrentColor or Color3.fromRGB(159, 150, 193)
	local Hue, Saturation, Value = CurrentColor:ToHSV()
	local IsOpen = false
	local Rainbow = Config.Rainbow == true
	local DraggingSV = false
	local DraggingHue = false

	local function ColorToHex(color: Color3): string
		return string.format(
			"#%02X%02X%02X",
			math.clamp(math.floor(color.R * 255 + 0.5), 0, 255),
			math.clamp(math.floor(color.G * 255 + 0.5), 0, 255),
			math.clamp(math.floor(color.B * 255 + 0.5), 0, 255)
		)
	end

	local function ParseHex(text: string): Color3?
		local Hex = text:gsub("%s", ""):gsub("#", "")
		if #Hex == 3 then
			Hex = Hex:sub(1, 1) .. Hex:sub(1, 1) .. Hex:sub(2, 2) .. Hex:sub(2, 2) .. Hex:sub(3, 3) .. Hex:sub(3, 3)
		end
		if #Hex ~= 6 or not Hex:match("^%x+$") then
			return nil
		end
		local r = tonumber(Hex:sub(1, 2), 16) / 255
		local g = tonumber(Hex:sub(3, 4), 16) / 255
		local b = tonumber(Hex:sub(5, 6), 16) / 255
		return Color3.new(r, g, b)
	end

	local Swatch = New("Frame", {
		Name = "Swatch",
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
		New("Frame", {
			Name = "Preview",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(14, 14),
			ZIndex = ZIndex + 4,
			BackgroundColor3 = CurrentColor,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 3),
			}),
			New("UIStroke", {
				Transparency = 0.6,
				Color = Color3.new(1, 1, 1),
			}),
		}),
		New("TextLabel", {
			Name = "Hex",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromOffset(27, 0),
			Size = UDim2.new(1, -34, 0, 18),
			ZIndex = ZIndex + 4,
			Text = ColorToHex(CurrentColor),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
		}),
		New("TextButton", {
			Name = "Interact",
			Size = UDim2.fromScale(1, 1),
			ZIndex = ZIndex + 5,
			Text = "",
		}),
	})

	local ColorPickerInstance = New("Frame", {
		Parent = Container.ElementContainer,
		Name = "ColorPicker_" .. tostring(Config.Name or "Element"),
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
		Swatch,
	})

	local PopupParent = Library.Instance:FindFirstChild("Tooltips")
		and Library.Instance.Tooltips:FindFirstChild("Popups")
		or Library.Instance
	local PopupZIndex = 2147483600

	local SVBox
	local SVCursor
	local HueBar
	local HueCursor
	local HexBox
	local PreviewBox
	local RainbowButton
	local Popup

	SVBox = New("Frame", {
		Name = "SaturationValue",
		Size = UDim2.fromOffset(160, 110),
		ZIndex = PopupZIndex + 1,
		BackgroundColor3 = Color3.fromHSV(Hue, 1, 1),
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		New("Frame", {
			Name = "White",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			ZIndex = PopupZIndex + 2,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			New("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		}),
		New("Frame", {
			Name = "Black",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			ZIndex = PopupZIndex + 3,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			New("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 0),
				}),
			}),
		}),
		New("TextButton", {
			Name = "Interact",
			Size = UDim2.fromScale(1, 1),
			ZIndex = PopupZIndex + 5,
			Text = "",
		}),
	})
	SVCursor = New("Frame", {
		Name = "Cursor",
		Parent = SVBox,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(8, 8),
		ZIndex = PopupZIndex + 6,
		BackgroundColor3 = CurrentColor,
		BackgroundTransparency = 1,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		New("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1.5,
		}),
	})

	HueBar = New("Frame", {
		Name = "Hue",
		Size = UDim2.fromOffset(160, 12),
		ZIndex = PopupZIndex + 1,
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
			}),
		}),
		New("TextButton", {
			Name = "Interact",
			Size = UDim2.fromScale(1, 1),
			ZIndex = PopupZIndex + 5,
			Text = "",
		}),
	})
	HueCursor = New("Frame", {
		Name = "Cursor",
		Parent = HueBar,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(5, 16),
		Position = UDim2.fromScale(Hue, 0.5),
		ZIndex = PopupZIndex + 6,
		BackgroundTransparency = 1,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		New("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1.5,
		}),
	})

	HexBox = New("TextBox", {
		Name = "Hex",
		Size = UDim2.fromOffset(92, 24),
		ZIndex = PopupZIndex + 2,
		Text = ColorToHex(CurrentColor),
		ClearTextOnFocus = false,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		PlaceholderText = "#RRGGBB",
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
			PaddingLeft = UDim.new(0, 7),
			PaddingRight = UDim.new(0, 7),
		}),
		New("UIStroke", {
			Transparency = 0.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
	})

	PreviewBox = New("Frame", {
		Name = "Preview",
		Size = UDim2.fromOffset(58, 24),
		ZIndex = PopupZIndex + 2,
		BackgroundColor3 = CurrentColor,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		New("UIStroke", {
			Transparency = 0.5,
			Color = Color3.new(1, 1, 1),
		}),
	})

	RainbowButton = New("TextButton", {
		Name = "Rainbow",
		Size = UDim2.fromOffset(160, 22),
		ZIndex = PopupZIndex + 2,
		Text = Rainbow and "Rainbow: On" or "Rainbow: Off",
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
			Transparency = 0.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
	})

	-- Layout children in popup with explicit positions
	SVBox.Position = UDim2.fromOffset(13, 12)
	SVBox.Parent = nil
	HueBar.Position = UDim2.fromOffset(13, 132)
	HexBox.Position = UDim2.fromOffset(13, 156)
	PreviewBox.Position = UDim2.fromOffset(115, 156)
	RainbowButton.Position = UDim2.fromOffset(13, 188)

	Popup = New("Frame", {
		Name = "ColorPickerPopup_" .. tostring(Config.Name or "Element"),
		Parent = PopupParent,
		Visible = false,
		Size = UDim2.fromOffset(186, 222),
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
		SVBox,
		HueBar,
		HexBox,
		PreviewBox,
		RainbowButton,
	})

	local function UpdateUI()
		local Color = Color3.fromHSV(Hue, Saturation, Value)
		SVBox.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
		SVCursor.Position = UDim2.fromScale(Saturation, 1 - Value)
		SVCursor.BackgroundColor3 = Color
		HueCursor.Position = UDim2.fromScale(Hue, 0.5)
		PreviewBox.BackgroundColor3 = Color
		Swatch.Preview.BackgroundColor3 = Color
		if HexBox then
			local HexText = ColorToHex(Color)
			if HexBox.Text ~= HexText then
				HexBox.Text = HexText
			end
			Swatch.Hex.Text = HexText
		end
		return Color
	end

	local function FireChanged(color: Color3)
		local hasError = ColorPicker.ValueChanged:Fire(color)
		if hasError then
			local Label = ColorPickerInstance.Label
			Label.Text = "Callback Error"
			Creator:AddThemeObject(Label, { TextColor3 = "Bad" }, Library)
			task.delay(1.5, function()
				if ColorPickerInstance == nil then
					return
				end
				Label.Text = ColorPicker.Config.Name or ""
				Creator:AddThemeObject(Label, { TextColor3 = "PrimaryText" }, Library)
			end)
		end
	end

	local function SetFromHSV(h: number, s: number, v: number, fire: boolean?)
		Hue = h % 1
		Saturation = math.clamp(s, 0, 1)
		Value = math.clamp(v, 0, 1)
		local Color = UpdateUI()
		CurrentColor = Color
		if fire then
			FireChanged(Color)
		end
	end

	local function SetColor(color: Color3, fire: boolean?)
		local h, s, v = color:ToHSV()
		SetFromHSV(h, s, v, fire)
	end

	local function PositionPopup()
		if not Popup.Visible then
			return
		end
		local Viewport = services.Camera.ViewportSize
		local PopupSize = Popup.AbsoluteSize
		local X = Swatch.AbsolutePosition.X + Swatch.AbsoluteSize.X - PopupSize.X
		local Y = Swatch.AbsolutePosition.Y + Swatch.AbsoluteSize.Y + 4
		X = math.clamp(X, 8, math.max(8, Viewport.X - 8 - PopupSize.X))
		if Y + PopupSize.Y > Viewport.Y - 8 and Swatch.AbsolutePosition.Y - PopupSize.Y - 4 >= 8 then
			Y = Swatch.AbsolutePosition.Y - PopupSize.Y - 4
		end
		Popup.Position = UDim2.fromOffset(X, Y)
	end

	function ColorPicker:Open()
		if IsOpen then
			return
		end
		IsOpen = true
		Popup.Visible = true
		Creator:AddThemeObject(Swatch.Stroke, { Color = "Accent" }, Library)
		Swatch.Stroke.Transparency = 0.2
		PositionPopup()
	end

	function ColorPicker:Close()
		if not IsOpen then
			return
		end
		IsOpen = false
		Popup.Visible = false
		Creator:AddThemeObject(Swatch.Stroke, { Color = "Stroke" }, Library)
		Swatch.Stroke.Transparency = 0.5
	end

	local function UpdateSVFromMouse()
		local Box = SVBox
		local relX = (services.Mouse.X - Box.AbsolutePosition.X) / math.max(1, Box.AbsoluteSize.X)
		local relY = (services.Mouse.Y - Box.AbsolutePosition.Y) / math.max(1, Box.AbsoluteSize.Y)
		relX = math.clamp(relX, 0, 1)
		relY = math.clamp(relY, 0, 1)
		SetFromHSV(Hue, relX, 1 - relY, true)
	end
	local function UpdateHueFromMouse()
		local Bar = HueBar
		local relX = (services.Mouse.X - Bar.AbsolutePosition.X) / math.max(1, Bar.AbsoluteSize.X)
		SetFromHSV(math.clamp(relX, 0, 1), Saturation, Value, true)
	end

	Creator:AddSignal(Swatch.Interact.MouseButton1Click, function()
		if IsOpen then
			ColorPicker:Close()
		else
			ColorPicker:Open()
		end
	end)
	Creator:AddSignal(Swatch.MouseEnter, function()
		if not IsOpen then
			services.TweenService
				:Create(
					Swatch,
					TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 0.25 }
				)
				:Play()
		end
	end)
	Creator:AddSignal(Swatch.MouseLeave, function()
		if not IsOpen then
			services.TweenService
				:Create(
					Swatch,
					TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 0 }
				)
				:Play()
		end
	end)

	Creator:AddSignal(SVBox.Interact.InputBegan, function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			DraggingSV = true
			DraggingHue = false
			UpdateSVFromMouse()
		end
	end)
	Creator:AddSignal(HueBar.Interact.InputBegan, function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			DraggingHue = true
			DraggingSV = false
			UpdateHueFromMouse()
		end
	end)
	Creator:AddSignal(services.UserInputService.InputChanged, function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if DraggingSV then
			UpdateSVFromMouse()
		elseif DraggingHue then
			UpdateHueFromMouse()
		end
	end)
	Creator:AddSignal(services.UserInputService.InputEnded, function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			DraggingSV = false
			DraggingHue = false
		end
	end)

	Creator:AddSignal(HexBox.FocusLost, function(enterPressed: boolean)
		local Parsed = ParseHex(HexBox.Text)
		if Parsed then
			SetColor(Parsed, true)
		else
			HexBox.Text = ColorToHex(CurrentColor)
		end
	end)
	Creator:AddSignal(RainbowButton.MouseButton1Click, function()
		ColorPicker.Config.Rainbow = not Rainbow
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
			and not utilities:MouseIsOverFrame(Swatch, MousePosition)
		then
			ColorPicker:Close()
		end
	end)

	local RenderConnection = services.RunService.RenderStepped:Connect(function()
		if IsOpen then
			PositionPopup()
		end
		if Rainbow then
			local h = (os.clock() % 6) / 6
			if math.abs(h - Hue) > 0.0001 then
				SetFromHSV(h, Saturation, Value, true)
			end
		end
	end)

	local currentCallbackConnection = nil
	ColorPicker.Config = binder.Wrap(ColorPicker.Config, {
		Name = function(value)
			ColorPickerInstance.Label.Text = value or ""
			ColorPickerInstance.Name = "ColorPicker_" .. tostring(value or "Element")
		end,
		CurrentColor = function(value)
			if typeof(value) == "Color3" then
				SetColor(value, false)
			end
		end,
		Rainbow = function(value)
			Rainbow = value == true
			RainbowButton.Text = Rainbow and "Rainbow: On" or "Rainbow: Off"
			Creator:AddThemeObject(
				RainbowButton,
				{ TextColor3 = Rainbow and "Accent" or "PrimaryText" },
				Library
			)
		end,
		Callback = function(value)
			if currentCallbackConnection then
				currentCallbackConnection:Disconnect()
			end
			currentCallbackConnection = ColorPicker.ValueChanged:Connect(value)
		end,
	})
	binder.Apply(Config, ColorPicker.Config, { "Callback", "CurrentColor" })
	if Config.Callback then
		currentCallbackConnection = ColorPicker.ValueChanged:Connect(Config.Callback)
	end
	UpdateUI()
	if Rainbow then
		RainbowButton.Text = "Rainbow: On"
		Creator:AddThemeObject(RainbowButton, { TextColor3 = "Accent" }, Library)
	end

	if Library.Windows.MainWindow then
		Creator:AddSignal(
			Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
			function()
				local Z = BaseZIndex()
				ColorPickerInstance.ZIndex = Z + 3
				ColorPickerInstance.Label.ZIndex = Z + 3
				Swatch.ZIndex = Z + 3
				Swatch.Preview.ZIndex = Z + 4
				Swatch.Hex.ZIndex = Z + 4
				Swatch.Interact.ZIndex = Z + 5
			end
		)
	end

	ColorPicker.Instance = ColorPickerInstance
	ColorPicker.Popup = Popup

	function ColorPicker:SetColor(color: Color3)
		SetColor(color, true)
	end
	function ColorPicker:GetColor(): Color3
		return CurrentColor
	end

	function ColorPicker:Destroy()
		Popup:Destroy()
		ColorPickerInstance:Destroy()
		OutsideConnection:Disconnect()
		RenderConnection:Disconnect()
		ColorPicker = nil
	end

	return ColorPicker
end
