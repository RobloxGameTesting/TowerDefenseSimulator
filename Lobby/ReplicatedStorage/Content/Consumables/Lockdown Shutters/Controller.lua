local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Player = require(ServerStorage.Server.Modules.Player)
local TimerClass = require(ReplicatedStorage.Shared.Modules.TimerClass)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local v = {}
local Controller = {}

function Controller.CreateContext(p)
	p.time = 2
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2)
		local context = p.Context
		local playerByUserId = Players:GetPlayerByUserId(context.playerId)
		local v2 = playerByUserId and Player.GetEntityFromPlayer(playerByUserId)

		if not v2 then
			callback2("Invalid player")
			return
		end

		local team = v2.Team
		local v3 = GameState.HealthPerTeam[team]

		if not v3 then
			callback2(`{team} is an invalid team.`)
		end

		if v[team] then
			local v4 = v[team]
			v4:AddTime(context.time)
			v4.OnFinish:Connect(function()
				callback()
			end)
		else
			local clone = table.clone(v3)

			GameState.SetTeamHealth(team, 9000000000)

			local str = Enum2.Team.ToString(team)

			local v4 = TimerClass.new(`{str}Lockdown`, context.time, nil, nil, true)

			v4.OnFinish:Connect(function()
				v[team] = nil
				v4:Destroy()
				print(`{str} Lockdown over!`)

				GameState.SetTeamHealth(team, clone.Current, clone.Max)

				callback()
			end)

			v[team] = v4
		end
	end)
end

return Controller