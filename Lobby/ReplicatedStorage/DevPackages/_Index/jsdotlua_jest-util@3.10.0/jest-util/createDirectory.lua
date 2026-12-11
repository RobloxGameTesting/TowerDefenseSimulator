local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error

local getFileSystemService = require(script.Parent:WaitForChild("getFileSystemService"))
require(script.Parent.Parent:WaitForChild("jest-types"))

local function createDirectory(p)
	local fileSystemService = getFileSystemService()

	local success, result, v = pcall(function()
		fileSystemService:CreateDirectories(p)
	end)

	if not success then
		if result:find("Error%(13%): Access Denied%. Path is outside of sandbox%.") then
			error(err.new("Provided path is invalid: you likely need to provide a different argument to --fs.readwrite.\nYou may need to pass in `--fs.readwrite=$PWD`"))
		end

		if result.code ~= "EEXIST" then
			error(result)
		end
	end

	if v then
		return result
	end
end

return { default = createDirectory }