local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		humanoidRootPart.CFrame = CFrame.new(
			humanoidRootPart.CFrame.Position,
			(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
		)
	end

	local v = {
		self.Model.HumanoidRootPart.MobSpawn1,
		self.Model.HumanoidRootPart.MobSpawn2,
		self.Model.HumanoidRootPart.MobSpawn3,
		self.Model.HumanoidRootPart.MobSpawn4,
		self.Model.HumanoidRootPart.MobSpawn5,
		self.Model.HumanoidRootPart.MobSpawn6
	}

	self.Executables = {
		SpawnTroops = function(_, _)
			Animation.new({
				Track = self.Model.Animations.Smash,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(1.55)

			for _, v2 in pairs(v) do
				v2.Lava:Emit(10)
			end
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Dead:Play()
		end,
		Stomp = function(duration, p)
			local clone = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone.Orientation = Vector3.new(90, -90, 0)
			self.Model.Head.Scream:Play()

			Animation.new({
				Track = self.Model.Animations.Stomp,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.8)
			self.Model.Head.Stomp:Play()
			clone.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3, Transparency = 1 }
			):Play()
			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()
			end)
			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)
		end,
		Fireball = function(position, radius)
			self.Face(position)
			Animation.new({
				Track = self.Model.Animations.Fireball,
				Target = self.Model.AnimationController
			}):Play()

			local fireball = self.Model.Fireball
			fireball.Transparency = 0
			fireball.Size = Vector3.new(0, 0, 0)
			fireball.Fire.Enabled = true
			local fireball2 = ReplicatedStorage.Assets.Effects.Projectile.Fireball
			TweenService:Create(
				fireball,
				TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Size = Vector3.new(2, 2, 2) }
			):Play()
			self:Delay(0.7)
			local v2 = {
				["Part"] = fireball2,
				Speed = 30,
				Gravity = 0,
				Type = "Linear",
				Start = fireball.CFrame,
				End = position,
				Turn = 0
			}

			local calcDuration = Projectile:CalcDuration(v2)
			Projectile:Throw(v2)
			fireball.Size = Vector3.new(0, 0, 0)
			fireball.Transparency = 1
			fireball.Fire.Enabled = false
			self.Model.Head.Fireball:Play()

			TimescaleUtilities.Delay(calcDuration, function()
				EffectsController.Explosion({
					["Position"] = position,
					Radius = radius,
					Color = BrickColor.new("Br. yellowish orange"),
					Sound = 440145223,
					Material = Enum.Material.Neon,
					Particles = true,
					Visible = true
				})
			end)
		end
	}
end

return Animator