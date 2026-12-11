game:GetService("Lighting")
game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
require(ReplicatedStorage.Client.Modules.Laser)
require(ReplicatedStorage.Shared.Modules.Projectile)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

require(ReplicatedStorage.Client.Modules.Replicators.ClientGameMiddleware)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
require(ReplicatedStorage.Shared.Modules.Enum)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
require(ReplicatedStorage.Shared.Modules.Network)
require(ReplicatedStorage.Shared.Modules.spr)

Random.new()

local Elf = ReplicatedStorage.Assets.Effects.Mob:WaitForChild("Elf")

function Animator:Initialize()
	self.Shooting = false
	Random.new()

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

	self.Model:WaitForChild("Head")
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
			Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play()

			local face = self.Face(p)
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = face }
			):Play()

			snowball.Size = Vector3.new(0.2, 0.2, 0.2)
			snowball.Transparency = 0

			TweenService:Create(
				snowball,
				TweenInfo.new(0.75, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = size }
			):Play()
		end,
		Shoot = function(p, p2)
			local snowball = self.Model.Snowball
			snowball.Transparency = 1

			local clone = Elf.Snowball:Clone()
			clone.Parent = workspace.Trash

			local position = snowball.Position

			ItemDrop.Drop(position, p, clone, 5, -0.9, 3, function(p3, p4, p5)
				local v = CFrame.lookAt(p4, p5) * CFrame.Angles(1.5707963267948966, p3, 0)
				return v - v.Position
			end):andThen(function(p3)
				clone:Destroy()
				EmitterManager.Emit("IceExplosion", CFrame.new(p3 or p), p2)
				Shaker:Shake({ 6.3, 20.5, 0.1, 1 }, 0.3, 0.2)
			end):finally(function()
				clone:Destroy()
			end)

			task.delay(0, function()
				clone.Trail.Enabled = true
			end)
		end
	}
end

return Animator