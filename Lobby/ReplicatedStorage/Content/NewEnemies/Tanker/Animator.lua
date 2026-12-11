local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self._deathAnimation = Animation.new({
		Track = self.Model.Animations:WaitForChild("Death"),
		Target = self.Model.AnimationController.Animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	self.Executables = {
		Death = function()
			self._deathAnimation:Play()
		end,
		Gas = function(scale: number, p: number)
			local tankerSmoke = ReplicatedStorage.Assets.Effects.Particles:FindFirstChild("TankerSmoke")

			if not tankerSmoke then
				return
			end

			local clone = tankerSmoke:Clone()
			clone:PivotTo(self.Model.HumanoidRootPart.CFrame * CFrame.new(0, -self.Height, 0))
			clone.Parent = workspace
			spr.target(clone, 1, 0.25, { Scale = scale })

			TimescaleUtilities.Delay(p, function()
				for _, emitter in ipairs(clone:GetDescendants()) do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end
			end)

			TimescaleUtilities.CleanUp(clone, p + 5)
		end,
		Explode = function(p)
			local clone = ReplicatedStorage.Assets.Effects.Particles.BoomerBile:Clone()
			clone:PivotTo(self.Model.HumanoidRootPart.CFrame)
			clone:ScaleTo(p)
			clone.Parent = workspace
			EmitterManager.manualEmit(clone)

			TimescaleUtilities.CleanUp(clone, 5)
		end
	}
end

return Animator