local services = require("@root/Utilities/Services")
local Creator = require("@root/Utilities/Creator")
local ImageParser = require("@root/Utilities/ImageParser")

local module = {}
local NotificationCount = 0

local function ResolveIcon(Icon): string
	if typeof(Icon) == "number" then
		return "rbxassetid://" .. tostring(Icon)
	end
	if typeof(Icon) == "string" then
		if Icon:match("^%d+$") then
			return "rbxassetid://" .. Icon
		end
		return ImageParser.GetAsset(Icon) or Icon
	end
	return ImageParser.GetAsset("MainWindowIcon") or ""
end

function module.Init(Library)
	module.Library = Library
	if Library.Instance:FindFirstChild("NotificationHolder") then
		return
	end

	Creator:New("Frame", {
		Parent = Library.Instance,
		Name = "NotificationHolder",
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(300, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 2147483640,
	}, {
		Creator:New("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		}, nil, Library),
	}, Library)
end

function module:Notify(data: {
	Title: string,
	Icon: string? | number?,
	Duration: number?,
})
	if not self.Library then
		warn("Starlight Interface Suite | Notification system is not initialised")
		return nil
	end
	if data.Icon == nil then
		data.Icon = 110935784457491
	end
	if data.Title == nil then
		data.Title = ""
	end

	NotificationCount += 1
	local Library = self.Library
	local Holder = Library.Instance:FindFirstChild("NotificationHolder")
	if not Holder then
		module.Init(Library)
		Holder = Library.Instance.NotificationHolder
	end

	local Notification = Creator:New("Frame", {
		Parent = Holder,
		Name = data.Title ~= "" and data.Title or "Notification",
		LayoutOrder = NotificationCount,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		ZIndex = 2147483642,
		ClipsDescendants = false,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		Creator:New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}, nil, Library),
		Creator:New("UIPadding", {
			PaddingBottom = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}, nil, Library),
		Creator:New("UIStroke", {
			Thickness = 1.5,
			Transparency = 0.78,
			ThemeData = {
				Color = "Accent",
			},
		}, nil, Library),

		Creator:New("Frame", {
			Name = "DropShadowHolder",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			Creator:New("AntumbraShadow", {
				Size = UDim2.new(1, 40, 1, 40),
				ZIndex = 2147483641,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}, nil, Library),
			Creator:New("PenumbraShadow", {
				Size = UDim2.new(1, 20, 1, 20),
				ZIndex = 2147483641,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}, nil, Library),
			Creator:New("UmbraShadow", {
				Size = UDim2.new(1, 20, 1, 20),
				ZIndex = 2147483641,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}, nil, Library),
		}, Library),

		Creator:New("ImageLabel", {
			Name = "Icon",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			ZIndex = 2147483643,
			Image = ResolveIcon(data.Icon),
			ScaleType = Enum.ScaleType.Crop,
			ThemeData = {
				ImageColor3 = "PrimaryText",
			},
		}, nil, Library),

		Creator:New("TextLabel", {
			Name = "Text",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 26, 0.5, 0),
			Size = UDim2.new(1, -26, 0, 20),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 2147483643,
			FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
			Text = data.Title,
			TextSize = 12,
			TextTransparency = 0.12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ThemeData = {
				TextColor3 = "Header",
			},
		}, nil, Library),
	}, Library)

	local function Dismiss()
		if not Notification.Parent then
			return
		end
		pcall(function()
			Notification.Icon.Visible = false
		end)
		local collapse = services.TweenService:Create(
			Notification,
			TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{ Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 }
		)
		collapse:Play()
		task.delay(0.36, function()
			if Notification.Parent then
				Notification:Destroy()
			end
		end)
	end

	Notification.BackgroundTransparency = 1
	task.defer(function()
		if not Notification.Parent then
			return
		end
		local Bounds = Notification.Text.TextBounds.Y
		local Height = math.max(36, Bounds + 16)
		Notification.Visible = true
		local expand = services.TweenService:Create(
			Notification,
			TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{ Size = UDim2.new(1, 0, 0, Height), BackgroundTransparency = 0 }
		)
		expand:Play()
	end)

	Creator:New("TextButton", {
		Name = "Interact",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2147483644,
		Text = "",
		Parent = Notification,
	}, nil, Library)

	Notification:FindFirstChild("Interact").MouseButton1Click:Connect(Dismiss)

	local Duration = data.Duration
	if Duration == nil then
		Duration = math.clamp(#data.Title * 0.05 + 2.5, 3, 10)
	end
	if Duration >= 0 then
		task.delay(Duration, Dismiss)
	end

	return Notification
end

return module
