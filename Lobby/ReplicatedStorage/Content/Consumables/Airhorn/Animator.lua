local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local Airhorn = ReplicatedStorage.Assets.Effects.Client.Airhorn

return {
	OnEquip = function(data)
		return TypedPromise.new(function(callback, _, _)
			local playerByUserId = Players:GetPlayerByUserId(data.PlayerId)

			if not playerByUserId.Character then
				return
			end

			local entity = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character)
			entity:AddAccessories({ Airhorn })

			EasySound.Play({
				id = "rbxassetid://105240638886404",
				volume = 0.5,
				destroyOnEnd = true,
				parent = playerByUserId.Character,
				soundGroupName = "Towers"
			}, 0.67)

			if data.Executor == Players.LocalPlayer and not data.currentAnimations then
				local v = Animation.new({
					Track = Airhorn.Animations.Equip,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					Preload = true
				})

				local v2 = Animation.new({
					Track = Airhorn.Animations.Activate,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					IgnorePriority = true,
					Preload = true
				})

				v:Play()
				TimescaleUtilities.Wait(0.67)
				v2:Play()
				TimescaleUtilities.Wait(1.67)
			else
				TimescaleUtilities.Wait(2.34)
			end

			entity:RemoveAccessories(true)

			callback()
		end)
	end
}