local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local value = Fusion.Value

local Subscriptions = require(script.Parent.Subscriptions)

return function(parent)
	local subscriptions = Subscriptions({ Visible = value(true) })

	subscriptions.Parent = parent
	return function()
		subscriptions:destroy()
	end
end