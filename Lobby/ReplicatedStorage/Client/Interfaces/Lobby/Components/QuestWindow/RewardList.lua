local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local RewardItem = require(script.Parent.RewardItem)

local createElement = React.createElement

return function(props)
	local previewScale = props.PreviewScale or props.IsMobile and 1.15 or nil
	local v = {
		GridLayout = createElement("UIGridLayout", {
			CellPadding = props.CellPadding or UDim2.new(0.005, 0, 0.0936, 0),
			CellSize = props.CellSize or UDim2.new(0.2452, 0, 1.4473, 0),
			FillDirection = Enum.FillDirection.Horizontal,
			FillDirectionMaxCells = props.FillDirectionMaxCells or 0,
			HorizontalAlignment = props.HorizontalAlignment or Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}, {
			AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		})
	}

	for k, reward in props.Rewards or {} do
		local formatted = `RewardSlot_{k}`
		local v2 = {
			LayoutOrder = k,
			PreviewScale = previewScale,
			Reward = reward,
			ShowQuantity = props.ShowQuantity,
			TooltipKey = 0
		}
		local tooltipKey

		if props.TooltipKeyPrefix then
			tooltipKey = `{props.TooltipKeyPrefix}_{k}`
		end

		v2.TooltipKey = tooltipKey
		v[formatted] = createElement(RewardItem, v2)
	end

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = props.Size or UDim2.new(0.3101, 0, 0.6684, 0),
		ZIndex = props.ZIndex
	}, v)
end