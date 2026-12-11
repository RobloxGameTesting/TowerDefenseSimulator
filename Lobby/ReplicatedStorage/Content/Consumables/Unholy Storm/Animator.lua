local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local UnholyStorm = ReplicatedStorage.Assets.Effects.Client.UnholyStorm
local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local unholyStorm = UnholyStorm.UnholyStorm
		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ unholyStorm })

		local humanoidRootPart = playerByUserId.Character:WaitForChild("HumanoidRootPart")
		local unholyStorm2 = playerByUserId.Character:FindFirstChild("UnholyStorm")

		if unholyStorm2 and humanoidRootPart then
			local stormCore = unholyStorm2:WaitForChild("StormCore")
			local stormCore2 = Instance.new("Motor6D")
			stormCore2.Name = "StormCore"
			stormCore2.C0 = CFrame.new(0, -0.111915112, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
			stormCore2.C1 = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
			stormCore2.Parent = stormCore
			stormCore2.Part0 = humanoidRootPart
			stormCore2.Part1 = stormCore
			state.effectMotor = stormCore2
		end

		if state.Executor == Players.LocalPlayer and not state.currentAnimations then
			state.currentAnimations = {
				activate = Animation.new({
					Track = unholyStorm.Animations.Activate,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					Preload = true
				}),
				equip = Animation.new({
					Track = unholyStorm.Animations.Equip,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					Preload = true
				}),
				loop = Animation.new({
					Track = unholyStorm.Animations.Loop,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					IgnorePriority = true,
					Preload = true
				})
			}

			state.currentAnimations.equip:Play()
			TimescaleUtilities.Wait(1)
			state.currentAnimations.loop:Play()
		end

		callback()
	end)
end

function Animator.OnUnequip(data)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(data.PlayerId)

		if not playerByUserId.Character then
			return
		end

		if not data.activated then
			PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):RemoveAccessories(true)

			if data.effectMotor then
				data.effectMotor:Destroy()
			end

			if data.Executor == Players.LocalPlayer then
				for _, currentAnimation in data.currentAnimations do
					currentAnimation:Stop()
				end
			end
		end

		callback()
	end)
end

function Animator.OnUse(state)
	return TypedPromise.new(function(callback, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		state.activated = true
		local entity = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character)
		local clone

		if state.currentAnimations then
			state.currentAnimations.loop:Stop()
			state.currentAnimations.activate:Play()
			clone = UnholyStorm.UnholyStormVFX:Clone()
			clone.Parent = workspace
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { playerByUserId.Character }
			local raycastResult = workspace:Raycast(
				playerByUserId.Character.HumanoidRootPart.Position,
				Vector3.new(0, -15, 0),
				raycastParams
			)

			if raycastResult then
				clone:PivotTo(CFrame.new(raycastResult.Position))
			else
				clone:PivotTo(playerByUserId.Character.HumanoidRootPart.CFrame - Vector3.new(0, 3, 0))
			end

			EmitterManager.toggle(clone, true)
		end

		TimescaleUtilities.Wait(2.67)
		entity:RemoveAccessories(true)

		if state.effectMotor then
			state.effectMotor:Destroy()
		end

		if clone then
			EmitterManager.toggle(clone, false)
			task.wait(0.5)
			clone:Destroy()
		end

		callback()
	end)
end

return Animator