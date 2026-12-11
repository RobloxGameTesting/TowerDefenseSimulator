local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

return {
	connectToReducedFrequency = function(value: number, callback)
		local v = type(value) == "number" and value > 0 and value < 1e999
		assert(v, "frequency must be a finite positive number")

		local v2 = 1 / value
		local v3 = 0
		local total = 0

		return RunService.Heartbeat:Connect(function(dt)
			v3 += dt

			if GameState.GameStarted then
				total += dt * GameState.TimeScale
			end

			if v3 < v2 then
				return
			end

			v3 %= v2

			local v4 = total
			total = 0

			if v4 > 0 then
				callback(v4)
			end
		end)
	end
}