local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local ProteinShake = ReplicatedStorage.Assets.Effects.Client.ProteinShake

return {
	OnEquip = function(data)
		return TypedPromise.new(function(callback, _, _)
			local playerByUserId = Players:GetPlayerByUserId(data.PlayerId)

			if not playerByUserId.Character then
				return
			end

			local entity = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character)
			entity:AddAccessories({ ProteinShake })

			local proteinShake = playerByUserId.Character:FindFirstChild("ProteinShake")
			local handle = proteinShake and proteinShake:FindFirstChild("Handle")

			if handle and handle:IsA("BasePart") then
				TimescaleUtilities.Delay(2.5, function()
					handle.Transparency = 1
				end)
			end

			EasySound.Play({
				id = "rbxassetid://73900097448970",
				volume = 0.5,
				destroyOnEnd = true,
				parent = playerByUserId.Character,
				soundGroupName = "Towers"
			}, 1)

			if data.Executor == Players.LocalPlayer and not data.currentAnimations then
				local v = Animation.new({
					Track = ProteinShake.Animations.Equip,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					Preload = true
				})

				local v2 = Animation.new({
					Track = ProteinShake.Animations.Activate,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					IgnorePriority = true,
					Preload = true
				})

				v:Play()
				TimescaleUtilities.Wait(1)
				v2:Play()
				TimescaleUtilities.Wait(2.57)
			else
				TimescaleUtilities.Wait(3.57)
			end

			entity:RemoveAccessories(true)

			callback()
		end)
	end
}