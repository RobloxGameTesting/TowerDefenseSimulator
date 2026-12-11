local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement

local function HotbarFrameHolder(props)
	local v = useScale(1.2, nil, true)

	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		LayoutOrder = 123,
		Position = props.position or UDim2.fromScale(0.5, 1.5),
		Size = props.size or UDim2.fromScale(1, 0.5)
	}, {
		children = React.createElement(React.Fragment, nil, props.children),
		uILayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10 * v)
		})
	})
end

return React.memo(HotbarFrameHolder)