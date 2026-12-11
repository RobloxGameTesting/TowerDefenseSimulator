local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local EventSpawnerController = {
	init = function()
		NewNetwork.Channel("EventSpawner"):onEvent("EventTeleport", function() end)
	end
}

task.spawn(EventSpawnerController.init)
return EventSpawnerController