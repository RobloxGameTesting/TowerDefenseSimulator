local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

ReplicatedStorage:WaitForChild("Client")

if RunService:IsRunning() then
	require(ReplicatedStorage.Shared.Modules.Utils.table)
	require(ReplicatedStorage.Shared.Modules.Utils.math)
	local Prompts = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Elements.Prompts)
	return Prompts
else
	local function fn() end
	local object = setmetatable({}, {
		__index = function(_, _)
			return fn
		end,
		__call = function() end
	})

	return (setmetatable({}, {
		__index = function(_, _)
			return object
		end
	}))
end