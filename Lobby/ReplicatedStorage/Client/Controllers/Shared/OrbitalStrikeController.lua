local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Message = require(ReplicatedStorage.Shared.Modules.OrbitalStrike.Message)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local OrbitalStrike = require(ReplicatedStorage.Client.Modules.OrbitalStrike)

local v = {}

NewNetwork.Channel("OrbitalStrike"):onEvent("Play", function(p, p2, p3)
	local decodePlay = Message.decodePlay(p, p2, p3, workspace:GetServerTimeNow())

	if not decodePlay then
		return
	end

	local v2 = v[decodePlay.userId]

	if v2 then
		v2:destroy()
	end

	local v3 = nil
	v3 = OrbitalStrike.new(decodePlay, function()
		if v[decodePlay.userId] == v3 then
			v[decodePlay.userId] = nil
		end
	end)
	v[decodePlay.userId] = v3
end)

return {}