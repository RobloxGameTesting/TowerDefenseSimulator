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

	local descendants = self.Model.BrickCube:QueryDescendants("Texture,Trail")

	self.Executables = {
		PlayFire = function(p)
			self.Model.BrickCube.Transparency = 0

			for _, texture in descendants do
				if texture:IsA("Texture") then
					texture.Transparency = 0
				else
					texture.Enabled = true
				end
			end

			self:Face(p, TweenInfo.new(0.5))
			v:Play()

			TimescaleUtilities.Delay(1.1, function()
				self.Model.BrickCube.Transparency = 1

				for _, texture in descendants do
					if texture:IsA("Texture") then
						texture.Transparency = 1
					else
						texture.Enabled = false
					end
				end
			end)
		end,
		Fire = function(data, position, p, _)
			local guid = HttpService:GenerateGUID(false)

			local position2 = p or self.Model.BrickBone.Value.WorldPosition

			local lifeTime = ItemDrop.GetTimeToDestinationWithGV(position2, position, data.Gravity, data.Speed) / data.DeltaTime

			local clone = self.Model.BrickCube:Clone()
			clone.Transparency = 0
			clone.RigidConstraint:Destroy()
			clone.Anchored = true
			clone.Parent = workspace.Trash
			clone.Position = position2

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("Texture") then
					descendant.Transparency = 0
				elseif descendant:IsA("Trail") then
					descendant.Enabled = true
				end
			end

			ItemDrop.Drop(position2, position, clone, data.DeltaTime, data.Gravity, data.Speed, function(p2, p3, p4)
				return (CFrame.lookAt(p3, p4) * CFrame.Angles(math.rad(p2 * 47), math.rad(p2 * 20), 0)).Rotation
			end):andThen(function()
				EmitterManager.Emit("BuilderEmit", CFrame.new(position), 2)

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