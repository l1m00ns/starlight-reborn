local binder = require("@packages/binder")
local TabboxPage = require("@root/Components/ElementContainer/TabboxPage")
local Creator = require("@root/Utilities/Creator")
local Enums = require("@root/Utilities/Enums")

return function(
	TabboxConfig: {
		Tabs: { [any]: string },
		SelectedTab: number | string?,
		Column: Enums.GroupboxColumn?,
	},
	_Tab,
	Parent,
	Library
)
	local New = function(Class, Properties, Children)
		Creator:New(Class, Properties, Children, Library)
	end

	if typeof(TabboxConfig.SelectedTab) == "string" then
		TabboxConfig.SelectedTab = table.find(TabboxConfig.Tabs, TabboxConfig.SelectedTab)
	end
	local SelectedIndex = TabboxConfig.SelectedTab or 1

	local Tabbox = {
		Type = "TABBOX",

		Column = TabboxConfig.Column,
		Instance = nil,
		Config = TabboxConfig,
		SelectedTab = nil,
		Tabs = {},
	}

	local BaseZIndex = Library.Windows.MainWindow and Library.Windows.MainWindow.Instance.ZIndex or 0

	Tabbox.Instance = New("Frame", {
		Name = "Tabbox",
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		ZIndex = BaseZIndex + 2,
		Parent = Parent,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		New("Frame", {
			Name = "Header",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(6, 6),
			Size = UDim2.new(1, -12, 0, 24),
			ZIndex = BaseZIndex + 2,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 10),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 2),
				PaddingTop = UDim.new(0, 1),
				PaddingRight = UDim.new(0, 2),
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
		New("Frame", {
			Name = "PART_Content",
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.fromOffset(0, 36),
			Size = UDim2.new(1, 0, 0, 16),
			ZIndex = BaseZIndex + 2,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
			New("UIPadding", {
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
			}),
			New("UIPageLayout", {
				Circular = true,
				EasingStyle = Enum.EasingStyle.Exponential,
				TweenTime = 0.2,
				Padding = UDim.new(0, 20),
			}),
		}),
	})
	Tabbox = binder.Wrap(Tabbox, {}, nil, {
		"Type",
	})

	if Library.Windows.MainWindow then
		Creator:AddSignal(Library.Windows.MainWindow.Instance:GetPropertyChangedSignal("ZIndex"), function()
			local Z = Library.Windows.MainWindow.Instance.ZIndex
			Tabbox.Instance.ZIndex = Z + 2
			Tabbox.Instance.Header.ZIndex = Z + 2
			for _, Tab in pairs(Tabbox.Instance.Header:GetChildren()) do
				if not Tab:IsA("TextButton") then
					continue
				end
				Tab.ZIndex = Z + 4
			end
			Tabbox.Instance.PART_Backdrop.ZIndex = Z + 2
			Tabbox.Instance.PART_Backdrop.Inner.ZIndex = Z + 3
			Tabbox.Instance.PART_Content.ZIndex = Z + 2
			for _, Page in pairs(Tabbox.Tabs) do
				Page.Instances.Navigator.ZIndex = Z + 4
				Page.Instances.Page.ZIndex = Z + 2
			end
		end)
	end

	function Tabbox:UpdateSize()
		if not Tabbox.Instance or not Tabbox.Instance.Parent then
			return
		end
		Tabbox.Instance.PART_Backdrop.Inner.Size = UDim2.new(
			1,
			-4,
			1,
			-4
		)
		Tabbox.Instance.PART_Backdrop.Size = UDim2.new(1, -2, 1, -2)
		Tabbox.Instance.PART_Backdrop.Position = UDim2.fromOffset(1, 1)
	end
	Creator:AddSignal(Tabbox.Instance.PART_Content:GetPropertyChangedSignal("AbsoluteSize"), Tabbox.UpdateSize)
	Tabbox.UpdateSize()

	function Tabbox:CreateTab(TabTitle, exists: boolean?)
		local tab = TabboxPage(TabTitle, Tabbox, Library)
		table.insert(Tabbox.Tabs, tab)
		tab.Instances.Navigator.LayoutOrder = #Tabbox.Tabs
		if Tabbox.SelectedTab == nil and #Tabbox.Tabs == 1 then
			tab:Select()
		end
		return tab
	end

	for _, TabTitle in ipairs(TabboxConfig.Tabs) do
		local tab = TabboxPage(TabTitle, Tabbox, Library)
		table.insert(Tabbox.Tabs, tab)
		tab.Instances.Navigator.LayoutOrder = #Tabbox.Tabs
	end
	if Tabbox.Tabs[SelectedIndex] then
		Tabbox.Tabs[SelectedIndex]:Select()
	elseif Tabbox.Tabs[1] then
		Tabbox.Tabs[1]:Select()
	end

	return Tabbox
end
