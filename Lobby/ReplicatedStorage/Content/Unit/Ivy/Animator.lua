local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

local function stepProjectile(data)
	local alpha = data.alpha
	local start = data.start
	local goal = data.goal
	local magnitude = (start - goal).Magnitude
	local lerped = start:Lerp(goal, alpha)
	local v = math.sin(alpha * 3.141592653589793) * magnitude / 2

	local v2 = lerped + Vector3.new(0, 1, 0) * v
	local v3 = v2 - data.lastCFrame.Position

	return CFrame.lookAlong(v2, v3)
end

local function projOnFinish(data)
	local goal = data.goal
	local formatted = `Ivy{data.isMax and "Max" or "Base"}Explosion`
	EmitterManager.Emit(formatted, CFrame.new(goal), data.radius)
	EasySound.Play({
		id = data.soundId,
		destroyOnEnd = true,
		position = goal,
		soundGroupName = "Towers"
	})

	Debris:AddItem(data.part, 1.5)
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	self._animations = {}

	for _, child in animations:GetChildren() do
		local v = Animation.new({
			Target = animationController,
			Track = child,
			IgnorePriority = true,
			Preload = true
		})

		self._animations[child.Name] = v
	end

	self._animations.Idle:Play()

	self.Executables = {
		Fire = function(p, p2, radius)
			local primaryPart = self.Model.PrimaryPart
			local start = primaryPart.Start
			local worldPosition = start.WorldPosition
			local isMax = self.Replicator:Get("Upgrade") >= 3
			local formatted = `Ivy{isMax and "Max" or "Base"}Projectile`

			self._animations.Fire:Play()

			self:Wait(0.5)

			if not self:IsAlive() then
				return
			end

			primaryPart.Fire:Play()
			EmitterManager.manualEmit(start.Fire)

			local clone = ReplicatedStorage.Assets.Effects.Projectile.Biologist[formatted]:Clone()
			clone.Position = worldPosition
			clone.Parent = workspace.CurrentCamera
			CustomProjectile:ThrowProjectile(worldPosition, p, p2, clone, stepProjectile, projOnFinish, {
				isMax = isMax,
				radius = radius,
				skin = self.Model.Name,
				soundId = primaryPart.Explode.SoundId
			})
		end
	}
end

return Animator