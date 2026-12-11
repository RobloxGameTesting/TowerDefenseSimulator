local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	self._animations = {}

	for _, child in self.Model.Animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	self.Executables = {
		Walk = function()
			self._animations.Summon:Stop()
			self._animations.Projectile:Stop()
			self._animations.Walk:Play()
		end,
		Projectile = function(vector3: Vector3)
			if not vector3 then
				return
			end

			self._animations.Summon:Stop()
			self._animations.Walk:Stop()

			self._animations.Projectile:Play()
			self:Delay(0.2)
			self:Face(vector3, TweenInfo.new(0.25), true)
			self:Delay(1)
		end,
		SummonGravestones = function()
			self._animations.Walk:Stop()
			self._animations.Projectile:Stop()
			local total = 0

			for _, spawn in self.Stats.Moveset.SummonGravestones.Spawns do
				total += spawn.count
			end

			for _ = 1, total do
				self._animations.Walk:Stop()
				self._animations.Summon:Play()
				self:Delay(self.Stats.Moveset.SummonGravestones.SpawnInterval)
				self._animations.Summon:Stop()
				self._animations.Walk:Play()
				self:Delay(self.Stats.Moveset.SummonGravestones.SpawnInterval)
			end

			self:Delay(self.Stats.Moveset.SummonGravestones.MoveDuration)
		end
	}
end

return Animator