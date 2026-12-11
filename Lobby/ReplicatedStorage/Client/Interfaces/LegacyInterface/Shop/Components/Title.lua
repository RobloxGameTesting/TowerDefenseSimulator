local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Hydrate = Fusion.Hydrate
local OnEvent = Fusion.OnEvent
local Children = Fusion.Children
local New = Fusion.New

local title = Elements.Title

return function(data)
	local clone = title:Clone()

	return Hydrate(clone)({
		Size = data.Size,
		Position = data.Position,
		AnchorPoint = data.AnchorPoint,
		LayoutOrder = data.LayoutOrder,
		Visible = data.Visible,
		[Children] = {
			New("UIListLayout")({
				Padding = UDim.new(0, 5),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			New("UIPadding")({ PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
			Hydrate(clone.TextLabel)({
				Text = data.Text,
				Font = data.Font,
				TextSize = data.TextSize,
				TextScaled = data.TextScaled,
				TextXAlignment = data.TextXAlignment or Enum.TextXAlignment.Left
			}),
			Hydrate(clone.ImageLabel)({ Image = data.Icon, Size = data.IconSize })
		}
	})
end