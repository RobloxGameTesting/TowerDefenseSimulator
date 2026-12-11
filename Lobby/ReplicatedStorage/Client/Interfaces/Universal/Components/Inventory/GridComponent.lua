local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect

return (memo(function(props)
	local v = useScale(0.9, nil, true, nil, false, true)
	local v2 = not useMediaQuery("medium")

	return createElement(
		"Frame",
		{
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			LayoutOrder = props.layoutOrder
		},
		{
			UIPadding = createElement("UIPadding", {
				PaddingBottom = (props.bottomPadding and v2 or props.forceBottomPadding) and UDim.new(0, (props.bottomPaddingAdd or 350) * v) or UDim.new(0, 10 * v),
				PaddingTop = UDim.new(0, 10 * v)
			}),
			UIGridLayout = createElement("UIGridLayout", {
				CellPadding = props.CellPadding and props.CellPadding(v * (props.scaleMult or 1)) or UDim2.fromOffset(5 * v, 20 * v),
				CellSize = props.CellSize and props.CellSize(v * (props.scaleMult or 1)) or UDim2.fromOffset(
					175 * (props.scaleMult or 1) * v,
					200 * (props.scaleMult or 1) * v
				),
				HorizontalAlignment = props.HorizontalAlignment or Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			items = createElement(React.Fragment, nil, props.children)
		}
	)
end))