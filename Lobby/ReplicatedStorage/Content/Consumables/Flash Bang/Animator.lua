local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local flashbang = ReplicatedStorage.Assets.Effects.Client.Flashbang
		state.clearAccessories = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ flashbang })

		local create = Create("Sound", { SoundId = "rbxassetid://17431361625", Volume = 1 })

		create.Parent = playerByUserId.Character.Head
		create:Play()
		create.Ended:Connect(function()
			create:Destroy()
		end)

		if state.Executor == Players.LocalPlayer then
			local v = Animation.new({
				Track = flashbang.Animations.Equip,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local v2 = Animation.new({
				Track = flashbang.Animations.Idle,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local throw = Animation.new({
				Track = flashbang.Animations.Throw,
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
	local lifeTime = context.lifeTime or 2

	return TypedPromise.new(function(callback, callback2)
		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		if not (playerByUserId.Character and playerByUserId.Character:FindFirstChild("RightHand")) then
			callback2("Invalid player character")
			return
		end

		local total = 0

		local clone = ReplicatedStorage.Assets.Effects.Client.Flashbang.Handle:Clone()
		clone.CanCollide = false
		clone.Anchored = true
		clone.Position = playerByUserId.Character.RightHand.Position
		clone.Parent = workspace

		local create = Create("Sound", { SoundId = "rbxassetid://17431361115", Volume = 1 })

		create.Parent = clone
		create:Play()

		Projectile:throwWithPhysics({
			asset = clone,
			duration = lifeTime,
			start = clone.Position,
			target = context.position,
			rotation = function(vector3: Vector3)
				total += 0.1 * vector3.Magnitude / 10
				return CFrame.Angles(context.noise + total, context.noise + total, 0)
			end,
			include = {
				workspace:WaitForChild("Map"),
				workspace:WaitForChild("Cliff"),
				workspace:WaitForChild("Ground")
			}
		}):andThen(function(position: Vector3)
			local create2 = Create("Sound", {
				SoundId = "rbxassetid://17431361254",
				Volume = 1,
				PlayOnRemove = true
			})

			create2.Parent = clone
			create2:Play()

			EmitterManager.Emit("FlashBang", CFrame.new(position), 5, nil, nil, nil, {
				priority = "GameplayCritical"
			})
		end):finally(function()
			clone:Destroy()
			callback()
		end)
	end)
end

return Animator