local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Shooting = false
	self.BeamPos = Vector3.new(0, 0, 0)

	Animation.new({ Track = self.Model.Animations.Rage, Target = self.Model.AnimationController })

	Animation.new({ Track = self.Model.Animations.Laser, Target = self.Model.AnimationController })

	local v = Animation.new({
		Track = self.Model.Animations.Rage,
		Target = self.Model.AnimationController
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.Laser,
		Target = self.Model.AnimationController
	})

	local beamEnd = self.Model.HumanoidRootPart:WaitForChild("BeamEnd")

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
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

		if enabled then
			head.Laser:Play()
		else
			head.Laser:Stop()
		end
	end

	self.Executables = {
		Barrage = function(shooting, _, p)
			self.Shooting = shooting

			if shooting then
				v:Play()

				v.Controller.Stopped:Wait()

				v2:Play()
				self.Face(p)
				self.EnableBeam(true)
			else
				v2:Stop()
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
end

return Animator