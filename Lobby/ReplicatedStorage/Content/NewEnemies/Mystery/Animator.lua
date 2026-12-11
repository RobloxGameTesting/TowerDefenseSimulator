local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Animator = {}
Animator.__index = Animator

function Animator.Initialize(object)
	object.OnDestroy:Connect(function()
		local clone = ReplicatedStorage.Assets.Effects.Mob.MysteryDeath:Clone()
		clone.Parent = workspace.Trash
		clone.Position = object.Model.PrimaryPart.Position
		EmitterManager.manualEmit(clone)
		object:Delay(1, function()
			clone:Destroy()
		end)
	end)
end

return Animator