local services = require("@root/Utilities/Services")
local Creator = require("@root/Utilities/Creator")
local imageparser = require("@root/Utilities/ImageParser")

return function(GUI: ScreenGui, Library)
	local Holder = Creator:New("Folder", {
		Name = "BackgroundFX",
		Parent = GUI,
	}, nil, Library)

	local Darkener = Creator:New("Frame", {
		Name = "Background",
		Visible = false,
		BackgroundTransparency = 0.2,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -10000,
		Parent = Holder,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, nil, Library)
	local Snowfall = Creator:New("ImageLabel", {
		Name = "Snowfall",
		Visible = false,
		Position = UDim2.fromScale(-1, -1),
		Size = UDim2.fromScale(2, 2),
		ZIndex = -10000 + 1,
		Parent = Holder,
		Image = imageparser.GetAsset("SnowfallBackground"),
		ImageTransparency = 0.7,
		ScaleType = Enum.ScaleType.Crop,
		ThemeData = {
			ImageColor3 = "White",
		},
	}, nil, Library)

	services.TweenService
		:Create(
			Snowfall,
			TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, true),
			{ Position = UDim2.fromScale(0, 0.05) }
		)
		:Play()

	local BlurBG = Creator:New("Frame", {
		Name = "BlurBackground",
		Visible = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -10000 - 1,
		Parent = Holder,
	}, nil, Library)
	local Blur = Creator:New("UIBlur", {
		Name = "Blur",
		Enabled = false,
		Parent = BlurBG,
		Strength = Enum.UIBlurStrength.Medium,
		Color = Color3.fromRGB(255, 255, 255),
	}, nil, Library)

	return {
		Darkener = Darkener,
		Snowfall = Snowfall,
		Blur = Blur,
	}
end
