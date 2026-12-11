local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Shooting = false
	self.BeamPos = Vector3.new(0, 0, 0)

	Animation.new({ Track = self.Model.Animations.Shoot, Target = self.Model.AnimationController })

	Animation.new({ Track = self.Model.Animations.Flight, Target = self.Model.AnimationController })

	local v = Animation.new({
		Track = self.Model.Animations.Shoot,
		Target = self.Model.AnimationController
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.Flight,
		Target = self.Model.AnimationController
	})

	local beamEnd = self.Model.HumanoidRootPart:WaitForChild("BeamEnd")

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	function self.RocketFeet(enabled)
		local humanoidRootPart = self.Model.HumanoidRootPart
		local leftLeg = self.Model["Left Leg"]
		local rightLeg = self.Model["Right Leg"]

		if enabled then
			v2:Play()
			humanoidRootPart.Fire.PlaybackSpeed = 1 * GameState.TimeScale
			humanoidRootPart.Fire:Play()
		else
			v2:Stop()
			humanoidRootPart.Fire:Stop()
			humanoidRootPart.Land.PlaybackSpeed = 1 * GameState.TimeScale
			humanoidRootPart.Land:Play()
		end

		for _, emitter in pairs(leftLeg.Effect:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = enabled
			end
		end

		for _, emitter in pairs(rightLeg.Effect:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = enabled
			end
		end
	end

	function self.EnableBeam(enabled)
		local humanoidRootPart = self.Model.HumanoidRootPart
		local head = self.Model.Head
		local beamEnd2 = humanoidRootPart.BeamEnd

		for _, effect in pairs(beamEnd2:GetChildren()) do
			if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
				effect.Enabled = enabled
			end
		end

		if not enabled then
			head.Laser:Stop()

			return
		end

		head.Laser.PlaybackSpeed = 1 * GameState.TimeScale
		head.Laser:Play()
	end

	function self.Intro()
		local humanoidRootPart = self.Model.HumanoidRootPart
		local dust = self.Model.Dust

		task.spawn(function()
			dust.Weld:Destroy()
			dust.Anchored = true

			TimescaleUtilities.Delay(10, function()
				dust:Destroy()
			end)

			self:Delay(3.5999999999999996)
			dust.Smoke.Enabled = true
			self:Delay(2.4000000000000004)
			dust.Smoke.Enabled = false
		end)

		local cframe = humanoidRootPart.CFrame
		humanoidRootPart.CFrame = cframe * CFrame.new(0, 50, 0)

		TweenService:Create(
			humanoidRootPart,
			TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
			{ TweenService:Create(
					humanoidRootPart,
					TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
					{ CFrame = cframe }
				):Play() }
		):Play()

		self.RocketFeet(true)
		self:Delay(6)
		self.RocketFeet(false)
	end

	self.Executables = {
		Barrage = function(shooting, p)
			self.Shooting = shooting

			if shooting then
				v:Play(0.5)
				self.Face(p)
				self.EnableBeam(true)
				self.Model.Head.Scream.PlaybackSpeed = 1 * GameState.TimeScale
				self.Model.Head.Scream:Play()
			else
				v:Stop()
				self.EnableBeam(false)
			end
		end,
		BeamPosition = function(beamPos)
			self.BeamPos = beamPos
		end
	}

	function self.OnStepFunction(p)
		if self.Shooting then
			local humanoidRootPart = self.Model.HumanoidRootPart
			beamEnd.WorldCFrame = beamEnd.WorldCFrame:Lerp(CFrame.new(self.BeamPos), p * 6)
			beamEnd.WorldCFrame = beamEnd.WorldCFrame:Lerp(CFrame.new(self.BeamPos), p * 6)
			humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(self.Face(self.BeamPos), p * 8)
		end
	end

	self.Intro()
end

return Animator