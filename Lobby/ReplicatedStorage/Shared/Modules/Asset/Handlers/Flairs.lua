local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local content = Content("Flair")

local modulesByChildName = {}

return function(childName: string)
	if modulesByChildName[childName] then
		return modulesByChildName[childName]
	end

	local moduleScript = content:FindFirstChild(childName, true)

	if moduleScript and moduleScript:IsA("ModuleScript") then
		local module = require(moduleScript)
		modulesByChildName[childName] = module

		return module
	end

	return nil
end