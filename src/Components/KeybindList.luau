local services = require("@root/Utilities/Services")
local Creator = require("@root/Utilities/Creator")
local utilities = require("@root/Utilities/Init")
local Menu = require("@root/Components/Menu")
local KeybindMaps = require("@root/Utilities/KeybindMaps")

local module = {
	IsBypassLibraryMinimized = true,
	IsKeybindList = true,
	Icon = 72407002146102,
	Title = "Hotkeys",
	Window = nil,
}
local New = function(Class, Properties, Children)
	return Creator:New(Class, Properties, Children, module.Library)
end

local function KeyLabel(key: Enum.KeyCode): string
	return KeybindMaps[key] or (tostring(key):gsub("^Enum%.KeyCode%.", ""))
end

function module.Init(Library)
	module.Library = Library

	module.Instance = New("Frame", {
		Name = "KeybindList",
		Parent = Library.Instance,
		Visible = false,
		Position = UDim2.fromOffset(12, 51),
		Size = UDim2.fromOffset(172, 58),
		LayoutOrder = 9999,
		ZIndex = 0,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
		New("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1.5,
			Transparency = 0.78,
		}, {
			New("UIGradient", {
				Name = "Accent",
				Rotation = -67,
				ThemeData = {
					"Accent",
					"WindowBackground",
				},
			}),
		}),
		New("Frame", {
			Name = "DropShadowHolder",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = -1,
		}, {
			New("AntumbraShadow", {
				Size = UDim2.new(1, 30, 1, 30),
				ZIndex = -2,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("PenumbraShadow", {
				Size = UDim2.new(1, 16, 1, 16),
				ZIndex = -2,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("UmbraShadow", {
				Size = UDim2.new(1, 20, 1, 20),
				ZIndex = -2,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
		}),
		New("Frame", {
			Name = "Topbar",
			Active = true,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 8),
			Size = UDim2.new(1, -20, 0, 24),
			ZIndex = 1,
		}, {
			New("Folder", {
				Name = "Header",
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 6),
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				New("ImageLabel", {
					Name = "Icon",
					Size = UDim2.fromOffset(20, 20),
					ZIndex = 1,
					Image = "rbxassetid://" .. tostring(module.Icon),
					ScaleType = Enum.ScaleType.Fit,
					ThemeData = {
						ImageColor3 = "Accent",
					},
				}),
				New("TextLabel", {
					Name = "Title",
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, 20),
					ZIndex = 1,
					Text = module.Title,
					FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Medium),
					ThemeData = {
						TextColor3 = "Accent",
					},
				}),
			}),
		}),
		New("Frame", {
			Name = "Divider",
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 10, 0, 34),
			Size = UDim2.new(1, -20, 0, 8),
		}, {
			New("Frame", {
				Name = "PART_Line",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 0, 0, 1),
				ThemeData = {
					BackgroundColor3 = "Accent",
				},
			}, {
				New("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.00, 0.73),
						NumberSequenceKeypoint.new(0.37, 0.20),
						NumberSequenceKeypoint.new(0.92, 0.86),
						NumberSequenceKeypoint.new(1.00, 0.74),
					}),
				}),
			}),
		}),
		New("Frame", {
			Name = "List",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 46),
			Size = UDim2.new(1, -24, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 3),
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
		}),
	})

	Creator:AddSignal(services.UserInputService.InputBegan, function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if utilities:MouseIsOverFrame(module.Instance, Vector2.new(services.Mouse.X, services.Mouse.Y)) then
				if module.Library.ActiveWindow ~= module then
					local passthrough = true
					for _, window in pairs(module.Library.Windows) do
						if
							window.Instance
							and utilities:MouseIsOverFrame(
								window.Instance,
								Vector2.new(services.Mouse.X, services.Mouse.Y)
							)
						then
							passthrough = false
						end
					end
					if passthrough then
						module.Library.ActiveWindow = module
						module.Instance.ZIndex = 100
					end
				end
			elseif module.Library.ActiveWindow == module then
				module.Library.ActiveWindow = nil
				module.Instance.ZIndex = 0
			end
		end
	end)

	Creator:AddSignal(module.Instance:GetPropertyChangedSignal("ZIndex"), function()
		local Base = module.Instance.ZIndex
		module.Instance.DropShadowHolder.antumbraShadow.ZIndex = Base - 1
		module.Instance.DropShadowHolder.penumbraShadow.ZIndex = Base - 1
		module.Instance.DropShadowHolder.umbraShadow.ZIndex = Base - 1
		module.Instance.Topbar.ZIndex = Base + 1
		module.Instance.Topbar.Header.Icon.ZIndex = Base + 1
		module.Instance.Topbar.Header.Title.ZIndex = Base + 1
		module.Instance.Divider.ZIndex = Base + 1
		module.Instance.Divider.PART_Line.ZIndex = Base + 1
		for _, row in pairs(module.Instance.List:GetChildren()) do
			if row:IsA("Frame") then
				row.ZIndex = Base + 1
				row.NameLabel.ZIndex = Base + 1
				row.KeyLabel.ZIndex = Base + 1
			end
		end
	end)

	utilities:MakeDraggable(module.Instance.Topbar, module.Instance)
	Menu.Update(module)
	module:Update()
end

function module:Update()
	if not module.Instance then
		return
	end

	local List = module.Instance.List
	for _, child in pairs(List:GetChildren()) do
		if not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end

	local Entries = {}
	local Registered = module.Library.RegisteredKeybinds or {}
	for Name, Data in pairs(Registered) do
		table.insert(Entries, { Name = Name, Data = Data })
	end
	table.sort(Entries, function(a, b)
		return tostring(a.Name):lower() < tostring(b.Name):lower()
	end)

	local Base = module.Instance.ZIndex

	if #Entries == 0 then
		New("TextLabel", {
			Name = "Empty",
			Parent = List,
			Size = UDim2.new(1, 0, 0, 16),
			ZIndex = Base + 1,
			Text = "No keybinds bound",
			TextSize = 11,
			TextTransparency = 0.45,
			TextXAlignment = Enum.TextXAlignment.Center,
			ThemeData = {
				TextColor3 = "SecondaryText",
			},
		})
	else
		for Index, Entry in ipairs(Entries) do
			local Data = Entry.Data
			local IsActive = Data.Active == true
			New("Frame", {
				Name = "Keybind_" .. tostring(Entry.Name),
				Parent = List,
				LayoutOrder = Index,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 16),
				ZIndex = Base + 1,
			}, {
				New("TextLabel", {
					Name = "NameLabel",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.new(1, -58, 0, 16),
					ZIndex = Base + 1,
					Text = tostring(Entry.Name),
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					ThemeData = {
						TextColor3 = IsActive and "Accent" or "PrimaryText",
					},
				}),
				New("TextLabel", {
					Name = "KeyLabel",
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromOffset(52, 16),
					ZIndex = Base + 1,
					FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
					Text = KeyLabel(Data.Keybind),
					TextSize = 10,
					TextTransparency = 0.15,
					TextXAlignment = Enum.TextXAlignment.Right,
					ThemeData = {
						TextColor3 = IsActive and "Accent" or "SecondaryText",
					},
				}),
			})
		end
	end

	local Rows = 0
	for _, child in pairs(List:GetChildren()) do
		if child:IsA("Frame") or child:IsA("TextLabel") then
			Rows += 1
		end
	end
	local ListHeight = Rows * 19
	List.Size = UDim2.new(1, -24, 0, ListHeight)
	module.Instance.Size = UDim2.fromOffset(172, 46 + ListHeight + 10)
end

return module
