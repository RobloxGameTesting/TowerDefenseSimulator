local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

local VoidCultist = ReplicatedStorage.Assets.Effects.Mob.VoidCultist

local function cloneAndWeldEffect(model, childName: string)
	local primaryPart = model.PrimaryPart

	if not primaryPart then
		return nil
	end

	local part = VoidCultist:FindFirstChild(childName)

	if not (part and part:IsA("BasePart")) then
		return nil
	end

	local clone = part:Clone()
	clone.Anchored = false
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false

	local v = model:GetExtentsSize().Y / 2
	local v2 = primaryPart.Position - Vector3.new(0, 1, 0) * v
	clone.CFrame = CFrame.new(v2)
	clone.Parent = model

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = primaryPart
	weldConstraint.Part1 = clone
	weldConstraint.Parent = clone

	return clone
end

function Animator:Initialize()
	local v = cloneAndWeldEffect(self.Model, "HealingAura")

	if v then
		EmitterManager.toggle(v, true)

		self.Maid:Mark(function()
			EmitterManager.toggle(v, false)
			v:Destroy()
		end)
	end

	self.Executables = {}
end

return Animator