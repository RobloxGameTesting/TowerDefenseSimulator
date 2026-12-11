local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local blessed = ReplicatedStorage:WaitForChild("Assets").Effects.Mob.ChampionTemplar:FindFirstChild("Blessed")
local BlessedVisuals = {}

function BlessedVisuals.onAdded(p, _)
	if not blessed then
		return nil
	end

	local model = p.Model

	if not (model and model.PrimaryPart) or model:FindFirstChild("BlessedVFX") then
		return nil
	end

	local blessedVFX = blessed:Clone()
	local v = (p.Height or 2) * 2 / blessedVFX.Size.Y

	local model2 = Instance.new("Model")
	blessedVFX.Parent = model2
	model2:ScaleTo(v)
	blessedVFX.Parent = nil
	model2:Destroy()

	blessedVFX.Name = "BlessedVFX"
	blessedVFX.CFrame = model.PrimaryPart.CFrame
	blessedVFX.WeldConstraint.Part0 = blessedVFX
	blessedVFX.WeldConstraint.Part1 = model.PrimaryPart
	blessedVFX.Parent = model

	EmitterManager.toggle(blessedVFX, true)

	return { effect = blessedVFX }
end

function BlessedVisuals.onRemoved(_, _, p)
	if not (p and p.effect) then
		return
	end

	local removingBlessedVFX = p.effect
	removingBlessedVFX.Name = "RemovingBlessedVFX"
	EmitterManager.toggle(removingBlessedVFX, false)
	task.delay(2, function()
		removingBlessedVFX:Destroy()
	end)
end

return BlessedVisuals