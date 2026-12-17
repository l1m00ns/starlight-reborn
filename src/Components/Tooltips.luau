local Utilities = require("@root/Utilities/Init")
local services = require("@root/Utilities/Services")
local Creator = require("@root/Utilities/Creator")
local ImageParser = require("@root/Utilities/ImageParser")

local module = {}

local New = function(Class, Properties, Children)
	Creator:New(Class, Properties, Children, module.Library)
end

function module.Init(Library)
	module.Library = Library

	module.Instance = New("Folder", {
		Name = "Tooltips",
		Parent = Library.Instance,
	}, {
		New("Folder", {
			Name = "Popups",
		}),
	})
end

function module.AddTooltip(hoverobject: GuiObject, text: string?)
	local Tooltip = {}

	Tooltip.Instance = New("Frame", {
		Name = "Tooltip_" .. hoverobject.Name,
		Parent = module.Instance.Popups,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
		ZIndex = 2147483590,
		Visible = false,
		ThemeData = {
			BackgroundColor3 = "ElementBackground",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		New("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1,
			Transparency = 0.78,
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 6),
			PaddingTop = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 9),
			PaddingRight = UDim.new(0, 9),
		}),
		New("TextLabel", {
			Name = "Text",
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.fromOffset(0, 0),
			ZIndex = 2147483591,
			FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Medium),
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
		}, {
			New("UISizeConstraint", {
				MaxSize = Vector2.new(220, math.huge),
			}),
		}),
	})

	Tooltip.Hover = New("Frame", {
		Name = "Tooltip",
		Parent = hoverobject,
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -2, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		ZIndex = 6,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		New("UIStroke", {
			Transparency = 0.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
		New("ImageLabel", {
			Name = "Icon",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(10, 10),
			ZIndex = 6,
			Image = ImageParser.GetAsset("TooltipIcon"),
			ThemeData = {
				ImageColor3 = "TooltipIcon",
			},
		}),
	})

	local showToken = 0
	Creator:AddSignal(Tooltip.Hover.MouseEnter, function()
		if Utilities:Trim(Tooltip.Instance.Text.Text or "") == "" then
			return
		end
		showToken += 1
		local token = showToken
		task.delay(0.5, function()
			if token ~= showToken then
				return
			end
			Tooltip.Instance.Visible = true
			local Hover = Tooltip.Hover
			local Viewport = services.Camera.ViewportSize
			local Size = Tooltip.Instance.AbsoluteSize
			local X = Hover.AbsolutePosition.X + Hover.AbsoluteSize.X / 2 - Size.X / 2
			X = math.clamp(X, 6, math.max(6, Viewport.X - Size.X - 6))
			local Y = Hover.AbsolutePosition.Y - Size.Y - 8
			if Y < 6 then
				Y = Hover.AbsolutePosition.Y + Hover.AbsoluteSize.Y + 8
			end
			Tooltip.Instance.Position = UDim2.fromOffset(X, Y)
		end)
	end)
	Creator:AddSignal(Tooltip.Hover.MouseLeave, function()
		showToken += 1
		Tooltip.Instance.Visible = false
	end)

	function Tooltip.UpdateText(newText: string?)
		local Text = Utilities:Trim(newText or "")
		Tooltip.Hover.Visible = Text ~= ""
		Tooltip.Instance.Text.Text = Text
		if Text == "" then
			Tooltip.Instance.Visible = false
		end
	end
	Tooltip.UpdateText(text)

	function Tooltip:Destroy()
		Tooltip.Instance:Destroy()
		Tooltip.Hover:Destroy()
		Tooltip = nil
	end

	return Tooltip
end

return module
