local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Fusion = require(Shared.UI.Fusion)
local value = Fusion.Value

local Network = require(Shared.UI.Network)
local channel = Network.Channel("Rotation")

local v = {}

return function(p: string)
	if v[p] then
		return v[p]
	end

	local v2 = value({})
	v[p] = v2

	task.spawn(function()
		while true do
			local v3, _ = channel:InvokeServer("Request", p)

			if not v3 then
				break
			end

			v2:set(v3.Data)

			local v4 = v3.Expires.UnixTimestamp - v3.Now.UnixTimestamp
			task.wait(v4)
		end
	end)

	return v2
end