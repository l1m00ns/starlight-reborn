local Loaders = {
	Backgrounds = function()
		return require("@self/Backgrounds")
	end,
	ElementContainer = function()
		return require("@self/ElementContainer/Init")
	end,
	Groupbox = function()
		return require("@self/ElementContainer/Groupbox")
	end,
	DependencyBox = function()
		return require("@self/ElementContainer/DependencyBox")
	end,
	TabboxPage = function()
		return require("@self/ElementContainer/TabboxPage")
	end,
	KeySystem = function()
		return require("@self/KeySystem")
	end,
	KeybindList = function()
		return require("@self/KeybindList")
	end,
	MainWindow = function()
		return require("@self/MainWindow")
	end,
	Menu = function()
		return require("@self/Menu")
	end,
	Modal = function()
		return require("@self/Modal")
	end,
	Notification = function()
		return require("@self/Notification")
	end,
	Tab = function()
		return require("@self/Tab")
	end,
	Tabbox = function()
		return require("@self/Tabbox")
	end,
	Tooltips = function()
		return require("@self/Tooltips")
	end,
	Watermark = function()
		return require("@self/Watermark")
	end,
	Window = function()
		return require("@self/Window")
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
		local success, result = pcall(Loader)
		if not success then
			warn(`Starlight Interface Suite | Component "{key}" could not be loaded: {result}`)
			return nil
		end
		Loaded[key] = result
		return result
	end,
})
