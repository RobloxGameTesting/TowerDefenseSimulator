local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Utils.math)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local crates = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Crates")

local v = {}

return function(childName)
	local v2 = v[childName]

	if v2 then
		return v2
	end

	local child = crates:WaitForChild(childName)

	local model = child:WaitForChild("Model")

	local Data = require(child:WaitForChild("Data"))

	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. tostring(Data.Animation)

	return (tbl.merge({ Model = model, Animation = animation }, Data))
end