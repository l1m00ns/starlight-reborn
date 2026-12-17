local functionLibrary = require("@root/Utilities/Init")

local CustomImageManager = {
	Library = nil,
}
local CustomImageManagerAssets = {

	SnowfallBackground = {
		RobloxId = 108329446100832,
		Path = nil,
		URL = nil,

		Id = nil,
	},

	TransparencyTexture = {
		RobloxId = 96978989117558,
		Path = nil,
		URL = nil,

		Id = nil,
	},

	SaturationMap = {
		RobloxId = 4155801252,
		Path = nil,
		URL = nil,

		Id = nil,
	},

	TooltipIcon = {
		RobloxId = 99343233698094,
		Path = nil,
		URL = nil,

		Id = nil,
	},

	DropdownArrow = {
		RobloxId = 6031091004,
		Path = nil,
		URL = nil,

		Id = nil,
	},

	KeybindIcon = {
		RobloxId = 72407002146102,
		Path = nil,
		URL = nil,

		Id = nil,
	},

	MainWindowIcon = {
		RobloxId = 112910337033330,
		Path = nil,
		URL = nil,

		Id = nil,
	},

	ESPPreviewIcon = {
		RobloxId = 136005970583820,
		Path = nil,
		URL = nil,

		Id = nil,
	},

	CreditsIcon = {
		RobloxId = 129677565037215,
		Path = nil,
		URL = nil,

		Id = nil,
	},

	DefaultWindowIcon = {
		RobloxId = 74674360702663,
		Path = nil,
		URL = nil,

		Id = nil,
	},
}

function CustomImageManager.AddAsset(
	AssetName: string,
	RobloxAssetId: number?,
	URL: string?,
	ForceRedownload: boolean?,
	IsUpdate: boolean?
)
	if typeof(AssetName) ~= "string" then
		return
	end
	if CustomImageManagerAssets[AssetName] ~= nil and not IsUpdate then
		error(string.format("Asset %q already exists", AssetName))
	end

	local Folder = CustomImageManager.Library and CustomImageManager.Library.FileSystem.Folder
		or "Starlight Interface Suite"
	local Extension = CustomImageManager.Library and CustomImageManager.Library.FileSystem.FileExtension or ".starlight"

	CustomImageManagerAssets[AssetName] = {
		RobloxId = RobloxAssetId,
		Path = string.format("%s/custom_assets/%s%s", Folder, AssetName, Extension),
		URL = URL,

		Id = nil,
	}

	if URL and not URL:match("^rbxasset") and URL:match("^https?://") then
		CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
	end
end

function CustomImageManager.GetAsset(AssetName: string)
	if typeof(AssetName) == "number" then
		return string.format("rbxassetid://%s", AssetName or "")
	end
	if typeof(AssetName) ~= "string" then
		return nil
	end

	if not CustomImageManagerAssets[AssetName] then
		if AssetName:match("^%d+$") then
			return "rbxassetid://" .. AssetName
		end
		if AssetName:match("^rbxasset") or AssetName:match("^https?://") then
			return AssetName
		end
		return nil
	end

	local AssetData = CustomImageManagerAssets[AssetName]
	if AssetData.Id then
		return AssetData.Id
	end

	if AssetData.RobloxId == nil then
		if typeof(AssetData.URL) == "string" and (AssetData.URL:match("^rbxasset") or AssetData.URL:match("^https?://")) then
			AssetData.Id = AssetData.URL
			return AssetData.Id
		end
		return nil
	end

	local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

	if getcustomasset and AssetData.Path ~= nil then
		local Success, NewID = pcall(getcustomasset, AssetData.Path)

		if Success and NewID then
			AssetID = NewID
		end
	end

	AssetData.Id = AssetID
	return AssetID
end

function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
	if not getcustomasset or not writefile or not isfile then
		return false, "missing functions"
	end

	local AssetData = CustomImageManagerAssets[AssetName]
	if not AssetData then
		return false, "unknown asset"
	end

	if not AssetData.URL or AssetData.Path == nil then
		return true, nil
	end

	functionLibrary:RecursiveCreatePath(AssetData.Path, true)

	if ForceRedownload ~= true and isfile(AssetData.Path) then
		return true, nil
	end

	local success, errorMessage = pcall(function()
		writefile(AssetData.Path, game:HttpGet(AssetData.URL))
	end)

	return success, errorMessage
end

for AssetName, _ in CustomImageManagerAssets do
	CustomImageManager.DownloadAsset(AssetName)
end

return CustomImageManager
