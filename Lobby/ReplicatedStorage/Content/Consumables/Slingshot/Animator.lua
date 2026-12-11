local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local Slingshot = ReplicatedStorage.Assets.Effects.Client.Slingshot

return {
	OnEquip = function(p)
		return TypedPromise.new(function(callback, _, _)
			local playerByUserId = Players:GetPlayerByUserId(p.PlayerId)

			if not playerByUserId.Character then
				return
			end

			local entity = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character)
			entity:AddAccessories({ Slingshot })

			EasySound.Play({
				id = "rbxassetid://106960324425526",
				volume = 0.5,
				destroyOnEnd = true,
				parent = playerByUserId.Character,
				soundGroupName = "Towers"
			}, 1)

			if p.Executor == Players.LocalPlayer then
				local v = Animation.new({
					Track = Slingshot.Animations.Equip,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					Preload = true
				})

				local v2 = Animation.new({
					Track = Slingshot.Animations.Activate,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					IgnorePriority = true,
					Preload = true
				})

				v:Play()
				TimescaleUtilities.Wait(1)
				v2:Play()
				TimescaleUtilities.Wait(1.43)
			else
				TimescaleUtilities.Wait(2.4299999999999997)
			end

			entity:RemoveAccessories(true)

			callback()
		end)
	end
}