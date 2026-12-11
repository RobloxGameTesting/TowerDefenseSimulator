local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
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

	local v = model:GetExtentsSize().Y / 2 - 0.1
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
	local v = Animation.new({
		Track = self.Model.Animations.Summon,
		Target = self.Model.AnimationController.Animator,
		Preload = true
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController.Animator,
		Preload = true
	})

	self.Executables = {
		Summon = function()
			local summon = self.Model.PrimaryPart:FindFirstChild("Summon")

			if summon and summon:IsA("Sound") then
				EasySound.Play({
					id = summon.SoundId,
					parent = self.Model.PrimaryPart,
					volume = summon.Volume,
					audioGroup = "Enemies"
				})
			end

			v:Play()
			local v3 = cloneAndWeldEffect(self.Model, "SpawnAura")

			if v3 then
				EmitterManager.manualEmit(v3)
				Debris:AddItem(v3, 3)
			end

			self:AdjustWalkSpeed()
		end,
		Death = function()
			v2:Play()
		end
	}
end

return Animator