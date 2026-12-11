local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local channel = NewNetwork.Channel("Backfill")

channel:onEvent("status", function(_) end)
return {
	backfill = function(_)
		channel:invokeServer("backfill")
	end
}