local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(script.Parent.Network)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
return {
	waitForNetworkPredicate = function(p: string, p2: string, callback)
		local channel = Network.Channel(p)
		local v = nil

		local v2 = TypedPromise.new(function(callback2, _)
			local v2 = false
			v = channel:On(p2, function(...)
				if callback(...) then
					v2 = true
				end
			end)

			while not v2 do
				task.wait()
			end

			callback2()
		end)
		v2:finally(function()
			if v then
				v()
			end
		end)
		return v2
	end
}