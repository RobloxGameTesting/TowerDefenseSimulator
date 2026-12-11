local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local Computed = Fusion.Computed

local timer = Elements.Timer

return function(data)
	return Hydrate((timer:Clone()))({
		Size = data.Size,
		Position = data.Position,
		AnchorPoint = data.AnchorPoint,
		[Children] = { Hydrate(data.TextLabel)({ Text = data.text }) }
	})
end