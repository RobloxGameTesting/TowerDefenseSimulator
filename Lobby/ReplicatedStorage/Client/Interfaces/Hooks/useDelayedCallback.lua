local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local useBinding = React.useBinding

local useEffect = React.useEffect
local useCallback = React.useCallback

return function(duration: number, callback, options)
	local v, v2 = useBinding(nil)

	local v3 = useCallback(function()
		local value = v:getValue()

		if value then
			task.cancel(value)
		end
	end, {})

	useEffect(function()
		v2(task.delay(duration, callback))

		return v3
	end, { duration, callback, table.unpack(options or {}) })

	return v3
end