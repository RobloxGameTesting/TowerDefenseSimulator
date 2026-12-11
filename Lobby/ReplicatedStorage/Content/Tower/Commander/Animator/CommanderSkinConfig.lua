local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local CommanderSkinConfig = {}

CommanderSkinConfig.Overrides = {
	Bullet = {
		Aqua = function(p, vector3: Vector3, worldPosition: Vector3)
			local clone = p.Model.Bullet:Clone()

			local v = (vector3 - worldPosition).Magnitude * 0.015

			clone.Front.Beam.Enabled = true

			clone.CFrame = CFrame.new(vector3, worldPosition) * CFrame.Angles(0, 0, 3.141592653589793)
			TweenService:Create(clone.Front, TweenInfo.new(0.025, Enum.EasingStyle.Linear), {
				WorldPosition = worldPosition
			}):Play()
			TimescaleUtilities.Delay(0.025, function()
				TweenService:Create(clone.Back, TweenInfo.new(v, Enum.EasingStyle.Linear), {
					WorldPosition = worldPosition
				}):Play()
			end)

			TimescaleUtilities.CleanUp(clone, 0.025 + v * 2)

			clone.Parent = workspace.Trash
		end,
		Wonderland = function(p, vector3: Vector3, worldPosition: Vector3)
			local v = (vector3 - worldPosition).Magnitude / 100
			local clone = p.Model.Bullet:Clone()
			clone.Parent = workspace.Trash
			clone.CFrame = CFrame.lookAt(vector3, worldPosition)

			clone.Front.Beam.Enabled = true

			TweenService:Create(clone.Front, TweenInfo.new(v, Enum.EasingStyle.Linear), {
				WorldPosition = worldPosition
			}):Play()

			TimescaleUtilities.Delay(0.05, function()
				TweenService:Create(clone.Back, TweenInfo.new(v, Enum.EasingStyle.Linear), {
					WorldPosition = worldPosition
				}):Play()
			end)

			TimescaleUtilities.CleanUp(clone, 0.05 + v)
		end,
		Referee = function(p, position, p2)
			local clone = p.Model.RedCard:Clone()
			clone.Size *= 1.25
			clone.Transparency = 0
			clone.Parent = workspace.Trash
			clone.Position = position

			ItemDrop.Drop(position, p2, clone, 7, -1, 1, function(p3, p4, _)
				return CFrame.lookAt(p4, p2).Rotation * CFrame.Angles(math.rad(p3 * 280), 0, 0)
			end):andThen(function()
				clone:Destroy()
			end)
		end
	}
}

CommanderSkinConfig.Overrides.Bullet.Werewolf = CommanderSkinConfig.Overrides.Bullet.Aqua
CommanderSkinConfig.Overrides.Bullet.Seal = CommanderSkinConfig.Overrides.Bullet.Wonderland

CommanderSkinConfig.Effects = {
	Unequip = {
		Patriotic = function(p)
			TimescaleUtilities.Wait(1)
			local nom = p.Model.PrimaryPart and p.Model.PrimaryPart:FindFirstChild("Nom")

			if nom and nom:IsA("Sound") then
				nom:Play()
			end
		end
	}
}

return CommanderSkinConfig