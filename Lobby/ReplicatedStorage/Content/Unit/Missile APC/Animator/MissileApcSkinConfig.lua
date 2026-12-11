local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local CurrentCamera = workspace.CurrentCamera

local function scaleParticleHack(clone, p: number) -- 1 equivalent call inferred from this helper
	local parent = clone.Parent
	local model = Instance.new("Model")
	clone.Parent = model
	model:ScaleTo(p)
	clone.Parent = parent
	model:Destroy()
end

return {
	Overrides = {
		MissileExplosion = {
			Wonderland = function(_, p: number, position: Vector3)
				local clone = ReplicatedStorage.Assets.Effects.SingleEmit.WonderlandMissileExplosion:Clone()
				scaleParticleHack(clone, p) -- inferred equivalent call
				clone.Parent = CurrentCamera
				clone.Position = position
				EmitterManager.manualEmit(clone)
				Debris:AddItem(clone, 3)
			end
		},
		DeathExplosion = {
			Wonderland = function(p)
				local clone = ReplicatedStorage.Assets.Effects.SingleEmit.WonderlandApcDeath:Clone()
				clone.CFrame = p.Model.PrimaryPart.Node.WorldCFrame
				clone.Parent = workspace.Trash
				EmitterManager.manualEmit(clone)
				Debris:AddItem(clone, 2)
			end
		}
	},
	MissileExplosions = {
		Wonderland = { Name = "WonderlandMissileExplosion", Scale = 1 },
		Patriotic = {
			Name = "FireworkExplosion",
			Scale = 1 / 3
		},
		Werewolf = {
			Name = "PurpleExplosion",
			Scale = 1 / 3
		}
	},
	DeathExplosion = {
		Wonderland = { Name = "WonderlandApcDeath", Scale = 1 }
	},
	IgnoreReload = { Werewolf = true }
}