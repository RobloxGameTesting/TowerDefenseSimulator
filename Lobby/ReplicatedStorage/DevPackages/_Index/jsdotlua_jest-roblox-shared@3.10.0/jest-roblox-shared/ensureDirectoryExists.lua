local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error

local getParent = require(script.Parent:WaitForChild("getParent"))
local getDataModelService = require(script.Parent:WaitForChild("getDataModelService"))

local dataModelService = getDataModelService("FileSystemService")

local function ensureDirectoryExists(p: string)
	local parent = getParent(p, 1)
	local success, result = pcall(function()
		if dataModelService and not dataModelService:Exists(parent) then
			dataModelService:CreateDirectories(parent)
		end
	end)

	if not success and result:find("Error%(13%): Access Denied%. Path is outside of sandbox%.") then
		error(err.new("Provided path is invalid: you likely need to provide a different argument to --fs.readwrite.\nYou may need to pass in `--fs.readwrite=$PWD`"))
	end
end

return ensureDirectoryExists