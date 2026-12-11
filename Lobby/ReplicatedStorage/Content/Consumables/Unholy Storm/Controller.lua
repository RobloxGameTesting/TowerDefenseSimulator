local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Controller = {}

function Controller.CreateContext(p)
	if not p.Duration then
		p.Duration = 25
	end
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, _, _)
		local duration = p.Context.Duration

		local heartbeatConnection = nil
		local lastTime = tick()

		TimescaleUtilities.Delay(duration, function()
			heartbeatConnection:Disconnect()
			callback()
		end)

		heartbeatConnection = RunService.Heartbeat:Connect(function()
			if tick() - lastTime >= 1 / GameState.TimeScale then
				lastTime = tick()

				local allNodes = TeamOctrees.getTeamOctree(Enum2.Team.Enemy):GetAllNodes()

				for _, allNode in allNodes do
					local object = allNode:GetObject()

					if object.Type == "Towers" then
						continue
					end

					object:ApplyDebuff(Enum2.DebuffType.Burn, 6 / GameState.TimeScale, {
						DefenseMelt = 20,
						BurnDamage = 10,
						BurnTickRate = 0.25 / GameState.TimeScale
					})

					object:ApplyDebuff(Enum2.DebuffType.Poison, 6 / GameState.TimeScale, {
						PoisonDamage = 10,
						PoisonTickRate = 0.25 / GameState.TimeScale,
						Slowness = 25
					})
				end
			end
		end)
	end)
end

return Controller