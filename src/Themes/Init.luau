local customthemelist = {}

local BuiltinThemes = {
	BBot = function()
		return require("@self/BBot")
	end,
	["Catppuccin Mocha"] = function()
		return require("@self/Catppuccin Mocha")
	end,
	["Catpuccin Frappe"] = function()
		return require("@self/Catpuccin Frappe")
	end,
	["Catpuccin Latte"] = function()
		return require("@self/Catpuccin Latte")
	end,
	["Catpuccin Macchiato"] = function()
		return require("@self/Catpuccin Macchiato")
	end,
	Crimson = function()
		return require("@self/Crimson")
	end,
	Cyberpunk = function()
		return require("@self/Cyberpunk")
	end,
	["Dark (Default)"] = function()
		return require("@self/Dark (Default)")
	end,
	Evergreen = function()
		return require("@self/Evergreen")
	end,
	Fatality = function()
		return require("@self/Fatality")
	end,
	Glacier = function()
		return require("@self/Glacier")
	end,
	["Hollywood Fluent"] = function()
		return require("@self/Hollywood Fluent")
	end,
	Light = function()
		return require("@self/Light")
	end,
	Luna = function()
		return require("@self/Luna")
	end,
	Matcha = function()
		return require("@self/Matcha")
	end,
	Nebula = function()
		return require("@self/Nebula")
	end,
	Neo = function()
		return require("@self/Neo")
	end,
	Pacific = function()
		return require("@self/Pacific")
	end,
	Quartz = function()
		return require("@self/Quartz")
	end,
	Sorbet = function()
		return require("@self/Sorbet")
	end,
	["Starlight Gen1"] = function()
		return require("@self/Starlight Gen1")
	end,
	["Tokyo Night"] = function()
		return require("@self/Tokyo Night")
	end,
	Ubuntu = function()
		return require("@self/Ubuntu")
	end,
	Vaporwave = function()
		return require("@self/Vaporwave")
	end,
	Warmstone = function()
		return require("@self/Warmstone")
	end,
}

local Loaded = {}

return setmetatable({
	ADD_NEW_THEME = function(name, themetable)
		customthemelist[name] = themetable
	end,
}, {
	__index = function(_, key)
		if Loaded[key] ~= nil then
			return Loaded[key]
		end
		local Loader = BuiltinThemes[key]
		if Loader then
			local success, result = pcall(Loader)
			if success then
				Loaded[key] = result
				return result
			end
		end
		return customthemelist[key]
	end,
})

--// TEMPLATE
--[=[

return {

	--Backgrounds
	WindowBackground = Color3.fromRGB(14, 13, 17),
	GroupboxBackground = Color3.fromRGB(17, 16, 21),
	ElementBackground = Color3.fromRGB(24, 23, 28),

	-- Outlines
	Stroke = Color3.fromRGB(58, 56, 68),
	FooterStroke = Color3.fromRGB(25, 24, 29),

	-- Texts
	TooltipIcon = Color3.fromRGB(113, 107, 134),
	PrimaryText = Color3.fromRGB(185, 184, 193),
	SecondaryText = Color3.fromRGB(102, 101, 108), -- placeholder text and subtitle
	Header = Color3.fromRGB(234, 233, 245),

	-- Misc
	Accent = Color3.fromRGB(159, 150, 193),
	Black = Color3.new(0, 0, 0),
	White = Color3.new(1, 1, 1),
	Shadow = Color3.fromRGB(19, 21, 24),

	-- States (misc colors meant for ping and fps in the watermark, but can be used in other purposes too)
	Bad = Color3.fromRGB(171, 94, 94),
	Mid = Color3.fromRGB(181, 138, 87),
	Good = Color3.fromRGB(86, 171, 128),
}


]=]
--
