local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local RarityColors = require(ReplicatedStorage.Shared.Modules.RarityColors)

local createElement = React.createElement
local memo = React.memo

local v = {
	[Enum2.TowerCategory.Starter] = Color3.fromRGB(255, 255, 255),
	[Enum2.TowerCategory.Intermediate] = RarityColors[Enum2.Rarity.Uncommon],
	[Enum2.TowerCategory.Advanced] = RarityColors[Enum2.Rarity.Rare],
	[Enum2.TowerCategory.Hardcore] = RarityColors[Enum2.Rarity.Legendary],
	[Enum2.TowerCategory.Evolved] = Color3.fromRGB(0, 208, 212),
	[Enum2.TowerCategory.Exclusive] = RarityColors[Enum2.Rarity.Event],
	[Enum2.TowerCategory.Event] = RarityColors[Enum2.Rarity.Event]
}

local function CatgoryFrame(props)
	local scale = useScale(1, nil, true)

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromScale(1, 0.072749),
			LayoutOrder = props.layOutOrder
		},
		{
			archtype = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				AutomaticSize = Enum2.AutomaticSize.X,
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum2.FontWeight.Bold,
					Enum2.FontStyle.Normal
				),
				LayoutOrder = -1,
				Position = UDim2.fromScale(0.02, 0.5),
				Size = UDim2.fromScale(0, 0.9),
				Text = props.title,
				TextColor3 = props.color or props.catg and v[tostring(props.catg)] or Color3.new(1, 1, 1),
				TextSize = 40,
				TextWrapped = false,
				TextXAlignment = Enum2.TextXAlignment.Left
			}, {
				uIScale = createElement("UIScale", { Scale = scale }),
				iStroke = createElement("UIStroke", { Thickness = 3 }),
				uIFlexItem = createElement("UIFlexItem")
			}),
			iListLayout = createElement("UIListLayout", {
				FillDirection = Enum2.FillDirection.Horizontal,
				HorizontalFlex = Enum2.UIFlexAlignment.Fill,
				Padding = UDim.new(0, 16 * scale),
				SortOrder = Enum2.SortOrder.LayoutOrder,
				VerticalAlignment = Enum2.VerticalAlignment.Center
			}),
			divider = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.45,
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.284, 0.5),
				Size = UDim2.new(1, 0, 0, 2)
			}, {
				uIFlexItem = createElement("UIFlexItem", { FlexMode = Enum2.UIFlexMode.Fill })
			}),
			iAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
				AspectRatio = 14,
				AspectType = Enum2.AspectType.ScaleWithParentSize
			}),
			uIPadding = createElement("UIPadding", {
				PaddingRight = UDim.new(0, 28 * scale)
			})
		}
	)
end

return memo(CatgoryFrame)