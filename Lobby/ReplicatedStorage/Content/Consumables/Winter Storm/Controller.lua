local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EnemyService = require(ServerStorage.Server.Services.Game.EnemyService)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local function applyDebuff(_)
	return function() end
end

local Controller = {}

function Controller.CreateContext(p)
	p.effectDuration = 20
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, _, callback2)
		local _context = p.Context
		local steppedConnection = nil

		local v = {}

		local v2 = 20
		local total = 0

		callback2(function()
			if steppedConnection.Connected then
				steppedConnection:Disconnect()
			end

			for _, v3 in v do
				v3()
			end

			table.clear(v)
		end)

		steppedConnection = RunService.Stepped:Connect(function(_, dt: number)
			local v3 = dt * GameState.TimeScale

			v2 -= v3
			total += v3

			if v2 <= 0 then
				steppedConnection:Disconnect()

				for _, v4 in v do
					v4()
				end

				callback()
			end

			for _, v4 in EnemyService.GetEnemies() do
				if not v[v4] then
					v[v4] = function() end
				end
			end

			if total > 0.5 then
				for k in v do
					k:Damage(1, Enum2.DamageType.Energy)
				end

				total = 0
			end
		end)
	end)
end

return Controller