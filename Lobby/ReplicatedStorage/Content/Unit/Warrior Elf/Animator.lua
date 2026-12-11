local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

function Animator:Fire(p)
	local v

	if self.Model.Animations:FindFirstChild("Attack") then
		v = Animation.new({
			Track = self.Model.Animations.Attack,
			Target = self.Model.AnimationController,
			Properties = { Priority = Enum.AnimationPriority.Action }
		})
	end

	if not v then
		if self.left == true then
			v = Animation.new({
				Track = self.Model.Animations.Attack1,
				Target = self.Model.AnimationController,
				Properties = { Priority = Enum.AnimationPriority.Action }
			})
		else
			v = Animation.new({
				Track = self.Model.Animations.Attack2,
				Target = self.Model.AnimationController,
				Properties = { Priority = Enum.AnimationPriority.Action }
			})
		end
	end

	EmitterManager.toggle(self.Model.PrimaryPart, true)
	v:Play()

	self:Face(p, TweenInfo.new(0.3))

	local swing2 = self._sounds.Swing

	if not swing2 then
		local head = self.Model:FindFirstChild("Head") or self.Model.PrimaryPart
		local swing = head and head:FindFirstChild("Swing")

		if swing then
			swing2 = EasySound.Create({
				id = swing.SoundId,
				parent = head,
				volume = swing.Volume,
				timeScaled = true,
				audioGroup = "Towers"
			})

			self._sounds.Swing = swing2
		end
	end

	if swing2 then
		swing2.PlaybackSpeed = Random.new():NextNumber(0.8, 1.1)
		swing2:Play()
	end

	self.left = not self.left

	self:Delay(self.Cooldown)
	EmitterManager.toggle(self.Model.PrimaryPart, false)
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	local animationController = self.Model:WaitForChild("AnimationController")

	self.left = false
	self._sounds = {}

	local v = Animation.new({
		Track = animations.Walk,
		Target = animationController,
		IgnorePriority = true,
		Entity = self,
		Properties = { Priority = Enum.AnimationPriority.Core }
	})

	local v2 = Animation.new({
		Track = animations.AimIdle,
		Target = animationController,
		IsPersistent = true,
		Properties = { Priority = Enum.AnimationPriority.Idle }
	})

	function self.DoWalk()
		v:Play()
		v:AdjustSpeed(self.Speed / 3.5 * (animations.Walk:GetAttribute("Speed") or 1))
	end

	self.DoWalk()

	self.Executables = {
		Death = function(_)
			Animation.new({
				Track = animations.Death,
				Target = animationController,
				Properties = { Priority = Enum.AnimationPriority.Action4, Looped = false }
			}):Play()

			local handle = self.Model:FindFirstChild("Handle")

			if handle then
				handle.Transparency = 1
			end
		end,
		ShootState = function(p)
			if p then
				v:Stop()
				v2:Play()
			else
				self.DoWalk()
				v2:Stop()
			end
		end,
		Attack = function(instance)
			local primaryPart = nil

			if pcall(function()
				primaryPart = instance.PrimaryPart
			end) and primaryPart then
				self:Fire(primaryPart.Position)
			end
		end
	}
end

return Animator