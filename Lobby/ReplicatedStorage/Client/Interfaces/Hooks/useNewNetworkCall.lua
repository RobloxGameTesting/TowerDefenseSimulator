local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)

local useMemo = React.useMemo
local useCallback = React.useCallback

return function(p: string, flag: boolean?)
	local v = useMemo(function()
		return NewNetwork.Channel(p)
	end, { p })

	return useCallback(function(p2: string, ...)
		if flag then
			return v:invokeServer(p2, ...)
		end

		return v:fireServer(p2, ...)
	end, { p })
end