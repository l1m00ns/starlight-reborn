local services = require("@root/Utilities/Services")
local Creator = require("@root/Utilities/Creator")
local utilities = require("@root/Utilities/Init")
local imageparser = require("@root/Utilities/ImageParser")

return function(Library)
	pcall(function()
		imageparser.AddAsset(
			"LibraryIcon",
			typeof(Library.Icon) == "number" and Library.Icon or nil,
			typeof(Library.Icon) ~= "number" and Library.Icon or nil,
			typeof(Library.Icon) ~= "number"
		)
	end)

	local WatermarkObject = Creator:New("Frame", {
		Name = "Watermark",
		Parent = Library.Instance,
		Active = true,
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(0, 32),
		ZIndex = 2147483639,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		Creator:New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}, nil, Library),
		Creator:New("UIStroke", {
			Thickness = 1.5,
			Transparency = 0.78,
			Color = Color3.new(1, 1, 1),
		}, {
			Creator:New("UIGradient", {
				Name = "Accent",
				Rotation = -87,
				ThemeData = {
					"Accent",
					"WindowBackground",
				},
			}, nil, Library),
		}, Library),

		Creator:New("Frame", {
			Name = "DropShadowHolder",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2147483637,
		}, {
			Creator:New("AntumbraShadow", {
				Size = UDim2.new(1, 30, 1, 30),
				ZIndex = 2147483638,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}, nil, Library),
			Creator:New("PenumbraShadow", {
				Size = UDim2.new(1, 16, 1, 16),
				ZIndex = 2147483638,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}, nil, Library),
			Creator:New("UmbraShadow", {
				Size = UDim2.new(1, 12, 1, 12),
				ZIndex = 2147483638,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}, nil, Library),
		}, Library),

		Creator:New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}, nil, Library),

		Creator:New("UIPadding", {
			PaddingLeft = UDim.new(0, 7),
			PaddingRight = UDim.new(0, 9),
		}, nil, Library),

		Creator:New("ImageLabel", {
			Name = "Icon",
			LayoutOrder = 1,
			Size = UDim2.fromOffset(20, 20),
			ZIndex = 2147483640,
			Image = imageparser.GetAsset("LibraryIcon"),
			ScaleType = Enum.ScaleType.Crop,
			ThemeData = {
				ImageColor3 = "Accent",
			},
		}, nil, Library),

		Creator:New("TextLabel", {
			Name = "TextLabel",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 21),
			ZIndex = 2147483640,
			FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Medium),
			Text = Library.WatermarkTitle,
			TextSize = 12,
			TextTransparency = 0.12,
			ThemeData = {
				TextColor3 = "Header",
			},
		}, nil, Library),
	}, Library)

	local function RGBString(Color: Color3): string
		return string.format(
			"%d, %d, %d",
			math.clamp(math.round(Color.R * 255), 0, 255),
			math.clamp(math.round(Color.G * 255), 0, 255),
			math.clamp(math.round(Color.B * 255), 0, 255)
		)
	end

	local function GetPing()
		local success, value = pcall(function()
			return services.Stats.PerformanceStats.Ping:GetValue()
		end)
		if success and typeof(value) == "number" then
			return math.round(value)
		end
		local ok, ping = pcall(function()
			return services.LocalPlayer:GetNetworkPing() * 1000
		end)
		return ok and math.round(ping) or 0
	end

	local FrameCount = 0
	local Elapsed = 0
	local FPS = 0

	local function UpdateText()
		local Theme = Library.CurrentTheme or {}
		local Good = Theme.Good or Color3.fromRGB(86, 171, 128)
		local Mid = Theme.Mid or Color3.fromRGB(181, 138, 87)
		local Bad = Theme.Bad or Color3.fromRGB(171, 94, 94)

		local FPSColor = FPS >= 60 and Good or (FPS >= 20 and Mid or Bad)
		local Ping = GetPing()
		local PingColor = Ping <= 60 and Good or (Ping <= 120 and Mid or Bad)

		WatermarkObject.TextLabel.Text = table.concat({
			Library.WatermarkTitle,
			services.LocalPlayer.Name,
			`<font color="rgb({RGBString(FPSColor)})">{FPS} FPS</font>`,
			`<font color="rgb({RGBString(PingColor)})">{Ping}ms</font>`,
		}, "  |  ")
	end

	UpdateText()

	Creator:AddSignal(services.RunService.Heartbeat, function(deltaTime: number)
		FrameCount += 1
		Elapsed += deltaTime
		if Elapsed >= 0.5 then
			FPS = math.floor(FrameCount / Elapsed + 0.5)
			FrameCount = 0
			Elapsed = 0
			UpdateText()
		end
	end)

	utilities:MakeDraggable(WatermarkObject, WatermarkObject)

	return WatermarkObject
end
