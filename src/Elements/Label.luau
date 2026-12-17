local binder = require("@packages/binder")
local Creator = require("@root/Utilities/Creator")

return function(
	Config: string | {
		Name: string?,
		Text: string?,
		Description: string?,
		Color: Color3?,
	},
	Container,
	Library
)
	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	if typeof(Config) == "string" then
		Config = { Text = Config }
	end
	if not Config.Text and not Config.Name then
		Config.Text = ""
	end

	local function BaseZIndex()
		return Library.Windows.MainWindow and Library.Windows.MainWindow.Instance.ZIndex or 0
	end

	local HasDescription = Config.Description ~= nil
	local Height = HasDescription and 42 or 20

	local Label = {
		Type = "LABEL",
		Config = Config,
	}

	local ZIndex = BaseZIndex()
	local Title = New("TextLabel", {
		Name = "Label",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 18),
		ZIndex = ZIndex + 3,
		FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
		Text = (Label.Config.Text or Label.Config.Name) or "",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ThemeData = {
			TextColor3 = "PrimaryText",
		},
	})

	Label.Instance = New("Frame", {
		Parent = Container.ElementContainer,
		Name = "Label_" .. tostring(Label.Config.Name or Label.Config.Text or "Text"),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, Height),
		ZIndex = ZIndex + 3,
	}, {
		Title,
	})

	if Label.Config.Color then
		Title.TextColor3 = Label.Config.Color
	elseif Label.Config.Description ~= nil then
		New("TextLabel", {
			Name = "Description",
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromOffset(0, 20),
			Size = UDim2.new(1, 0, 0, 18),
			ZIndex = ZIndex + 3,
			FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Medium),
			Text = Label.Config.Description,
			TextSize = 11,
			TextTransparency = 0.2,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ThemeData = {
				TextColor3 = "SecondaryText",
			},
			Parent = Label.Instance :: Instance,
		})
	end

	Label.Config = binder.Wrap(Label.Config, {
		Name = function(value)
			Title.Text = value
		end,
		Text = function(value)
			Title.Text = value
		end,
		Description = function(value)
			local Description = Label.Instance.Description
			if Description then
				Description.Text = value or ""
			end
		end,
		Color = function(value)
			if value then
				Title.TextColor3 = value
			else
				Creator:AddThemeObject(Title, { TextColor3 = "PrimaryText" }, Library)
			end
		end,
	})
	if Label.Config.Color then
		Title.TextColor3 = Label.Config.Color
		Creator.ThemeRegistry[Title] = nil
	end

	if Library.Windows.MainWindow then
		Creator:AddSignal(
			Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"),
			function()
				local Z = BaseZIndex()
				Label.Instance.ZIndex = Z + 3
				Label.Instance.Label.ZIndex = Z + 3
				if Label.Instance.Description then
					Label.Instance.Description.ZIndex = Z + 3
				end
			end
		)
	end

	function Label:Destroy()
		Label.Instance:Destroy()
		Label = nil
	end

	return Label
end
