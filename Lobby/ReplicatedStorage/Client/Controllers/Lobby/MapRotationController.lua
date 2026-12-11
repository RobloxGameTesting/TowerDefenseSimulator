local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Maps")

local signal, v = Charm.signal(nil)
local thread = nil

local MapRotationController = {
	["getRotation"] = signal,
	updateMaps = function()
		local v2 = channel:InvokeServer("Request")

		if not v2 then
			return
		end

		v(v2)
	end
}

local function scheduleNextRefresh(p)
	if thread then
		task.cancel(thread)
		thread = nil
	end

	if not p then
		return
	end

	local currentTime = p.currentTime
	local endTime = p.endTime

	if not endTime or not currentTime or endTime.UnixTimestamp <= currentTime.UnixTimestamp then
		return
	end

	local v2 = endTime.UnixTimestamp - currentTime.UnixTimestamp
	thread = task.delay(v2, function()
		thread = nil
		MapRotationController.updateMaps()
	end)
end

Charm.listen(signal, scheduleNextRefresh)

task.spawn(function()
	MapRotationController.updateMaps()
end)

return MapRotationController