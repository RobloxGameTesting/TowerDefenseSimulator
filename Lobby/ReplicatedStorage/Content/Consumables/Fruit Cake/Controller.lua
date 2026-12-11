local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local PlayerService = require(ServerStorage.Server.Services.Shared.PlayerService)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Controller = {}

function Controller.CreateContext(p)
	p.Heal = 5
end

function Controller.OnUse(p)
	return TypedPromise.new(function(p2, _, _)
		local context = p.Context

		local player = PlayerService.GetPlayerByUserId(context.playerId)

		if player then
			local team = player.Team

			for _ = 1, 10 do
				TimescaleUtilities.Wait(1)
				GameState.IncrementTeamHealth(team, context.Heal)
			end
		end

		TimescaleUtilities.Delay(10, p2)
	end)
end

return Controller