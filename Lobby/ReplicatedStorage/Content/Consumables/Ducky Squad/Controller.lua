local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Player = require(ServerStorage.Server.Modules.Player)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local UnitService = require(ServerStorage.Server.Services.Game.UnitService)
local Controller = {}

function Controller.CreateContext(p)
	p.unitsToSend = { "Fire Ducky", "Confusion Ducky", "Ice Ducky", "Poison Ducky", "Shock Ducky" }
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2)
		local context = p.Context
		local playerByUserId = Players:GetPlayerByUserId(context.playerId)
		local owner = playerByUserId and Player.GetEntityFromPlayer(playerByUserId)

		if not owner then
			callback2("Invalid player")
			return
		end

		for _, name in context.unitsToSend do
			UnitService.CreateNewUnit({ name = name, owner = owner })

			TimescaleUtilities.Wait(1)
		end

		TimescaleUtilities.Wait(0.1)

		callback()
	end)
end

return Controller