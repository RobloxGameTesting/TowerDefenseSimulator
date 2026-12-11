local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Round = require(script.Parent.Round)
local New = Fusion.New
local value = Fusion.Value

return function(p)
	p.Scale = Round(p.Scale or value(0), 3)

	return New("UIScale")(p)
end