local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)

local useMemo = React.useMemo
local useEffect = React.useEffect

return function(p: string, p2: string, callback)
	local v = useMemo(function()
		return NewNetwork.Channel(p)
	end, { p })

	useEffect(function()
		return v:onEvent(p2, callback)
	end, { p, p2, callback })
end