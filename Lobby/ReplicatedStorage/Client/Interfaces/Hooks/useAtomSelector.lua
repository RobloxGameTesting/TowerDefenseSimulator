local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Packages.Charm)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

return function(callback, callback2)
	local function withSelector()
		local v = callback()

		if callback2 then
			return (callback2(v))
		end

		return v
	end

	return ReactCharm.useSignalState(withSelector, { callback, callback2 })
end