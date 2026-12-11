local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local ServerCountStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.ServerCountStore)

local channel = NewNetwork.Channel("ServerCount")
local GameServerController = {
	init = function()
		channel:onEvent("Update", function(p)
			ServerCountStore.updateServerCount(p)
		end)

		local v = channel:invokeServer("GetCount")
		ServerCountStore.updateServerCount(v)
	end
}

task.spawn(GameServerController.init)
return GameServerController