local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local particles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Particles")
local BeesVisuals = {}

function BeesVisuals.onAdded(instance, _)
	local part = instance.Part or instance.PrimaryPart

	if not part then
		return nil
	end

	local beeDebuff = particles:FindFirstChild("BeeDebuff")

	if not beeDebuff then
		return nil
	end

	local clone = beeDebuff:Clone()
	clone.Parent = workspace.CurrentCamera

	if clone:IsA("Model") and clone.PrimaryPart then
		clone:PivotTo(part.CFrame)
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = part
		weldConstraint.Part1 = clone.PrimaryPart
		weldConstraint.Parent = clone
	elseif clone:IsA("BasePart") then
		clone.CFrame = part.CFrame
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = part
		weldConstraint.Part1 = clone
		weldConstraint.Parent = clone
	end

	return {
		effect = clone,
		sound = EasySound.Play({
			id = 108769852637611,
			parent = part,
			volume = 0.16,
			looped = true,
			audioGroup = "Enemies"
		})
	}
end

function BeesVisuals.onRemoved(_, _, p)
	if not p then
		return
	end

	if p.sound then
		p.sound:Stop()
		p.sound:Destroy()
	end

	if p.effect then
		p.effect:Destroy()
	end
end

return BeesVisuals