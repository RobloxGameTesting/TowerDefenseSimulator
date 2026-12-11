local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local Elf = ReplicatedStorage2.Assets.Effects.Mob:WaitForChild("Elf")

function Animator:Initialize()
	self.Shooting = false
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	function self.IgnoreList()
		local characters = {
			self.Model,
			workspace.Map.Boundaries,
			workspace.Towers,
			workspace.ClientUnits,
			workspace.CurrentCamera,
			workspace.Replicate
		}

		for _, child in pairs(game.Players:GetChildren()) do
			table.insert(characters, child.Character)
		end

		return characters
	end

	local size = self.Model.Snowball.Size

	self.Executables = {
		Death = function()
			self.Model.Snowball.Transparency = 1
			Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			}):Play()
		end,
		Roll = function(p)
			local snowball = self.Model.Snowball
			local v = Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			})

			v:Play()
			v:Play()

			local face = self.Face(p)
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = face }
			):Play()
			local face2 = self.Face(p)
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = face2 }
			):Play()

			snowball.Size = Vector3.new(0.2, 0.2, 0.2)
			snowball.Transparency = 0
			snowball.Size = Vector3.new(0.2, 0.2, 0.2)
			snowball.Transparency = 0

			TweenService:Create(
				snowball,
				TweenInfo.new(0.75, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = size }
			):Play()
		end,
		Shoot = function(position)
			local snowball = self.Model.Snowball
			snowball.Transparency = 1

			local clone_2 = Elf.Snowball:Clone()
			clone_2.Parent = workspace.Trash
			local clone = Elf.Snowball:Clone()
			clone.Parent = workspace.Trash

			local _position = snowball.Position
			local position2 = snowball.Position

			ItemDrop.Drop(position2, position, clone, 5, -0.9, 3, function(p, p2, p3)
				local v = CFrame.lookAt(p2, p3) * CFrame.Angles(1.5707963267948966, p, 0)
				return v - v.Position
			end):andThen(function()
				clone:Destroy()
				EmitterManager.Emit("SnowExplosion", CFrame.new(position))
				Shaker:Shake({ 6.3, 20.5, 0.1, 1 }, 0.3, 0.2)
			end)

			TimescaleUtilities.Delay(0.01, function()
				clone.Trail.Enabled = true
			end)
		end
	}
end

return Animator