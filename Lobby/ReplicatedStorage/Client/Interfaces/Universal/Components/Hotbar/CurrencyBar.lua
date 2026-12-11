local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CurrencyItem = require(script.Parent.CurrencyItem)
local React = require(ReplicatedStorage.Shared.UI.React)

local Fragment = React.Fragment
local createElement = React.createElement

local function CurrencyBar(p)
	local children = {
		layout = createElement("UIListLayout", {
			Padding = UDim.new(0, 20),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		scale = p.isMobile and createElement("UIScale", { Scale = 0.7 }) or nil
	}

	for _, item in p.items do
		children[item.key] = createElement(CurrencyItem, item)
	end

	return createElement(Fragment, nil, children)
end

return CurrencyBar