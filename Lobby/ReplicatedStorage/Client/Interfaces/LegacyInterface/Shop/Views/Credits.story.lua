local Shared = game.ReplicatedStorage.Shared

local Fusion = require(Shared.UI.Fusion)
local ScreenQuery = require(Shared.UI.Components.ScreenQuery)
local value = Fusion.Value

local Credits = require(script.Parent.Credits)

return function(parent)
	local credits = Credits({
		Visible = value(true),
		IsMobile = ScreenQuery.IsMobile:get(false)
	})

	credits.Parent = parent
	return function()
		credits:destroy()
	end
end