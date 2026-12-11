local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._animations = {}

	for _, child in ipairs(animations:GetChildren()) do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			Preload = true
		})
	end

	self.Executables = {
		Fly = function(endPosition)
			local vector3 = Vector3.new(endPosition.X, self.Model.HumanoidRootPart.Position.Y, endPosition.Z)

			self.Model.HumanoidRootPart.CFrame = CFrame.new(self.Model.HumanoidRootPart.Position, vector3)

			self._animations.Jump:Play()
			self:Delay(0.5)
			self._animations.Fall:Play()

			local v = {
				startPosition = self.Model.HumanoidRootPart.Position,
				endPosition = endPosition
			}

			for k, v2 in self.Stats.ProjectileData do
				v[k] = v2
			end

			ItemDrop.Drop(
				v.startPosition,
				v.endPosition,
				self.Model,
				v.dtMultiplier,
				v.gravity,
				v.velocity,
				function(_, position, _)
					return CFrame.new(position).Rotation
				end
			):andThen(function()
				EmitterManager.Emit("UnstableIceExplosion", CFrame.new(v.endPosition), self.Stats.ExplosionRange)

				self.Model.Parent = nil
			end)
		end
	}
end

return Animator