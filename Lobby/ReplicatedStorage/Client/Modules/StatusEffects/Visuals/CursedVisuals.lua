local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CursedVisuals = {}

function CursedVisuals.onAdded(p, _)
	local clone = ReplicatedStorage.Assets.Effects.Mob.SoulStealer.CurseTower:Clone()

	local primaryPart = p.Model.PrimaryPart

	clone.Parent = workspace.CurrentCamera
	clone.CFrame = primaryPart.CFrame
	clone.Anchored = false

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = clone
	weldConstraint.Part1 = primaryPart
	weldConstraint.Parent = clone

	local function cleanup()
		p.Maid:Unmark(clone)
		clone:Destroy()
	end

	p.Maid:Mark(clone)

	return cleanup
end

function CursedVisuals.onRemoved(_, _, callback)
	if callback then
		callback()
	end
end

return CursedVisuals