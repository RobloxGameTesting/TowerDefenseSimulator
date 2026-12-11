local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Death = function()
			local solarParticles = self.Model.Torso.Center:Clone()
			solarParticles.Name = "SolarParticles"
			solarParticles.Parent = workspace.Terrain
			solarParticles.WorldPosition = self.Model.Torso.Center.WorldPosition
			solarParticles.DeathEmitter:Emit(40)

			TimescaleUtilities.Delay(3, function()
				solarParticles:Destroy()
			end)
		end
	}
end

return Animator