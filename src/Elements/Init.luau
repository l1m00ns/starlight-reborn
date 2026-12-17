-- so we only have to run require("..whateverpath../Elements") to access all of them rather then require("Elements/Button"), require("Elements/Toggle") for all etc

local Loaders = {
	Button = function()
		return require("@self/Button")
	end,
	ColorPicker = function()
		return require("@self/ColorPicker")
	end,
	Dropdown = function()
		return require("@self/Dropdown")
	end,
	Image = function()
		return require("@self/Image")
	end,
	Input = function()
		return require("@self/Input")
	end,
	Keybind = function()
		return require("@self/Keybind")
	end,
	Label = function()
		return require("@self/Label")
	end,
	Slider = function()
		return require("@self/Slider")
	end,
	Toggle = function()
		return require("@self/Toggle")
	end,
	Viewport = function()
		return require("@self/Viewport")
	end,
}

local Loaded = {}

return setmetatable({}, {
	__index = function(_, key)
		if Loaded[key] ~= nil then
			return Loaded[key]
		end
		local Loader = Loaders[key]
		if not Loader then
			return nil
		end
		local result = Loader()
		Loaded[key] = result
		return result
	end,
})
