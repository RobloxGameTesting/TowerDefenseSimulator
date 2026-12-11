local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local ContentAssets = require(ReplicatedStorage.Shared.Modules.ContentAssets)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local contentAssets = ContentAssets("Crates")
local content = Content("Crate")

local values = {}

return function(childName)
	local v = values[childName]

	if v then
		return v
	end

	local child = contentAssets:WaitForChild(childName)
	local module = require(content:WaitForChild(childName))

	local model = child:WaitForChild("Model")
	local vfx = child:FindFirstChild("VFX")

	local merged = tbl.merge({
		Model = model,
		Animated = model:FindFirstChild("AnimationController") ~= nil,
		VFX = vfx,
		Icon = Icons.Crates[childName]
	}, module)

	merged.Preview.Icon = merged.Icon

	values[childName] = merged
	return merged
end