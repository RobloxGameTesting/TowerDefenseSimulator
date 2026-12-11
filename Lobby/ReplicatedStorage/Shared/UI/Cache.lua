local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = ReplicatedStorage:WaitForChild("Client")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Promise = require(Shared.Modules.Promise)
local Signal = require(Shared.Modules.Signal)

if not RunService:IsRunning() then
	return (setmetatable({}, {
		__index = function(p, p2)
			local v = { Updated = Signal.new() }

			function v.Update(_, ...) end

			function v.Get(_)
				return Promise.resolve(nil)
			end

			rawset(p, p2, v)
			return v
		end,
		__call = function(p, p2)
			return p[p2]
		end
	}))
end

local Cache = require(Client.Modules.Cache)
return Cache