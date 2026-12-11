local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local content = Content("Nametag")

local modulesByChildName = {}

local function WaitForDescendant(instance, childName: string)
	local child

	repeat
		child = instance:FindFirstChild(childName, true)

		if not child then
			instance.DescendantAdded:Wait()
		end
	until child

	return child
end

return function(childName: string, flag: boolean?)
	local v = modulesByChildName[childName]

	if v then
		return v
	end

	local v2

	if flag == false then
		v2 = content:FindFirstChild(childName, true)
	else
		v2 = WaitForDescendant(content, childName)
	end

	if not v2 then
		return nil
	end

	local module = require(v2)
	modulesByChildName[childName] = module

	return module
end