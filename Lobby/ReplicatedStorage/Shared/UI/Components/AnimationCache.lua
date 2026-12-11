local RunService = game:GetService("RunService")
local isServer = RunService:IsServer()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Promise

if isServer then
	Promise = require(ServerStorage.Server.Modules.Session.DataStore2.Promise)
else
	Promise = require(ReplicatedStorage.Shared.Modules.Promise)
end

local function waitForAnimation(p)
	return Promise(function(callback, _)
		while not (p.Length > 0) do
			task.wait()
		end

		callback()
	end)
end

return function(_) end