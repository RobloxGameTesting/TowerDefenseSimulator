local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local SoulStealer = ReplicatedStorage.Assets.Effects.Mob.SoulStealer

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	function self._getScaledVFX(instance, flag: boolean?)
		local clone = instance:Clone()
		clone.Position = self.Model.PrimaryPart.Position

		if flag then
			local v = self.Height * 2 / clone.Size.Y
			local model = Instance.new("Model")
			clone.Parent = model
			model:ScaleTo(v)
			clone.Parent = self.Model
			model:Destroy()
		end

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = clone
		weldConstraint.Part1 = self.Model.PrimaryPart
		weldConstraint.Parent = clone
		EmitterManager.toggle(clone, true)
		return clone
	end

	self.Executables = {
		Summon = function()
			local scaledVFX = self._getScaledVFX(SoulStealer.Summon, true)
			Animation.new({
				Track = self.Model.Animations.Summon,
				Target = self.Model.AnimationController,
				Properties = { Looped = false }
			}):Play()
			local summon = self.Model.PrimaryPart:FindFirstChild("Summon")

			if summon and summon:IsA("Sound") then
				EasySound.Play({
					id = summon.SoundId,
					parent = self.Model.PrimaryPart,
					volume = summon.Volume,
					audioGroup = "Enemies"
				})
			end

			self:Delay(2)
			scaledVFX:Destroy()
		end,
		CurseTower = function(instance)
			local primaryPart = instance.PrimaryPart

			if primaryPart then
				self:Face(primaryPart.Position, TweenInfo.new(0.5))
			end

			Animation.new({
				Track = self.Model.Animations.Attack,
				Target = self.Model.AnimationController,
				Properties = { Looped = false }
			}):Play()
			local curse = self.Model.PrimaryPart:FindFirstChild("Curse")

			if curse and curse:IsA("Sound") then
				EasySound.Play({
					id = curse.SoundId,
					parent = self.Model.PrimaryPart,
					volume = curse.Volume,
					audioGroup = "Enemies"
				})
			end
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(2)
		end
	}
end

return Animator