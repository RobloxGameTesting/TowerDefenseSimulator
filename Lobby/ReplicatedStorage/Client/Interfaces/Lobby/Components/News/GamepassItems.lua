local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GamepassButton = require(script.Parent.GamepassButton)
local Items = require(script.Parent.Items)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local memo = React.memo
local useBinding = React.useBinding

local function GamepassItems(props)
	local v = useBinding(0)
	local transparency = props.Transparency or v
	local v2 = math.max(1, (math.floor(props.maxItemsPerRow or 2)))
	local fillDirectionMaxCells = math.max(1, (math.min(#props.Offers, v2)))
	local children = {}

	for k, offer in props.Offers do
		children[offer.name] = createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = k
		}, {
			layout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 12),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			preview = createElement(Items, {
				LayoutOrder = 1,
				Transparency = transparency,
				Items = {
					{
						Type = "tower",
						Name = offer.name,
						Skin = "Default",
						Details = offer.details,
						Size = UDim2.fromOffset(160, 160)
					}
				}
			}),
			buttonHolder = createElement(
				"Frame",
				{ BackgroundTransparency = 1, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 63) },
				{
					button = createElement(GamepassButton, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.8, 1),
						gamepassId = offer.gamepassId
					})
				}
			)
		})
	end

	local v3 = math.ceil(#props.Offers / fillDirectionMaxCells)
	local v4 = v3 * 255 + math.max(0, v3 - 1) * 12

	return createElement(
		"Frame",
		{
			AutomaticSize = Enum.AutomaticSize.None,
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
			Size = UDim2.new(1, 0, 0, v4)
		},
		{
			grid = createElement("UIGridLayout", {
				CellPadding = UDim2.fromOffset(12, 12),
				CellSize = UDim2.new(
					1 / fillDirectionMaxCells,
					-((fillDirectionMaxCells - 1) * 12) / fillDirectionMaxCells,
					0,
					255
				),
				FillDirection = Enum.FillDirection.Horizontal,
				FillDirectionMaxCells = fillDirectionMaxCells,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}),
			offers = createElement(React.Fragment, nil, children)
		}
	)
end

return memo(GamepassItems)