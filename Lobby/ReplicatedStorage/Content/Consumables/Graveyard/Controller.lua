local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EnemyService = require(ServerStorage.Server.Services.Game.EnemyService)
local PlayerService = require(ServerStorage.Server.Services.Shared.PlayerService)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Controller = {}

function Controller.CreateContext(p)
	p.lifetime = 5
	p.spawnRate = 0.5
	p.animTime = 2.63
end

function Controller.OnUse(p)
	local context = p.Context

	return TypedPromise.new(function(callback, _, _)
		local entity = PlayerService.GetEntityFromPlayer(p.Executor)

		TimescaleUtilities.Wait(1)

		for _ = 0, context.lifetime, context.spawnRate do
			EnemyService.CreateEnemy("Normal", "1", entity, nil, nil, nil, nil, {})

			TimescaleUtilities.Wait(context.spawnRate)
		end

		callback()
	end)
end

return Controller