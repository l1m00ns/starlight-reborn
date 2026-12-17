local Creator = require("@root/Utilities/Creator")
local utilities = require("@root/Utilities/Init")

return function(
	ModalConfig: {
		Title: string,
		Content: string?,
		AllowBackgroundExit: boolean?,
		Actions: {
			Primary: {
				Name: string,
				Callback: (() -> nil)?,
			},
			Danger: {
				Name: string,
				Callback: (() -> nil)?,
			},
			[any]: {
				Name: string,
				Callback: (() -> nil)?,
			},
		}?,
	},
	holder,
	Library
)
	local New = function(Class, Properties, Children)
		Creator:New(Class, Properties, Children, Library)
	end

	local Modal = {
		Type = "MODAL",
		Instance = nil,
	}

	if not ModalConfig.Content then
		ModalConfig.Content = ""
	end
	if not ModalConfig.Actions or next(ModalConfig.Actions) == nil then
		ModalConfig.Actions = {
			Secondary = {
				Name = "Cancel",
				Callback = function() end,
			},
		}
	end

	holder.Visible = true

	Modal.Instance = New("Frame", {
		Name = "MODAL_" .. ModalConfig.Title,
		Parent = holder,
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(340, 100),
		ZIndex = holder.ZIndex + 2,
		ThemeData = {
			BackgroundColor3 = "WindowBackground",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
		New("UIStroke", {
			Transparency = 0.7,
			Thickness = 1.5,
			ThemeData = {
				Color = "Stroke",
			},
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 14),
			PaddingTop = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			PaddingLeft = UDim.new(0, 14),
		}),

		-- Shadows
		New("Frame", {
			Name = "DropShadowHolder",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = holder.ZIndex + 1,
		}, {
			New("AntumbraShadow", {
				Size = UDim2.new(1, 40, 1, 40),
				ZIndex = holder.ZIndex + 1,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("PenumbraShadow", {
				Size = UDim2.new(1, 20, 1, 20),
				ZIndex = holder.ZIndex + 1,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
			New("UmbraShadow", {
				Size = UDim2.new(1, 20, 1, 20),
				ZIndex = holder.ZIndex + 1,
				ThemeData = {
					ImageColor3 = "Shadow",
				},
			}),
		}),

		New("TextLabel", {
			Name = "Title",
			Size = UDim2.new(1, 0, 0, 20),
			ZIndex = holder.ZIndex + 3,
			FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
			Text = ModalConfig.Title,
			TextSize = 14,
			TextTransparency = 0.12,
			TextYAlignment = Enum.TextYAlignment.Top,
			ThemeData = {
				TextColor3 = "Header",
			},
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 3),
				PaddingRight = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
			}),
		}),

		New("TextLabel", {
			Name = "Content",
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, 0, 1, -68),
			ZIndex = holder.ZIndex + 3,
			Text = ModalConfig.Content,
			FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Medium),
			TextSize = 13,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			ThemeData = {
				TextColor3 = "PrimaryText",
			},
		}, {
			New("UIPadding", {
				PaddingRight = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
			}),
		}),

		New("Frame", {
			Name = "Actions",
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 36),
			ZIndex = holder.ZIndex + 2,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 6),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			New("UIPadding", {
				PaddingRight = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
			}),
		}),
	})

	Modal.Instance.Content.Size = UDim2.new(1, 0, 0, math.huge)
	local ContentBounds = Modal.Instance.Content.TextBounds.Y
	Modal.Instance.Size = UDim2.fromOffset(340, math.max(96, ContentBounds + 74))
	Modal.Instance.Content.Size = UDim2.new(1, 0, 1, -68)

	local function UpdateZIndex()
		local Z = holder.ZIndex
		Modal.Instance.ZIndex = Z + 2
		Modal.Instance.DropShadowHolder.antumbraShadow.ZIndex = Z + 1
		Modal.Instance.DropShadowHolder.penumbraShadow.ZIndex = Z + 1
		Modal.Instance.DropShadowHolder.umbraShadow.ZIndex = Z + 1
		Modal.Instance.Title.ZIndex = Z + 3
		Modal.Instance.Content.ZIndex = Z + 3
		Modal.Instance.Actions.ZIndex = Z + 2
		for _, button in pairs(Modal.Instance.Actions:GetChildren()) do
			if button:IsA("TextButton") then
				button.ZIndex = Z + 4
				button.Backdrop.ZIndex = Z + 3
				button.Header.ZIndex = Z + 4
			end
		end
	end
	local zindexupd = Creator:AddSignal(holder:GetPropertyChangedSignal("ZIndex"), UpdateZIndex)
	UpdateZIndex()

	function Modal.Destroy()
		if Modal.Instance then
			Modal.Instance:Destroy()
		end
		zindexupd:Disconnect()
		local hasRemaining = false
		for _, child in pairs(holder:GetChildren()) do
			if child:IsA("Frame") then
				hasRemaining = true
				break
			end
		end
		if not hasRemaining then
			holder.Visible = false
		end
		Modal.Instance = nil
	end

	if ModalConfig.AllowBackgroundExit then
		Creator:AddSignal(holder.MouseButton1Click, function()
			if Modal.Instance and Modal.Instance.Visible then
				Modal.Destroy()
			end
		end)
	end

	local function CreateActionButton(button, class: string)
		if not button.Name then
			return
		end
		local IsPrimary = class == "Primary"
		local IsDanger = class == "Danger"
		local BackdropColor = IsPrimary and "Accent" or (IsDanger and "Bad" or "ElementBackground")
		local LayoutOrder = IsPrimary and -1 or (IsDanger and 1 or 0)

		local btn = New("TextButton", {
			Name = class,
			Parent = Modal.Instance.Actions,
			LayoutOrder = LayoutOrder,
			Size = UDim2.fromOffset(0, 32),
			ZIndex = holder.ZIndex + 4,
		}, {
			New("Frame", {
				Name = "Backdrop",
				BackgroundTransparency = 0.2,
				Size = UDim2.fromScale(1, 1),
				ZIndex = holder.ZIndex + 3,
				ThemeData = {
					BackgroundColor3 = BackdropColor,
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 4),
				}),
				New("UIStroke", {
					Transparency = (IsPrimary or IsDanger) and 0 or 0.5,
					ThemeData = {
						Color = IsPrimary and "Accent" or (IsDanger and "Bad" or "Stroke"),
					},
				}),
			}),
			New("TextLabel", {
				Name = "Header",
				Size = UDim2.fromScale(1, 1),
				ZIndex = holder.ZIndex + 4,
				FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Center,
				Text = button.Name,
				ThemeData = {
					TextColor3 = (IsPrimary or IsDanger) and "Header" or "PrimaryText",
				},
			}),
		})

		Creator:AddSignal(btn.MouseEnter, function()
			btn.Backdrop.BackgroundTransparency = 0.05
		end)
		Creator:AddSignal(btn.MouseLeave, function()
			btn.Backdrop.BackgroundTransparency = 0.2
		end)
		Creator:AddSignal(btn.MouseButton1Click, function()
			utilities:SafeCallback(button.Callback)
			Modal.Destroy()
		end)
	end

	for class, button in pairs(ModalConfig.Actions) do
		CreateActionButton(button, class)
	end

	return Modal
end
