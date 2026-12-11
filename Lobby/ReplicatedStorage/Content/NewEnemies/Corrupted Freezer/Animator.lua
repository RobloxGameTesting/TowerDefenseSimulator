local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	local v = Animation.new({
		Track = self.Model.Animations.Attack,
		Target = animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	for k, v2 in {
		Fire = function() end
	} do
		v.Controller:GetMarkerReachedSignal(k):Connect(v2)
	end

	self.Executables = {
		PlayFire = function(p)
			self:Face(p, TweenInfo.new(0.5))
			v:Play()
		end,
		Fire = function(position)
			local guid = HttpService:GenerateGUID(false)

			local lifeTime = ItemDrop.GetTimeToDestinationWithGV(
				self.Model.BulletAttachment.Value.WorldPosition,
				position,
				self.Stats.ProjectileData.Gravity,
				self.Stats.ProjectileData.Speed
			) / self.Stats.ProjectileData.DeltaTime

			local clone = ReplicatedStorage.Assets.Effects.Mob.CorruptedFreezer.Bullet:Clone()
			clone.Parent = workspace.Trash
			clone.CFrame = self.Model.BulletAttachment.Value.WorldCFrame

			ItemDrop.Drop(
				self.Model.BulletAttachment.Value.WorldPosition + Vector3.new(0, 1, 0),
				position,
				clone,
				self.Stats.ProjectileData.DeltaTime,
				self.Stats.ProjectileData.Gravity,
				self.Stats.ProjectileData.Speed,
				function(_, p, p2)
					return (CFrame.lookAt(p, p2) * CFrame.Angles(0, 3.141592653589793, 0)).Rotation
				end
			):andThen(function()
				EmitterManager.Emit("Freeze", CFrame.new(position), 5, nil, nil, nil, {
					priority = "GameplayCritical"
				})

				for _, effect in clone:GetDescendants() do
					if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
						effect.Enabled = false
					end
				end

				TimescaleUtilities.CleanUp(clone, 3)
			end)

			AreaIndicatorStore.create(guid, {
				type = "full",
				radius = 2,
				tweenInfo = TweenInfo.new(lifeTime),
				lifeTime = lifeTime,
				color3 = Color3.fromRGB(255, 0, 64),
				position = position + Vector3.new(0, 0.1, 0),
				fadeInTime = 0.35
			})

			TimescaleUtilities.Wait(lifeTime + 0.1)

			AreaIndicatorStore.remove(guid)
		end
	}
end

return Animator