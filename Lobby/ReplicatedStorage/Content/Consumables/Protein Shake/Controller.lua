local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EnemyQueueService = require(ServerStorage.Server.Services.Game.EnemyQueueService)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Player = require(ServerStorage.Server.Modules.Player)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Controller = {}

function Controller.CreateContext(p)
	p.amount = 3
	p.modifier = Enum2.Modifier.Bloated
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2)
		local context = p.Context
		local playerByUserId = Players:GetPlayerByUserId(context.playerId)

		if not (playerByUserId and Player.GetEntityFromPlayer(playerByUserId)) then
			callback2("Invalid player")
			return
		end

		EnemyQueueService.addModifier(playerByUserId, context.modifier, context.amount)

		task.wait(0.1)
		callback()
	end)
end

return Controller