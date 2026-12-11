local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local NecromancersTome = ReplicatedStorage.Assets.Effects.Client.NecromancersTome
local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ NecromancersTome })

		local humanoidRootPart = playerByUserId.Character:WaitForChild("HumanoidRootPart")
		local necromancersTome = playerByUserId.Character:FindFirstChild("NecromancersTome")

		if necromancersTome and humanoidRootPart then
			local tomebookfinal = necromancersTome:WaitForChild("tomebookfinal")
			local tomebookfinal2 = Instance.new("Motor6D")
			tomebookfinal2.Name = "tomebookfinal"
			tomebookfinal2.C0 = CFrame.new(-0.0535962433, -0.0678377151, -0.317826807, 0, 0, 1, 0, 1, -0, -1, 0, 0)

			tomebookfinal2.C1 = CFrame.new(0, 0, 0.0199999958, 1, 0, 0, 0, 1, 0, 0, 0, 1)
			tomebookfinal2.Parent = tomebookfinal
			tomebookfinal2.Part0 = humanoidRootPart
			tomebookfinal2.Part1 = tomebookfinal
			state.tomeMotor = tomebookfinal2
			state.model = necromancersTome
		end

		if state.Executor == Players.LocalPlayer and not state.currentAnimations then
			state.currentAnimations = {
				activate = Animation.new({
					Track = NecromancersTome.Animations.Activate,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					Preload = true
				}),
				equip = Animation.new({
					Track = NecromancersTome.Animations.Equip,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					Preload = true
				}),
				loop = Animation.new({
					Track = NecromancersTome.Animations.Loop,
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

			if data.tomeMotor then
				data.tomeMotor:Destroy()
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
		local curseUse = state.model:FindFirstChild("CurseUse")
		local curseOutline = state.model:FindFirstChild("CurseOutline")

		if state.currentAnimations and curseUse and curseOutline then
			state.currentAnimations.loop:Stop()
			state.currentAnimations.activate:Play()

			local humanoidRootPart = playerByUserId.Character:WaitForChild("HumanoidRootPart")
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { playerByUserId.Character }

			local raycastResult = workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -15, 0), raycastParams)

			if raycastResult then
				curseUse:PivotTo(CFrame.new(raycastResult.Position + Vector3.new(0, 0.5, 0)))
				curseOutline:PivotTo(CFrame.new(raycastResult.Position))
			end
		end

		local v = state.Context.Duration - 1.97
		EmitterManager.toggle(curseUse, true)
		TimescaleUtilities.Wait(1.97)
		EmitterManager.toggle(curseUse, false)
		EmitterManager.toggle(curseOutline, true)

		if state.tomeMotor then
			state.tomeMotor:Destroy()
		end

		TimescaleUtilities.Wait(v)
		entity:RemoveAccessories(true)
		callback()
	end)
end

return Animator