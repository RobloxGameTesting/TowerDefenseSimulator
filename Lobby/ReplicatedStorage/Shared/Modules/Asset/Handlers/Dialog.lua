local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local content = Content("Dialog")

local modulesByChildName = {}

return function(childName: string, flag: boolean?)
	local v = modulesByChildName[childName]

	if v then
		return v
	end

	local v2

	if flag then
		v2 = content:FindFirstChild(childName)
	else
		v2 = content:WaitForChild(childName)
	end

	if not v2 then
		return
	end

	local module = require(v2)
	modulesByChildName[childName] = module

	return module
end