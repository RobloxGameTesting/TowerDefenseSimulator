local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local content = Content("Challenges")
local values = {}

return function(childName: string)
	local v = values[childName]

	if v then
		return v
	end

	local child = content:WaitForChild(childName)
	local merged = tbl.merge({ name = childName }, require(child))

	if not RunService:IsServer() then
		merged.onServerLoad = nil
	end

	values[childName] = merged
	return merged
end