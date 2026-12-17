--[[
	Starlight Reborn Loader

	Usage:
		local Starlight = loadstring(game:HttpGet("https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/loader.luau"))()
]]

local RAW_BUNDLE_URL = "https://raw.githubusercontent.com/l1m00ns/starlight-reborn/main/dist/Starlight.Interface.Suite.luau"

local ok, response = pcall(function()
	return game:HttpGet(RAW_BUNDLE_URL)
end)

if not ok or type(response) ~= "string" or #response == 0 then
	error("Starlight Reborn | Could not download the library bundle: " .. tostring(response))
end

local chunk, compileError = loadstring(response, "StarlightReborn")
if not chunk then
	error("Starlight Reborn | Could not compile the library bundle: " .. tostring(compileError))
end

return chunk()
