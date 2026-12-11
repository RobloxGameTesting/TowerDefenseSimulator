local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Shooting = false
	self.BeamPos = Vector3.new(0, 0, 0)

	local v = Animation.new({
		Track = self.Model.Animations.Fire,
		Target = self.Model.AnimationController
	})

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	self.Executables = {
		Barrage = function(shooting, beamPos)
			self.BeamPos = beamPos
			self.Shooting = shooting

			local handle = self.Model.Gun:WaitForChild("Handle")

			if shooting then
				v:Play()
				self.Model.Head.Fire:Play()
				handle.Barrel.MaxVelocity = 0.2
			else
				v:Stop(0.5)
				handle.Barrel.MaxVelocity = 0
				self.Model.Head.Fire:Stop()
				self.Model.Head.Ended:Play()
			end
		end,
		BeamPosition = function(items, beamPos)
			local handle = self.Model.Gun:WaitForChild("Handle")
			self.BeamPos = beamPos

			for _, emitter in pairs(handle.Start:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end

			for _, item in pairs(items) do
				Laser:Cast({
					["Start"] = handle.Start.WorldPosition,
					Pos = item,
					Color = BrickColor.new("Cork"),
					Transparency = 0.1,
					Size = 0.04,
					Fade = 90,
					Type = "Bullet",
					Bullet = "Normal"
				})
			end
		end,
		Death = function()
			local v2 = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v2:Play()

			self.Model.Head.Shutdown:Play()

			task.defer(function()
				while v2.Controller.Length == 0 do
					self:Delay(0.01)
				end

				self:Delay(v2.Controller.Length * 0.98)
				v2.Controller:AdjustSpeed(0)
			end)

			for _, part in pairs(self.Model:GetDescendants()) do
				if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
					TweenService:Create(
						part,
						TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
						{
							Color = Color3.new(0.0823529, 0.0823529, 0.0823529)
						}
					):Play()
				end
			end

			for _, emitter in pairs(self.Model.Torso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			self:Delay(2)

			for _, emitter in pairs(self.Model.Torso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") and emitter.Name ~= "Smoke" then
					emitter.Enabled = false
				end
			end
		end
	}

	function self.OnStepFunction(p)
		if self.Shooting then
			local humanoidRootPart = self.Model.HumanoidRootPart
			humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(self.Face(self.BeamPos), p * 8)
		end
	end
end

return Animator