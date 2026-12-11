local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Player = require(ServerStorage.Server.Modules.Player)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Controller = {}

function Controller.CreateContext(p)
	p.healthAmount = 10
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2)
		local context = p.Context
		local playerByUserId = Players:GetPlayerByUserId(context.playerId)
		local v = playerByUserId and Player.GetEntityFromPlayer(playerByUserId)

		if not v then
			callback2("Invalid player")
			return
		end

		local v2

		if v.Team == Enum2.Team.Blue then
			v2 = Enum2.Team.Red
		else
			v2 = Enum2.Team.Blue
		end

		GameState.SetTeamHealth(
			v2,
			math.max(1, GameState.HealthPerTeam[v2].Current - context.healthAmount),
			GameState.HealthPerTeam[v2].Max
		)

		task.wait(0.1)
		callback()
	end)
end

return Controller