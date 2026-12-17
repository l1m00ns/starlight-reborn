local Elements = require("@root/Elements/Init")

local ElementModule = {}
ElementModule.__index = ElementModule

local function LibraryOf(self)
	return self.Library
end

function ElementModule:CreateButton(...)
	local Button = Elements.Button(..., self, LibraryOf(self))
	table.insert(self.Elements, Button)
	return Button
end

function ElementModule:CreateToggle(...)
	local Toggle = Elements.Toggle(..., self, LibraryOf(self))
	table.insert(self.Elements, Toggle)
	return Toggle
end

function ElementModule:CreateSlider(...)
	local Slider = Elements.Slider(..., self, LibraryOf(self))
	table.insert(self.Elements, Slider)
	return Slider
end

function ElementModule:CreateInput(...)
	local Input = Elements.Input(..., self, LibraryOf(self))
	table.insert(self.Elements, Input)
	return Input
end

function ElementModule:CreateDropdown(...)
	local Dropdown = Elements.Dropdown(..., self, LibraryOf(self))
	table.insert(self.Elements, Dropdown)
	return Dropdown
end

function ElementModule:CreateKeybind(...)
	local Keybind = Elements.Keybind(..., self, LibraryOf(self))
	table.insert(self.Elements, Keybind)
	return Keybind
end

function ElementModule:CreateColorPicker(...)
	local ColorPicker = Elements.ColorPicker(..., self, LibraryOf(self))
	table.insert(self.Elements, ColorPicker)
	return ColorPicker
end

function ElementModule:CreateLabel(...)
	local Label = Elements.Label(..., self, LibraryOf(self))
	table.insert(self.Elements, Label)
	return Label
end

function ElementModule:CreateImage(...)
	local Image = Elements.Image(..., self, LibraryOf(self))
	table.insert(self.Elements, Image)
	return Image
end

function ElementModule:CreateViewport(...)
	local Viewport = Elements.Viewport(..., self, LibraryOf(self))
	table.insert(self.Elements, Viewport)
	return Viewport
end

return ElementModule
