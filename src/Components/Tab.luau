local binder = require("@packages/binder")
local services = require("@root/Utilities/Services")
local Creator = require("@root/Utilities/Creator")
local Groupbox = require("@root/Components/ElementContainer/Groupbox")
local Tabbox = require("@root/Components/Tabbox")
local Enums = require("@root/Utilities/Enums")

local TabModule = {
	Window = nil,
	Library = nil,
	CurrentTab = nil,
	TabCount = 0,
}

function TabModule.Init(Window, Library)
	TabModule.Library = Library
	TabModule.Window = Window
	TabModule.CurrentTab = nil
	TabModule.TabCount = 0
	return TabModule
end

function TabModule:GetCurrentTabXPos()
	if not TabModule.CurrentTab then
		return 0
	end
	local Navigator = TabModule.CurrentTab.Instances.Navigator
	local TabBar = TabModule.Window.Instance.TabBar
	return Navigator.AbsolutePosition.X - TabBar.AbsolutePosition.X
end

local New = function(Class, Properties, Children)
	Creator:New(Class, Properties, Children, TabModule.Library)
end

function TabModule:New(Title: string)
	TabModule.TabCount += 1
	local Tab = {
		Type = "TAB",

		Title = Title,
		Instances = {
			Navigator = nil,
			Page = nil,
		},
		Boxes = {},
		TabIndex = TabModule.TabCount,
	}
	Tab = binder.Wrap(Tab, {}, nil, {
		"Type",
	})

	local WindowZIndex = TabModule.Window.Instance.ZIndex

	Tab.Instances.Navigator = New("TextButton", {
		Name = "Tab_" .. Title,
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 26),
		LayoutOrder = Tab.TabIndex,
		Parent = TabModule.Window.Instance.TabBar.Tabs,
		ZIndex = WindowZIndex + 1,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0.25, 0),
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 3),
			PaddingTop = UDim.new(0, 3),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
		}),
		New("TextLabel", {
			Name = "TextLabel",
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0, 1),
			ZIndex = WindowZIndex + 2,
			Text = Title,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTransparency = 1,
			ThemeData = {
				TextColor3 = "Accent",
			},
		}),
		New("TextLabel", {
			Name = "Grey",
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0, 1),
			ZIndex = WindowZIndex + 1,
			Text = Title,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTransparency = 0.3,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
		}),
	})

	Tab.Instances.Page = New("Frame", {
		Name = "Tab_" .. Title,
		Parent = TabModule.Window.Instance.Content,
		BackgroundTransparency = 1,
		LayoutOrder = Tab.TabIndex,
		Size = UDim2.fromScale(1, 1),
		ZIndex = WindowZIndex + 2,
		ClipsDescendants = true,
	}, {
		New("UIPadding", {
			Name = "HeaderBoxSpacing",
			PaddingTop = UDim.new(0, 0),
		}),
		New("Frame", {
			Name = "HeaderBox",
			Position = UDim2.fromOffset(2, 0),
			Size = UDim2.new(1, -4, 0, 0),
			Visible = false,
			ZIndex = WindowZIndex + 2,
			ThemeData = {
				BackgroundColor3 = "GroupboxBackground",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 6),
			}),
			New("UIStroke", {
				Transparency = 0.5,
				ThemeData = {
					Color = "Stroke",
				},
			}),
			New("TextLabel", {
				Name = "Header",
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.new(1, -16, 0, 21),
				ZIndex = WindowZIndex + 3,
				Text = "",
				TextSize = 14,
				TextTransparency = 0.12,
				TextYAlignment = Enum.TextYAlignment.Top,
				ThemeData = {
					TextColor3 = "Header",
				},
			}),
			New("TextLabel", {
				Name = "Paragraph",
				Position = UDim2.fromOffset(8, 24),
				Size = UDim2.new(1, -16, 0, 21),
				ZIndex = WindowZIndex + 3,
				Text = "",
				TextSize = 12,
				TextTransparency = 0.12,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true,
				ThemeData = {
					TextColor3 = "PrimaryText",
				},
			}),
		}),
		New("Folder", {
			Name = "Columns",
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 10),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
			}),
			New("ScrollingFrame", {
				Name = "Left",
				LayoutOrder = 0,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.5, 1),
				ZIndex = WindowZIndex + 2,
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
				}),
				New("UIPadding", {
					PaddingTop = UDim.new(0, 1),
					PaddingRight = UDim.new(0, 1),
				}),
			}),
			New("ScrollingFrame", {
				Name = "Right",
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.5, 1),
				ZIndex = WindowZIndex + 2,
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
				}),
				New("UIPadding", {
					PaddingTop = UDim.new(0, 1),
					PaddingRight = UDim.new(0, 1),
				}),
			}),
		}),
	})

	Creator:AddSignal(Tab.Instances.Navigator.MouseButton1Click, function()
		TabModule:SelectTab(Tab)
	end)

	function Tab:Set(newTitle: string)
		Tab.Title = newTitle
		Tab.Instances.Navigator.TextLabel.Text = newTitle
		Tab.Instances.Navigator.Grey.Text = newTitle
		Tab.Instances.Navigator.Name = "Tab_" .. newTitle
		Tab.Instances.Page.Name = "Tab_" .. newTitle
		if TabModule.CurrentTab == Tab then
			TabModule:SelectTab(Tab)
		end
	end

	function Tab:SetHeaderBox(Header: string, Content: string, Color: Color3?)
		local HeaderBox = Tab.Instances.Page.HeaderBox
		if not Color then
			Creator:AddThemeObject(HeaderBox, { BackgroundColor3 = "GroupboxBackground" }, TabModule.Library)
			Creator:AddThemeObject(HeaderBox.UIStroke, { Color = "Stroke" }, TabModule.Library)
			Creator:AddThemeObject(HeaderBox.Header, { TextColor3 = "Header" }, TabModule.Library)
			Creator:AddThemeObject(HeaderBox.Paragraph, { TextColor3 = "PrimaryText" }, TabModule.Library)
			HeaderBox.UIStroke.Transparency = 0.5
		else
			Creator.ThemeRegistry[HeaderBox] = nil
			Creator.ThemeRegistry[HeaderBox.UIStroke] = nil
			Creator.ThemeRegistry[HeaderBox.Header] = nil
			Creator.ThemeRegistry[HeaderBox.Paragraph] = nil

			HeaderBox.BackgroundColor3 = Color
			HeaderBox.UIStroke.Color = Color
			HeaderBox.Header.TextColor3 = Color
			HeaderBox.Paragraph.TextColor3 = Color
			HeaderBox.UIStroke.Transparency = 0.5
		end

		HeaderBox.Header.Text = Header or ""
		HeaderBox.Paragraph.Text = Content or ""
		HeaderBox.Paragraph.Size = UDim2.new(1, -16, 0, math.huge)
		local bounds = HeaderBox.Paragraph.TextBounds.Y
		HeaderBox.Paragraph.Size = UDim2.new(1, -16, 0, bounds + 9)
		local HeaderHeight = bounds + 39
		HeaderBox.Size = UDim2.new(1, -4, 0, HeaderHeight)
		HeaderBox.Position = UDim2.fromOffset(2, 0)
		HeaderBox.Visible = true
		for _, Column in ipairs({ Tab.Instances.Page.Columns.Left, Tab.Instances.Page.Columns.Right }) do
			Column.Position = UDim2.fromOffset(0, HeaderHeight + 6)
			Column.Size = UDim2.new(0.5, 0, 1, -(HeaderHeight + 6))
		end
	end

	Creator:AddSignal(TabModule.Window.Instance:GetPropertyChangedSignal("ZIndex"), function()
		local Z = TabModule.Window.Instance.ZIndex
		Tab.Instances.Navigator.ZIndex = Z + 1
		Tab.Instances.Navigator.TextLabel.ZIndex = Z + 2
		Tab.Instances.Navigator.Grey.ZIndex = Z + 2

		Tab.Instances.Page.ZIndex = Z + 2
		Tab.Instances.Page.HeaderBox.ZIndex = Z + 2
		Tab.Instances.Page.HeaderBox.Header.ZIndex = Z + 3
		Tab.Instances.Page.HeaderBox.Paragraph.ZIndex = Z + 3
		Tab.Instances.Page.Columns.Left.ZIndex = Z + 2
		Tab.Instances.Page.Columns.Right.ZIndex = Z + 2
		for _, Box in pairs(Tab.Boxes) do
			if Box.Instance then
				Box.Instance.ZIndex = Z + 2
			end
		end
	end)

	function Tab:CreateGroupbox(GroupboxConfig: {
		Title: string,
		Icon: string? | number?,
		Column: Enums.GroupboxColumn?,
	})
		GroupboxConfig.Column = GroupboxConfig.Column or Enums.GroupboxColumns.Left
		local parent = (GroupboxConfig.Column == Enums.GroupboxColumns.Left) and Tab.Instances.Page.Columns.Left
			or Tab.Instances.Page.Columns.Right
		local box = Groupbox(GroupboxConfig, Tab, parent, TabModule.Library)
		table.insert(Tab.Boxes, box)
		return box
	end

	function Tab:CreateTabbox(TabboxConfig: {
		Tabs: { [any]: string },
		SelectedTab: number | string?,
		Column: Enums.GroupboxColumn?,
	})
		TabboxConfig.Column = TabboxConfig.Column or Enums.GroupboxColumns.Left
		local parent = (TabboxConfig.Column == Enums.GroupboxColumns.Left) and Tab.Instances.Page.Columns.Left
			or Tab.Instances.Page.Columns.Right
		local box = Tabbox(TabboxConfig, Tab, parent, TabModule.Library)
		table.insert(Tab.Boxes, box)
		return box
	end

	return Tab
end

function TabModule:SelectTab(Tab)
	if not Tab or TabModule.Window == nil then
		return
	end
	TabModule.CurrentTab = Tab

	services.TweenService
		:Create(
			Tab.Instances.Navigator.TextLabel,
			TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
			{ TextTransparency = 0 }
		)
		:Play()
	for _, OtherTab in pairs(TabModule.Window.Tabs) do
		if OtherTab == Tab then
			continue
		end
		services.TweenService
			:Create(
				OtherTab.Instances.Navigator.TextLabel,
				TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
				{ TextTransparency = 1 }
			)
			:Play()
	end
	local Indicator = TabModule.Window.Instance.TabBar.ActiveIndicator
	Indicator.Visible = true
	Indicator.Size = UDim2.fromOffset(Tab.Instances.Navigator.AbsoluteSize.X, 26)
	services.TweenService
		:Create(
			Indicator,
			TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
			{ Position = UDim2.fromOffset(TabModule:GetCurrentTabXPos(), 1) }
		)
		:Play()
	TabModule.Window.Instance.Content.UIPageLayout:JumpTo(Tab.Instances.Page)
end

return TabModule
