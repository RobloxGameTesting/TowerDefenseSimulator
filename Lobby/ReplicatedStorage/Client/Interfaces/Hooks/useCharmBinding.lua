local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local useRef = React.useRef

return function(callback, current, p)
	local v = useRef(current)
	v.current = current

	return ReactCharm.useSignalBinding(function()
		local v2 = callback()
		local current2 = v.current

		if current2 then
			return current2(v2)
		end

		return v2
	end, p or { callback })
end