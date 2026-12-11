local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error

local promise = require(script.Parent.Parent:WaitForChild("promise"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local function readConfigFileAndSetRootDir(p)
	return promise.resolve():andThen(function()
		local success, result = pcall(require, p)

		if not success then
			error(err.new(("Failed to load the Luau config file %s\n  %s"):format(tostring(p), (tostring(result)))))
		end

		if typeof(result) == "function" then
			result = promise.resolve(result()):expect()
		end

		if not result.rootDir or typeof(result.rootDir) ~= "Instance" then
			result.rootDir = p.Parent
		end

		return result
	end)
end

return { default = readConfigFileAndSetRootDir }