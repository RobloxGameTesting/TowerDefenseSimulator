local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local SpeedyKing = ReplicatedStorage.Assets.Effects.Mob.SpeedyKing

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Death = function()
			local death = self.Model.Animations:FindFirstChild("Death")

			if death then
				Animation.new({ Track = death, Target = self.Model.AnimationController }):Play()
			end

			local primaryPart = self.Model.PrimaryPart
			local clone = SpeedyKing.DeathEffect:Clone()
			clone.Position = primaryPart.Position - Vector3.new(0, self.Height - 0.05, 0)
			clone.Parent = workspace.Trash

			EmitterManager.toggle(clone, true)
			self:Wait(self.Stats.BuffDisplayDuration)
			EmitterManager.toggle(clone, false)

			Debris:AddItem(clone, 3)
		end
	}
end

return Animator