local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)

return function(p: string, p2: string, callback)
	React.useEffect(function()
		return Network.Channel(p):On(p2, callback)
	end, { p, p2, callback })
end