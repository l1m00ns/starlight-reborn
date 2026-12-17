local ElementContainerModules = {
	Groupbox = true,
	DependencyBox = true,
	TabboxPage = true,
}

return setmetatable({}, {
	__index = function(_, key)
		if ElementContainerModules[key] then
			return require(`@self/ElementContainer/{key}`)
		end
		local success, result = pcall(require, `@self/{key}`)
		if not success then
			warn(`Starlight Interface Suite | Component "{key}" could not be loaded: {result}`)
			return nil
		end
		return result
	end,
})
