local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	local animationController = self.Model:WaitForChild("AnimationController")

	Animation.new({
		Track = animations.Walk,
		Speed = animations.Walk:GetAttribute("Speed"),
		Target = animationController,
		IsPersistent = true,
		Properties = { Priority = Enum.AnimationPriority.Core }
	}):Play()

	local fuse = self.Model.Bomb:FindFirstChild("Fuse")

	if fuse and fuse:IsA("Sound") then
		self._fuseLoop = EasySound.Create({
			id = fuse.SoundId,
			parent = self.Model.Bomb,
			volume = fuse.Volume,
			looped = true,
			audioGroup = "Towers",
			playbackSpeed = fuse.PlaybackSpeed or 1
		})

		self._fuseLoop:Play()
	end

	self.OnDestroy:Connect(function()
		EffectsController.Explosion({
			["Position"] = self.Model:GetPivot().Position,
			Radius = self.Stats.Attributes.ExplosionRadius,
			Color = BrickColor.new("Br. yellowish orange"),
			Sound = 4725504496,
			Material = Enum.Material.Neon,
			Particles = false,
			Visible = true
		})
	end)
end

return Animator