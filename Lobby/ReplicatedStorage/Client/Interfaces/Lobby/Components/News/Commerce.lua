local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function Commerce(p)
	return createElement(
		"Frame",
		{
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = p.LayoutOrder,
			Size = UDim2.fromScale(1, 0)
		},
		{
			uiList = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			content = createElement(React.Fragment, nil, p.children)
		}
	)
end

return Commerce