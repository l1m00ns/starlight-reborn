local ElementContainer = require("@root/Components/ElementContainer/Base")
local DependencyBoxModule = require("@root/Components/ElementContainer/DependencyBox")
local Creator = require("@root/Utilities/Creator")
local imageparser = require("@root/Utilities/ImageParser")
local Enums = require("@root/Utilities/Enums")

return function(
	GroupboxConfig: {
		Title: string,
		Icon: string? | number?,
		Column: Enums.GroupboxColumn?,
	},
	_Tab,
	Parent,
	Library
)
	local New = function(Class, Properties, Children)
		Creator:New(Class, Properties, Children, Library)
	end

	GroupboxConfig.Column = GroupboxConfig.Column or Enums.GroupboxColumns.Left

	local Groupbox = setmetatable({
		Column = GroupboxConfig.Column,
		Instance = nil,
		Config = GroupboxConfig,
		ElementContainer = nil,
		Elements = {},
		Library = Library,
	}, ElementContainer)

	local BaseZIndex = Library.Windows.MainWindow and Library.Windows.MainWindow.Instance.ZIndex or 0
	local IconImage = imageparser.GetAsset(GroupboxConfig.Icon)

	Groupbox.Instance = New("Frame", {
		Name = "Groupbox_" .. GroupboxConfig.Title,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		ZIndex = BaseZIndex + 2,
		Parent = Parent,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),

		New("TextLabel", {
			Name = "Header",
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.new(1, -12, 0, 26),
			ZIndex = BaseZIndex + 4,
			FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
			Text = GroupboxConfig.Title,
			TextTransparency = 0.1,
			TextYAlignment = Enum.TextYAlignment.Top,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 7),
				PaddingLeft = UDim.new(0, GroupboxConfig.Icon == nil and 6 or 27),
			}),
			New("ImageLabel", {
				Name = "Icon",
				Position = UDim2.fromOffset(1, 4),
				Size = UDim2.fromOffset(18, 18),
				ZIndex = BaseZIndex + 4,
				Image = IconImage,
				Visible = GroupboxConfig.Icon ~= nil,
				ScaleType = Enum.ScaleType.Crop,
				ImageTransparency = 0.1,
				ThemeData = {
					ImageColor3 = "PrimaryText",
				},
			}),
		}),

		New("Frame", {
			Name = "PART_Backdrop",
			Position = UDim2.fromOffset(1, 1),
			Size = UDim2.new(1, -2, 1, -2),
			ZIndex = BaseZIndex + 2,
			ThemeData = {
				BackgroundColor3 = "WindowBackground",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 6),
			}),
			New("UIStroke", {
				ThemeData = {
					Color = "ElementBackground",
				},
			}),
			New("Frame", {
				Name = "Inner",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -2, 1, -2),
				ZIndex = BaseZIndex + 3,
				ThemeData = {
					BackgroundColor3 = "GroupboxBackground",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 6),
				}),
			}),
		}),
	})
	Groupbox.ElementContainer = New("Frame", {
		Name = "PART_Content",
		Parent = Groupbox.Instance,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.new(1, 0, 0, 6),
		ZIndex = BaseZIndex + 3,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 14),
			PaddingLeft = UDim.new(0, 15),
			PaddingRight = UDim.new(0, 7),
			PaddingTop = UDim.new(0, 26),
		}),
		New("UIListLayout", {
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
		}),
	})

	function Groupbox:Set(NewGroupboxConfig: {
		Title: string,
		Icon: string? | number?,
		Column: number?,
	})
		if NewGroupboxConfig.Column ~= nil and NewGroupboxConfig.Column ~= Groupbox.Config.Column then
			warn("Starlight Interface Suite | Cannot change a Column after creation")
		end
		NewGroupboxConfig.Column = Groupbox.Config.Column
		Groupbox.Config = NewGroupboxConfig
		Groupbox.Instance.Header.Text = NewGroupboxConfig.Title
		Groupbox.Instance.Header.Icon.Image = imageparser.GetAsset(NewGroupboxConfig.Icon)
		Groupbox.Instance.Header.Icon.Visible = NewGroupboxConfig.Icon ~= nil
		Groupbox.Instance.Header.UIPadding.PaddingLeft = UDim.new(0, NewGroupboxConfig.Icon == nil and 6 or 27)
		Groupbox.Instance.Name = "Groupbox_" .. tostring(NewGroupboxConfig.Title or "")
	end

	function Groupbox:CreateDependencyBox(state, autoUpdate)
		local DependencyBox = DependencyBoxModule(state, autoUpdate, Library)
		DependencyBox.Instance.Parent = Groupbox.ElementContainer
		table.insert(Groupbox.Elements, DependencyBox)
		return DependencyBox
	end

	if Library.Windows.MainWindow then
		Creator:AddSignal(Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"), function()
			local Z = Library.Windows.MainWindow.Instance.ZIndex
			Groupbox.Instance.ZIndex = Z + 2
			Groupbox.Instance.Header.ZIndex = Z + 3
			Groupbox.Instance.Header.Icon.ZIndex = Z + 3
			Groupbox.Instance.PART_Backdrop.ZIndex = Z + 2
			Groupbox.Instance.PART_Backdrop.Inner.ZIndex = Z + 3
			Groupbox.ElementContainer.ZIndex = Z + 3
		end)
	end

	return Groupbox
end
