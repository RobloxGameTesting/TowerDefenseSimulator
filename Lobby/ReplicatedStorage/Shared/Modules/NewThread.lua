local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
return {
	Run = function(_, p: number, callback)
		return TypedPromise.new(function(callback2, _, callback3)
			local heartbeatConnection = nil

			local function cleanConnection() -- 1 equivalent call inferred from this helper
				if heartbeatConnection then
					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
				end
			end

			callback3(cleanConnection)

			local total = 0
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				total += dt * GameState.TimeScale

				if not (p <= total) then
					callback()
					return
				end

				cleanConnection() -- inferred equivalent call
				callback2()
			end)
		end)
	end
}