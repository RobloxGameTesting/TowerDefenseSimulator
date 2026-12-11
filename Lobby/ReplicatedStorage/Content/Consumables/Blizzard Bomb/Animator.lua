local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local function createSound(humanoidRootPart)
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://17410058511"

	if not sound.Loaded then
		sound.Loaded:Wait()
	end

	sound.PlaybackSpeed = 1 * GameState.TimeScale
	sound.Parent = humanoidRootPart
	sound:Play()
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
end

local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local radio = ReplicatedStorage.Assets.Effects.Client.Radio
		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ radio })

		if state.Executor == Players.LocalPlayer then
			local v = Animation.new({
				Track = radio.Animations.Equip,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local v2 = Animation.new({
				Track = radio.Animations.Idle,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			v2:Play(0)
			v:Play(0)

			state.currentAnimations = { v2, v }
		end

		callback()
	end)
end

function Animator.OnUnequip(data)
	return TypedPromise.new(function(callback)
		local playerByUserId = Players:GetPlayerByUserId(data.PlayerId)

		if not playerByUserId.Character then
			return
		end

		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):RemoveAccessories(true)

		if data.Executor == Players.LocalPlayer then
			for _, currentAnimation in data.currentAnimations do
				currentAnimation:Stop(0)
			end
		end

		callback()
	end)
end

function Animator.OnUse(p)
	task.spawn(function()
		local character = Players:GetPlayerByUserId(p.PlayerId).Character

		if character and character:FindFirstChild("HumanoidRootPart") then
			createSound(character.HumanoidRootPart)
		end
	end)

	return TypedPromise.new(function(callback, _, callback2)
		local dropInfo = p.Context.dropInfo
		local clone = nil

		local clone2 = ReplicatedStorage.Assets.Effects.Client.BlizzardBomb:Clone()
		clone2:PivotTo(CFrame.new(dropInfo.startPosition))
		clone2.Parent = workspace

		ItemDrop.Drop(
			dropInfo.startPosition,
			dropInfo.endPosition,
			clone2,
			dropInfo.deltaMultiplier,
			dropInfo.gravity,
			dropInfo.velocity,
			function(p2, p3, p4)
				return (CFrame.new(p4, p3) * CFrame.Angles(math.rad(p2 * 90), 0, (math.rad(p2 * 10)))).Rotation
			end
		):andThen(function()
			EmitterManager.Emit("IcicleExplosion", CFrame.new(dropInfo.endPosition), 10)

			clone2:Destroy()

			clone = ReplicatedStorage.Assets.Effects.Client.BlizzardEffect:Clone()
			clone:PivotTo(CFrame.new(dropInfo.endPosition) * CFrame.Angles(0, 0, 1.5707963267948966))
			clone.Parent = workspace.Terrain

			clone.PrimaryPart.Start.PlaybackSpeed = 1 * GameState.TimeScale
			clone.PrimaryPart.Loop.PlaybackSpeed = 1 * GameState.TimeScale
			clone.PrimaryPart.End.PlaybackSpeed = 1 * GameState.TimeScale

			clone.PrimaryPart.Start:Play()
			local endedConnection = nil
			endedConnection = clone.PrimaryPart.Start.Ended:Connect(function()
				endedConnection:Disconnect()
				clone.PrimaryPart.Loop:Play()
			end)

			TimescaleUtilities.Delay(p.Context.lifeTime, function()
				clone.PrimaryPart.Loop:Stop()
				clone.PrimaryPart.End:Play()

				for _, emitter in clone:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end

				task.delay(15, function()
					clone:Destroy()
					callback()
				end)
			end)
		end)

		callback2(function()
			if clone2 then
				clone2:Destroy()
			end

			if clone then
				clone:Destroy()
			end
		end)
	end)
end

return Animator