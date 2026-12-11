local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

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

		local grenade = ReplicatedStorage.Assets.Effects.Client.Grenade
		state.clearAccessories = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ grenade })

		local create = Create("Sound", { SoundId = "rbxassetid://17428226590", Volume = 0.5 })

		create.Parent = playerByUserId.Character.Head
		create:Play()
		create.Ended:Connect(function()
			create:Destroy()
		end)

		if state.Executor == Players.LocalPlayer then
			local v = Animation.new({
				Track = grenade.Animations.Equip,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local v2 = Animation.new({
				Track = grenade.Animations.Idle,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local throw = Animation.new({
				Track = grenade.Animations.Throw,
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
	local lifeTime = context.lifeTime or 3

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

		local clone = ReplicatedStorage.Assets.Effects.Client.Grenade:Clone()
		clone.Parent = workspace
		local handle = clone.Handle
		handle.Anchored = true
		handle:PivotTo(playerByUserId.Character.RightHand.CFrame)

		local create = Create("Sound", { SoundId = "rbxassetid://17437371807", Volume = 0.5 })

		create.Parent = playerByUserId.Character.RightHand
		create:Play()
		create.Ended:Connect(function()
			create:Destroy()
		end)

		Projectile:throwWithPhysics({
			asset = handle,
			duration = lifeTime,
			start = handle.Position,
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
			EffectsController.Explosion({ Position = position, Radius = 6 })
		end):finally(function()
			handle:Destroy()
			callback()
		end)
	end)
end

return Animator