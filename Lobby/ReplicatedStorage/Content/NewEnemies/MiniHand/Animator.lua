local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local HandBoss = ReplicatedStorage.Assets.Effects.Mob.HandBoss

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	local v = Animation.new({
		Target = animationController,
		Track = animations.Shoot_old,
		Preload = true,
		IgnorePriority = true,
		IsPersistent = true
	})

	self.Executables = {
		SwingHand = function(p)
			self.LookAt = self:Face(
				p.Position,
				TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				true
			)
		end,
		FireAt = function(data)
			v:Play()

			self:Delay(0.8)

			local clone = HandBoss.Bullet:Clone()
			clone.Parent = workspace.Trash
			clone.CFrame = self.Model.ParticleRef.MuzzleFlash.Value.WorldCFrame

			EmitterManager.manualEmit(self.Model.ParticleRef.MuzzleFlash.Value)

			ItemDrop.Drop(
				data.start,
				data.goal,
				clone,
				data.dtMultiplier,
				data.gravity,
				data.velocity,
				function(_, p, p2)
					return CFrame.lookAt(p2, p).Rotation
				end
			):andThen(function()
				local v2 = math.rad(self.Stats.FOV / 2)
				local v3 = self.Stats.Range * math.tan(v2)

				EmitterManager.Emit("FrostyExplosionNarrator", CFrame.new(data.goal), v3)
				clone:Destroy()
			end)
		end,
		AreaIndicator = function(p: number, radius: number, cframe: CFrame, lifeTime: number)
			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = p > 0 and "normal" or "full",
				radius = radius,
				initialAngle = p > 0 and 0 or false,
				desiredAngle = p > 0 and p,
				color3 = Color3.fromRGB(255, 0, 64),
				cframe = p > 0 and cframe,
				position = p == 0 and cframe.Position,
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = lifeTime
			})

			self:Wait(lifeTime + 1)
			AreaIndicatorStore.remove(guid)
		end,
		Death = function()
			Animation.new({ Target = animationController, Track = animations.Death }):Play()
		end
	}
end

return Animator