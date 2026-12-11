local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

local rewards = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Rewards")
local modulesByName = {}

for _, moduleScript in pairs(rewards:GetChildren()) do
	local name = moduleScript.Name

	if not name then
		continue
	end

	local module = require(moduleScript)

	if module then
		modulesByName[name] = module
	end
end

return function(p)
	return not p and modulesByName or modulesByName[p]
end