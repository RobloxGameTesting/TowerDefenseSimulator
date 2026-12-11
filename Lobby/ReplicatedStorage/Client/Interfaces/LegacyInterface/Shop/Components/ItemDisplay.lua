local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local New = Fusion.New
local Children = Fusion.Children

SharedComponents = script.Parent.Parent.Parent.Components
local Panel2 = require(SharedComponents.Panel)
Panel = Panel2
local PanelHeader2 = require(SharedComponents.PanelHeader)
PanelHeader = PanelHeader2

return function(props)
	return Panel({
		Size = props.Size or UDim2.fromScale(0.443, 0.743),
		Position = props.Position or UDim2.fromScale(1, 0.254),
		AnchorPoint = props.AnchorPoint or Vector2.new(1, 0),
		ZIndex = 1,
		[Children] = {
			PanelHeader({
				Size = UDim2.fromScale(1.03, 0.107),
				Position = UDim2.fromScale(0.5, -0.089),
				AnchorPoint = Vector2.new(0.5, 0),
				ZIndex = 2,
				TextScaled = true,
				Text = "Featured Items"
			}),
			New("Frame")({
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.51),
				Size = UDim2.fromScale(0.944, 0.944),
				AnchorPoint = Vector2.new(0.5, 0.5),
				[Children] = {
					New("UIGridLayout")({
						CellPadding = UDim2.new(),
						CellSize = UDim2.fromScale(0.5, 0.5),
						SortOrder = Enum.SortOrder.LayoutOrder
					}),
					props[Children]
				}
			})
		}
	})
end