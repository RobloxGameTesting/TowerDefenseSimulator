local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	self.deathAnim = Animation.new({
		Target = animationController,
		Track = animations:WaitForChild("Death"),
		IgnorePriority = true
	})

	self.reviveAnim = Animation.new({
		Target = animationController,
		Track = animations:WaitForChild("Revive"),
		IgnorePriority = true
	})

	function self.ShockParticles(enabled: boolean)
		local torso = self.Model:FindFirstChild("Torso")

		if torso then
			for _, emitter in pairs(torso:GetChildren()) do
				if emitter:IsA("ParticleEmitter") and emitter.Name == "Lightning" then
					emitter.Enabled = enabled
				end
			end
		end
	end

	self.Executables = {
		Death = function()
			self.WalkTrack:Stop()
			self.deathAnim:Play()
			self.ShockParticles(false)
		end,
		Revive = function(p)
			local humanoidRootPart = self.Model:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart then
				local v = {}
				local v2 = {}
				v.WorldPosition = self.Model.PrimaryPart.Position + Vector3.new(0, 20, 0)
				v.WorldAxis = Vector3.new(0, 0, 1)

				v.WorldPosition = self.Model.PrimaryPart.Position + Vector3.new(0, 20, 0)
				v.WorldAxis = Vector3.new(0, 0, 1)

				v2.WorldPosition = humanoidRootPart.Node.WorldCFrame.Position
				v2.WorldAxis = Vector3.new(0, 0, 1)

				local v3 = LightningBolt.new(v, v2, 14)
				v3.Color = Color3.new(64 / 255, 1, 0.8)
				v3.PulseSpeed = 20
				v3.Frequency = 2
				v3.AnimationSpeed = 20

				Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)

				self:Delay(p)

				v3:DestroyDissipate()
				EmitterManager.Emit("EnergyExplosion", humanoidRootPart.Node.WorldCFrame, 2)
				self.Name = "Revived Frank"

				self.deathAnim:Stop()
				self.reviveAnim:Play().Ended:Connect(function()
					self.WalkTrack:Play()
					self.ShockParticles(true)
				end)
			end
		end
	}
end

return Animator