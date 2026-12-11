local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Elements = require(script.Parent.Elements)
local Hydrate = Fusion.Hydrate

local panel = Elements.Panel

return function(p)
	return Hydrate((panel:Clone()))(p)
end