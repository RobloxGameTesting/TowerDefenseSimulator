local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local value = Fusion.Value

local Gamepasses = require(script.Parent.Gamepasses)

return function(parent)
	local gamepasses = Gamepasses({ Visible = value(true) })

	gamepasses.Parent = parent
	return function()
		gamepasses:destroy()
	end
end