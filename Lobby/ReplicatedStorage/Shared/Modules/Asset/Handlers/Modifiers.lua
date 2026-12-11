local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local content = Content("GlobalModifiers")

local modulesByChildName = {}

return function(childName: string)
	if modulesByChildName[childName] then
		return modulesByChildName[childName]
	end

	local moduleScript = content:FindFirstChild(childName, true)
	assert(moduleScript and moduleScript:IsA("ModuleScript"), `Modifier {childName} not found!`)

	local module = require(moduleScript)

	modulesByChildName[childName] = module

	return module
end