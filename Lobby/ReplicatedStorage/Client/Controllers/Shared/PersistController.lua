local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)

local channel = Network.Channel("Persist")
local PersistController = {}

function PersistController.get(p)
	return channel:InvokeServer("get", p)
end

function PersistController.update(p)
	return channel:InvokeServer("update", p)
end

return PersistController