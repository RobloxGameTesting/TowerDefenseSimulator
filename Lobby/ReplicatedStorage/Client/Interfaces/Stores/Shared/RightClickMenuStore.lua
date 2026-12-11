local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local v = { Enabled = false, Values = {}, Position = UDim2.fromOffset(0, 0) }

local signal, v2 = Charm.signal(v)

return {
	["getState"] = signal,
	update = function(data)
		local v3 = signal()
		local v4 = {
			Enabled = data.Enabled,
			Values = data.Values or v3.Values,
			Position = data.Position or v3.Position
		}

		if v3.Enabled == v4.Enabled and v3.Values == v4.Values and v3.Position == v4.Position then
			return
		end

		v2(v4)
	end
}