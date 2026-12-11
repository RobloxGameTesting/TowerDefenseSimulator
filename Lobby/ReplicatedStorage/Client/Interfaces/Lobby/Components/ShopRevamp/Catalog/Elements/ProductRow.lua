local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)

local Constants = require(script.Parent.Parent.Constants)
local Container = require(script.Parent.Container)

return function(p)
	return Container(Constants.CONTENT_WIDTH_SCALE, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, Constants.PRODUCT_ROW_GAP)
		}),
		Products = React.createElement(React.Fragment, nil, p)
	})
end