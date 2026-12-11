local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

local function playUnitSound(model, id: number) -- 1 equivalent call inferred from this helper
	EasySound.Play({
		id = id,
		parent = model.PrimaryPart,
		position = model:GetPivot().Position,
		destroyOnEnd = true,
		audioGroup = "Towers",
		timeScaled = true
	})
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	local animationController = self.Model:WaitForChild("AnimationController")

	local v = nil
	local v2

	if animations:FindFirstChild("Walk") then
		v2 = Animation.new({
			Track = animations.Walk,
			Target = animationController,
			IsPersistent = true,
			Entity = { TimeScaled = true }
		})

		local play = v2:Play()
		play.Priority = Enum.AnimationPriority.Core
	else
		v2 = nil
	end

	if animations:FindFirstChild("Death") then
		v = Animation.new({
			Track = animations.Death,
			Target = animationController,
			IsPersistent = true,
			Entity = { TimeScaled = true }
		})
	end

	self.Executables = {
		Death = function()
			playUnitSound(self.Model, 94911982679271) -- inferred equivalent call

			if v2 then
				v2:Stop()
			end

			if v then
				local play = v:Play()
				play.Priority = Enum.AnimationPriority.Action
			end

			local moneyTrail = self.Model:FindFirstChild("MoneyTrail")

			if moneyTrail then
				EmitterManager.toggle(moneyTrail, false)
			end

			local moneyExplosion = self.Model:FindFirstChild("MoneyExplosion")

			if moneyExplosion then
				EmitterManager.manualEmit(moneyExplosion)
			end
		end
	}
end

return Animator