local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent

local homeButton = Elements.HomeButton

return function(data)
	local clone = homeButton:Clone()

	return Hydrate(clone)({
		Size = data.Size,
		Position = data.Position,
		AnchorPoint = data.AnchorPoint,
		[Children] = {
			Hydrate(clone.Icon)({
				Visible = data.Icon ~= nil,
				Image = data.Icon
			}),
			Hydrate(clone.Detector)({ [OnEvent("Activated")] = data.Clicked }),
			Hydrate(clone.Title)({
				ZIndex = 2,
				Text = data.Text or ""
			})
		}
	})
end