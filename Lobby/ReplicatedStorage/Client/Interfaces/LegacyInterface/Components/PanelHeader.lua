local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Elements = require(script.Parent.Elements)
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children

local panelHeader = Elements.PanelHeader

return function(props)
	local clone = panelHeader:Clone()
	return Hydrate(clone)({
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		[Children] = {
			Hydrate(clone.Title)({
				Text = props.Text,
				TextScaled = props.TextScaled,
				Position = props.TextPosition,
				AnchorPoint = props.TextAnchorPoint
			}),
			Hydrate(clone.Owned)({
				Text = props.Owned,
				Visible = props.Owned ~= nil
			}),
			props[Children]
		}
	})
end