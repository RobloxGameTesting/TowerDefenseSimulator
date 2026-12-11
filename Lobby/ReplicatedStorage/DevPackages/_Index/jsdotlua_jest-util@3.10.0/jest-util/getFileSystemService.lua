local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local getDataModelService = jestrobloxshared.getDataModelService

local function getFileSystemService()
	local success, result = pcall(function()
		return _G.__MOCK_FILE_SYSTEM__ or getDataModelService("FileSystemService")
	end)

	if not success then
		error(err.new("Attempting to save snapshots in an environment where FileSystemService is inaccessible."))
	end

	return result
end

return getFileSystemService