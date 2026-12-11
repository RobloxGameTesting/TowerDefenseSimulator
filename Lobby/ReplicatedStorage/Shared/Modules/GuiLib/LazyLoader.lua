local v = { Folder = true, ModuleScript = true }
local function getLoaderOf(parent)
	local modulesByChildName = {}
	return (setmetatable({}, {
		__index = function(_, childName)
			if modulesByChildName[childName] then
				return modulesByChildName[childName]
			end

			local moduleScript = parent:FindFirstChild(childName)

			if not moduleScript or moduleScript == script or not v[moduleScript.ClassName] then
				return
			end

			modulesByChildName[childName] = moduleScript:IsA("ModuleScript") and require(moduleScript)
				or getLoaderOf(moduleScript)
			return modulesByChildName[childName]
		end
	}))
end

return (getLoaderOf(script.Parent))