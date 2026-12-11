local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent

return function(data)
	local clone = Elements.NavbarButton:Clone()

	return Hydrate(clone)({
		Size = data.Size,
		Position = data.Position,
		AnchorPoint = data.AnchorPoint,
		LayoutOrder = data.LayoutOrder,
		Selectable = true,
		[OnEvent("Activated")] = data.Clicked,
		[Children] = { Hydrate(clone.Content)({
				BackgroundColor3 = data.Color,
				BackgroundTransparency = data.Transparency,
				[Children] = {
					Hydrate(clone.Content.UIStroke)({ Color = data.StrokeColor }),
					Hydrate(clone.Content.Icon)({
						Image = data.Icon,
						Position = data.IconPosition,
						Size = data.IconSize
					}),
					Hydrate(clone.Content.Title)({ Text = data.Text })
				}
			}) }
	})
end