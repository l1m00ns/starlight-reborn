local binder = require("@packages/binder")
local Creator = require("@root/Utilities/Creator")
local utilities = require("@root/Utilities/Init")
local ImageParser = require("@root/Utilities/ImageParser")

return function(
	Config: {
		Name: string?,
		Image: number | string,
		Size: UDim2 | number?,
		ScaleType: Enum.ScaleType?,
		Callback: (() -> any)?,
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

	local function ResolveImage(Image: number | string): string
		if typeof(Image) == "number" then
			return "rbxassetid://" .. tostring(Image)
		end
		return ImageParser.GetAsset(Image) or tostring(Image)
	end

	local Height = 120
	if typeof(Config.Size) == "number" then
		Height = Config.Size
	elseif typeof(Config.Size) == "UDim2" and Config.Size.Y.Offset > 0 then
		Height = Config.Size.Y.Offset
	end

	local ImageElement = {
		Type = "IMAGE",
		Config = Config,
	}

	local ZIndex = BaseZIndex()

	local ImageLabel = New("ImageLabel", {
		Name = "Image",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		ZIndex = ZIndex + 4,
		Image = ResolveImage(ImageElement.Config.Image),
		ScaleType = ImageElement.Config.ScaleType or Enum.ScaleType.Fit,
		BackgroundTransparency = 1,
	})

	ImageElement.Instance = New("Frame", {
		Parent = Container.ElementContainer,
		Name = "Image_" .. tostring(ImageElement.Config.Name or "Element"),
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, Height),
		ZIndex = ZIndex + 3,
	}, {
		New("Frame", {
			Name = "Backdrop",
			Active = true,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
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
		}),
		ImageLabel,
	})

	if ImageElement.Config.Callback then
		local Button = New("TextButton", {
			Name = "Interact",
			Size = UDim2.fromScale(1, 1),
			ZIndex = ZIndex + 5,
			Parent = ImageElement.Instance,
		})
		Creator:AddSignal(Button.MouseButton1Click, function()
			if not utilities:SafeCallback(ImageElement.Config.Callback) then
				local Error = New("Frame", {
					Name = "Error",
					BackgroundTransparency = 0.7,
					Size = UDim2.fromScale(1, 1),
					ZIndex = ZIndex + 5,
					Parent = ImageElement.Instance,
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(0, 4),
					}),
				})
				Creator:AddThemeObject(Error, { BackgroundColor3 = "Bad" }, Library)
				task.delay(0.35, function()
					if Error.Parent then
						Error:Destroy()
					end
				end)
			end
		end)
	end

	ImageElement.Config = binder.Wrap(ImageElement.Config, {
		Image = function(value)
			ImageLabel.Image = ResolveImage(value)
		end,
		Name = function(value)
			ImageElement.Instance.Name = "Image_" .. tostring(value)
		end,
		Size = function(value)
			if typeof(value) == "number" then
				ImageElement.Instance.Size = UDim2.new(1, 0, 0, value)
			elseif typeof(value) == "UDim2" then
				ImageElement.Instance.Size = value
			end
		end,
		ScaleType = function(value)
			ImageLabel.ScaleType = value or Enum.ScaleType.Fit
		end,
	})

	if Library.Windows.MainWindow then
		Creator:AddSignal(
			Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
			function()
				local Z = BaseZIndex()
				ImageElement.Instance.ZIndex = Z + 3
				ImageElement.Instance.Backdrop.ZIndex = Z + 3
				ImageElement.Instance.Image.ZIndex = Z + 4
				if ImageElement.Instance:FindFirstChild("Interact") then
					ImageElement.Instance.Interact.ZIndex = Z + 5
				end
			end
		)
	end

	function ImageElement:Destroy()
		ImageElement.Instance:Destroy()
		ImageElement = nil
	end

	return ImageElement
end
