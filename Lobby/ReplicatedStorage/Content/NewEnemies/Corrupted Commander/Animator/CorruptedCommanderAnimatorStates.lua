local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local CorruptedCommander = ReplicatedStorage.Assets.Effects.Mob.CorruptedCommander

return {
	{
		name = "FireWeapon",
		onEnter = function(object, p)
			local v = object:animate("Fire")

			local v2 = 1

			if p and p[v2] then
				object:Face(p[v2], TweenInfo.new(0.5), true)
			end

			local connection = v:GetMarkerReachedSignal("Shoot"):Connect(function()
				v2 += 1

				if p and p[v2] then
					object:Face(p[v2], TweenInfo.new(0.1), true)
				end

				local clone = CorruptedCommander.Bullet:Clone()
				clone.Parent = workspace

				if p and p[v2 - 1] then
					clone.CFrame = CFrame.new(object.Model.MuzzleFlash.Value.WorldPosition, p[v2 - 1])

					local v3 = (object.Model.MuzzleFlash.Value.WorldPosition - p[v2 - 1]).Magnitude / 40

					local worldPosition = p[v2 - 1] + Vector3.new(0, 1, 0)

					TweenService:Create(
						clone["1"],
						TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ WorldPosition = worldPosition }
					):Play()

					TimescaleUtilities.Delay(0.15, function()
						TweenService:Create(
							clone["2"],
							TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
							{ WorldPosition = worldPosition }
						):Play()
					end)

					TimescaleUtilities.CleanUp(clone, v3 + 0.1)
				else
					clone.CFrame = object.Model.MuzzleFlash.Value.WorldCFrame

					local worldPosition = object.Model.MuzzleFlash.Value.WorldPosition + object.Model.MuzzleFlash.Value.WorldCFrame.LookVector * 50

					TweenService:Create(
						clone["1"],
						TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ WorldPosition = worldPosition }
					):Play()

					TimescaleUtilities.Delay(0.15, function()
						TweenService:Create(
							clone["2"],
							TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
							{ WorldPosition = worldPosition }
						):Play()
					end)

					TimescaleUtilities.CleanUp(clone, 1.35)
				end

				TweenService:Create(clone.PointLight, TweenInfo.new(0.2, Enum.EasingStyle.Linear), {
					Brightness = 0
				}):Play()

				EmitterManager.manualEmit(object.Model.MuzzleFlash.Value)
				object:playSound("Shoot")
			end)

			object:Delay(v.Length)
			connection:Disconnect()
		end
	},
	{
		name = "Walk",
		onEnter = function(_) end
	},
	{
		name = "SummonAPCs",
		onEnter = function(object)
			object:animate("CallToArms")
			EmitterManager.manualEmit(object.Model.RadioEffect.Value)
			object:playSound("SummonAPCs")
		end
	},
	{
		name = "CallToWar",
		onEnter = function(object)
			object:animate("WarCry")
			local clone = CorruptedCommander.Scream:Clone()
			clone.Position = object.Model.PrimaryPart.Node.WorldPosition + Vector3.new(0, 0.2, 0)
			clone.Parent = object.Model.PrimaryPart
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 5)

			object:playSound("CallToWar")
		end
	},
	{
		name = "Death",
		onEnter = function(object)
			object:animate("Death")
			object:playSound("Death")

			object:Delay(5)
			local clone = CorruptedCommander.DeathEffect:Clone()
			clone.Position = object.Model.PrimaryPart.Node.WorldPosition + Vector3.new(0, 0.2, 0)
			clone.Parent = workspace
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 5)
			object:Delay(0.02)
		end
	}
}