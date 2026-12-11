local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local pumpkin = ReplicatedStorage.Assets.Effects.Client.Pumpkin
		state.clearAccessories = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ pumpkin })

		local pumpkin2 = playerByUserId.Character:FindFirstChild("Pumpkin")

		local create = Create("Sound", { SoundId = "rbxassetid://125506278754588", Volume = 1.5 })

		create.Parent = playerByUserId.Character.Head
		create:Play()
		create.Ended:Connect(function()
			create:Destroy()
		end)

		TimescaleUtilities.Delay(0.3, function()
			if pumpkin2 and pumpkin2.Parent then
				pumpkin2.Handle[2].SharpTrail.Enabled = false
			end
		end)

		if state.Executor == Players.LocalPlayer then
			local v = Animation.new({
				Track = pumpkin.Animations.Equip,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local v2 = Animation.new({
				Track = pumpkin.Animations.Idle,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local throw = Animation.new({
				Track = pumpkin.Animations.Throw,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true,
				Preload = true
			})

			v2:Play(0)
			v:Play(0)

			state.currentAnimations = {
				v2,
				v,
				throw = throw
			}
		end

		callback()
	end)
end

function Animator.OnUnequip(state)
	return TypedPromise.new(function(callback)
		if not Players:GetPlayerByUserId(state.PlayerId).Character then
			return
		end

		if state.clearAccessories then
			state.clearAccessories()
			state.clearAccessories = nil
		end

		if state.Executor == Players.LocalPlayer then
			for k, currentAnimation in state.currentAnimations do
				if k ~= "throw" then
					currentAnimation:Stop(0)
				end
			end
		end

		callback()
	end)
end

function Animator.OnUse(p)
	if p.currentAnimations then
		p.currentAnimations.throw:Play(0)
	end

	local context = p.Context

	local playerByUserId = Players:GetPlayerByUserId(context.playerId)

	return TypedPromise.new(function(callback, callback2)
		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		if not (playerByUserId.Character and playerByUserId.Character:FindFirstChild("RightHand")) then
			callback2("Invalid player character")
			return
		end

		local clone = ReplicatedStorage.Assets.Effects.Client.Pumpkin.Handle:Clone()
		clone.CanCollide = false
		clone.Anchored = true
		clone.Position = playerByUserId.Character.RightHand.Position
		clone.Parent = workspace

		local create = Create("Sound", { SoundId = "rbxassetid://17431361115", Volume = 1 })

		create.Parent = clone
		create:Play()

		ItemDrop.Drop(
			clone.Position,
			context.position,
			clone,
			context.dtMultiplier,
			context.gravity,
			context.velocity,
			function(p2, p3, p4)
				return (CFrame.lookAt(p4, p3) * CFrame.Angles(math.rad(p2 * 95), math.rad(p2 * 25), 0)).Rotation
			end
		):andThen(function()
			EmitterManager.Emit(
				context.use == "buff" and "PumpkinExplosionDebuff" or "PumpkinExplosion",
				CFrame.new(context.position) * CFrame.new(0, 2, 0),
				context.useData.explosionRadius,
				1,
				true
			)
		end):finally(function()
			clone:Destroy()
			callback()
		end)
	end)
end

return Animator