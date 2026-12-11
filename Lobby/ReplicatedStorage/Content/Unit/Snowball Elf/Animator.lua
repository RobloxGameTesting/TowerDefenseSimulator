local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local snowballElf = ReplicatedStorage.Assets.Effects.Mob["Snowball Elf"]

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	local animationController = self.Model:WaitForChild("AnimationController")

	local track = animationController.Animator:LoadAnimation(animations.Walk)
	track.Priority = Enum.AnimationPriority.Core

	local v = Animation.new({
		Track = animations.AimIdle,
		Target = animationController,
		IsPersistent = true,
		Properties = { Priority = Enum.AnimationPriority.Idle }
	})

	local v2 = Animation.new({
		Track = animations.Fire,
		Target = animationController,
		Properties = { Priority = Enum.AnimationPriority.Action }
	})

	self.snowballModel = snowballElf.Snowball
	local child = self.FBXModel and snowballElf:FindFirstChild(self.Model.Name)

	if child then
		self.snowballModel = child
	end

	function self.DoWalk()
		track:Play()
		track:AdjustSpeed(self.Speed / 3.5 * (animations.Walk:GetAttribute("Speed") or 1))
	end
	self.DoWalk()

	local size = self.Model.Handle.Size

	self.Executables = {
		Death = function(_)
			track:Stop()
			v:Stop()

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
				track:Stop()
				v:Play()
			else
				self.DoWalk()
				v:Stop()
			end
		end,
		Throw = function(_)
			v2:Play()

			v2.Controller:GetMarkerReachedSignal("Action"):Connect(function(p)
				local handle = self.Model:FindFirstChild("Handle")

				if p == "Throw" and handle then
					handle.Transparency = 1
				elseif p == "Roll" and handle then
					handle.Size = Vector3.new(0, 0, 0)

					TweenService:Create(
						handle,
						TweenInfo.new(0.75, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
						{ Size = size }
					):Play()

					handle.Transparency = 0
				end
			end)
		end,
		Projectile = function(p)
			local handle = self.Model:WaitForChild("Handle")

			p.Part = self.snowballModel
			p.Turn = 180
			p.Start = self.Model.Handle.CFrame

			EasySound.Play({
				id = handle.Fire.SoundId,
				parent = handle,
				volume = handle.Fire.Volume,
				playbackSpeed = Random.new():NextNumber(0.8, 1.2),
				audioGroup = "Towers",
				timeScaled = true
			})

			local v3 = Projectile:Throw(p, function(model)
				local v3

				if model:IsA("Model") then
					v3 = model.PrimaryPart
				end

				local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")
					or v3
					or model:FindFirstChildWhichIsA("BasePart", true)

				if humanoidRootPart then
					EmitterManager.Emit("SnowExplosionSmall", CFrame.new(humanoidRootPart.Position))
				end
			end)

			if v3:FindFirstChild("GlowTrail") then
				v3.GlowTrail.Enabled = true
			end

			if v3:FindFirstChild("SharpTrail") then
				v3.SharpTrail.Enabled = true
			end
		end,
		Face = function(p)
			self:Face(p, TweenInfo.new(0.3))
		end
	}
end

return Animator