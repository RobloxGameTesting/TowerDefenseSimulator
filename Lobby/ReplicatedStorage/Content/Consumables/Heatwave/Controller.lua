game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Modules.NewTween)
require(ReplicatedStorage.Shared.Modules.Projectile)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local v = 6
local Controller = {}

function Controller.CreateContext(_) end

function Controller.OnUse(p)
	return TypedPromise.new(function(_, callback, _)
		local context = p.Context

		v = context.LifeTime or v

		if not Players:GetPlayerByUserId(context.playerId) then
			callback("Invalid player")
			return
		end

		local heartbeatConnection = nil
		local lastTime = tick()

		TimescaleUtilities.Delay(v, function()
			heartbeatConnection:Disconnect()
		end)

		heartbeatConnection = RunService.Heartbeat:Connect(function()
			if tick() - lastTime >= 1 / GameState.TimeScale then
				lastTime = tick()

				local allNodes = TeamOctrees.getTeamOctree(Enum2.Team.Enemy):GetAllNodes()

				for _, allNode in allNodes do
					local object = allNode:GetObject()

					if object.Type ~= "Towers" then
						object:ApplyDebuff(Enum2.DebuffType.Burn, 6 / GameState.TimeScale, {
							DefenseMelt = 15,
							BurnDamage = 25,
							BurnTickRate = 0.25 / GameState.TimeScale
						})
					end
				end
			end
		end)
	end)
end

return Controller