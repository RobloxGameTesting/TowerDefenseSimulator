local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

return {
	Overrides = {
		Bullet = {
			Wonderland = function(_, vector3: Vector3, worldPosition: Vector3)
				local v = (vector3 - worldPosition).Magnitude / 100
				local clone = ReplicatedStorage.Assets.Effects.Projectile.WonderlandApcBullet:Clone()
				clone.Parent = workspace.Trash
				clone.CFrame = CFrame.lookAt(vector3, worldPosition)

				TweenService:Create(clone.Front, TweenInfo.new(v, Enum.EasingStyle.Linear), {
					WorldPosition = worldPosition
				}):Play()

				TimescaleUtilities.Delay(0.05, function()
					TweenService:Create(clone.Back, TweenInfo.new(v, Enum.EasingStyle.Linear), {
						WorldPosition = worldPosition
					}):Play()
				end)

				TimescaleUtilities.CleanUp(clone, 0.05 + v)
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
	DeathExplosion = {}
}