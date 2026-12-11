local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)

local useMemo = React.useMemo
local useCallback = React.useCallback

return function(p: string, flag: boolean?)
	local v = useMemo(function()
		return Network.Channel(p)
	end, { p })

	return (useCallback(function(p2: string, ...)
		if flag then
			return v:InvokeServer(p2, ...)
		end

		return v:FireServer(p2, ...)
	end, { p }))
end