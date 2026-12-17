local binder = require("@packages/binder")
local Creator = require("@root/Utilities/Creator")
local services = require("@root/Utilities/Services")

return function(
	Config: {
		Name: string?,
		Object: Instance?,
		CFrame: CFrame?,
		Distance: number?,
		Size: number?,
		Rotate: boolean?,
		Callback: ((cframe: CFrame) -> any)?,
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

	local ViewportElement = {
		Type = "VIEWPORT",
		Config = Config,
	}

	local Height = Config.Size or 140
	local Distance = Config.Distance or 6
	local CFrameValue = Config.CFrame or CFrame.new(0, 0, -Distance) * CFrame.Angles(0, math.rad(20), 0)
	local Rotating = false
	local LastMouse = Vector2.new()

	local Camera = Instance.new("Camera")
	Camera.FieldOfView = 60
	Camera.Parent = nil

	local ViewportFrame = New("ViewportFrame", {
		Name = "Viewport",
		Active = true,
		Size = UDim2.new(1, -4, 1, -4),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = BaseZIndex() + 4,
		Ambient = Color3.fromRGB(160, 160, 160),
		LightColor = Color3.fromRGB(255, 255, 255),
		CurrentCamera = Camera,
	}, {
		Camera,
	})

	local function UpdateCamera()
		Camera.CFrame = CFrameValue
	end
	UpdateCamera()

	local function SetObject(Object: Instance?)
		for _, child in pairs(ViewportFrame:GetChildren()) do
			if child ~= Camera and not child:IsA("Camera") then
				child:Destroy()
			end
		end
		if Object then
			local Clone = Object:Clone()
			Clone.Parent = ViewportFrame
		end
	end
	if ViewportElement.Config.Object then
		SetObject(ViewportElement.Config.Object)
	end

	ViewportElement.Instance = New("Frame", {
		Parent = Container.ElementContainer,
		Name = "Viewport_" .. tostring(ViewportElement.Config.Name or "Element"),
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, Height),
		ZIndex = BaseZIndex() + 3,
	}, {
		New("Frame", {
			Name = "Backdrop",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = BaseZIndex() + 3,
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
		ViewportFrame,
	})

	if Config.Rotate ~= false then
		Creator:AddSignal(ViewportFrame.InputBegan, function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Rotating = true
				LastMouse = Vector2.new(input.Position.X, input.Position.Y)
			end
		end)
		Creator:AddSignal(services.UserInputService.InputEnded, function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Rotating = false
			end
		end)
		Creator:AddSignal(services.UserInputService.InputChanged, function(input: InputObject)
			if not Rotating then
				return
			end
			if
				input.UserInputType ~= Enum.UserInputType.MouseMovement
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end
			local Current = Vector2.new(input.Position.X, input.Position.Y)
			local Delta = Current - LastMouse
			LastMouse = Current
			local PitchAngles, YawAngles = CFrameValue:ToOrientation()
			local Yaw = YawAngles - Delta.X * 0.01
			local Pitch = math.clamp(PitchAngles + Delta.Y * 0.01, math.rad(-80), math.rad(80))
			local Position = CFrameValue.Position
			CFrameValue = CFrame.new(Position) * CFrame.fromOrientation(Pitch, Yaw, 0)
			UpdateCamera()
			if ViewportElement.Config.Callback then
				ViewportElement.Config.Callback(CFrameValue)
			end
		end)
	end

	ViewportElement.Config = binder.Wrap(ViewportElement.Config, {
		Name = function(value)
			ViewportElement.Instance.Name = "Viewport_" .. tostring(value)
		end,
		Object = function(value)
			SetObject(value)
		end,
		CFrame = function(value)
			if typeof(value) == "CFrame" then
				CFrameValue = value
				UpdateCamera()
			end
		end,
		Distance = function(value)
			Distance = value or 6
		end,
		Size = function(value)
			if typeof(value) == "number" then
				ViewportElement.Instance.Size = UDim2.new(1, 0, 0, value)
			end
		end,
	})

	if Library.Windows.MainWindow then
		Creator:AddSignal(
			Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
			function()
				local Z = BaseZIndex()
				ViewportElement.Instance.ZIndex = Z + 3
				ViewportElement.Instance.Backdrop.ZIndex = Z + 3
				ViewportElement.Instance.Viewport.ZIndex = Z + 4
			end
		)
	end

	function ViewportElement:Destroy()
		ViewportElement.Instance:Destroy()
		ViewportElement = nil
	end

	return ViewportElement
end
