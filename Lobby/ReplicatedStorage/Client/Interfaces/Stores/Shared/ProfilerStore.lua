local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({})

return {
	["getState"] = signal,
	update = function(p: string, p2)
		local v2 = signal()

		if v2[p] == p2 then
			return
		end

		local clone = table.clone(v2)
		clone[p] = p2
		v(clone)
	end
}