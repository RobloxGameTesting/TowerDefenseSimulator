local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local isServer = RunService:IsServer()

local total = 0
local time = GameState.Replicator.State.ServerTime

local function getTime()
	return time
end

if not isServer then
	GameState.Replicator:GetStateChangedSignal("ServerTime"):Connect(function(p: number)
		time = p
	end)
end

RunService.Heartbeat:Connect(function(dt: number)
	if not GameState.GameStarted then
		return
	end

	time += dt * GameState.TimeScale
	GameState.ServerTime = time

	if isServer then
		total += dt

		if total >= 0.5 then
			GameState.Replicator:Set("ServerTime", time)
			total = 0
		end
	end
end)

return { getTime = getTime }