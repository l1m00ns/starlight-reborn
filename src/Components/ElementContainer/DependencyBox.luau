local ElementContainer = require("@root/Components/ElementContainer/Base")
local binder = require("@packages/binder")
local Creator = require("@root/Utilities/Creator")

return function(state: { Value: boolean } | boolean | (() -> boolean), autoUpdate: boolean?, Library, Parent: Instance?)
	local New = function(Class, Properties, Children)
		Creator:New(Class, Properties, Children, Library)
	end

	local DependencyBox = setmetatable({
		Instance = nil,
		Config = {},
		ElementContainer = nil,
		Elements = {},
		Library = Library,
	}, ElementContainer)

	DependencyBox.Instance = New("Frame", {
		Name = "DependencyBox",
		Parent = Parent,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
		}),
	})
	DependencyBox.ElementContainer = DependencyBox.Instance

	local function Evaluate(): boolean
		if typeof(state) == "function" then
			return state() == true
		elseif typeof(state) == "boolean" then
			return state
		elseif typeof(state) == "table" then
			return state.Value == true
		end
		return false
	end

	function DependencyBox:UpdateVisibility()
		DependencyBox.Instance.Visible = Evaluate()
	end
	DependencyBox.UpdateVisbility = DependencyBox.UpdateVisibility
	DependencyBox:UpdateVisibility()

	if autoUpdate and typeof(state) == "table" then
		state = binder.Wrap(state, {
			Value = function()
				DependencyBox:UpdateVisibility()
			end,
		})
		DependencyBox.State = state
	end

	return DependencyBox
end
