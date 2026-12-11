local ReplicatedStorage = game:GetService("ReplicatedStorage")

local module = require("../../Utility/SpinWheelChances/Constants")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local SharedDailyRewards = require(ReplicatedStorage.Shared.Modules.SharedDailyRewards)
local module2 = require("../../Utility/SpinWheelChances/SpinWheelRewardData")

local createElement = React.createElement

local function RarityGroupHeader(props)
	local rarity = props.rarity
	local displayBasisPoints = props.displayBasisPoints
	local layoutOrder = props.layoutOrder
	local str = Enum2.CrateItemRarity.ToString(rarity)
	local formatChance = module2.FormatChance(displayBasisPoints)
	local textColor = SharedDailyRewards.CrateItemRarityColors[rarity] or Color3.fromRGB(255, 255, 255)

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, -6, 0, module.RarityGroupHeaderHeight)
		},
		{
			list = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
				Padding = UDim.new(0, module.RarityGroupHeaderPadding),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			label = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				LayoutOrder = 1,
				Size = UDim2.fromOffset(0, module.RarityGroupHeaderHeight),
				Text = str,
				TextColor3 = textColor,
				TextSize = module.RarityGroupHeaderTextSize,
				TextXAlignment = Enum.TextXAlignment.Left
			}, {
				flex = createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.None }),
				padding = createElement("UIPadding", { PaddingRight = UDim.new(0, 10) })
			}),
			divider = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				LayoutOrder = 2,
				Size = UDim2.fromOffset(0, 1)
			}, {
				flex = createElement("UIFlexItem", {
					FlexMode = Enum.UIFlexMode.Grow,
					ItemLineAlignment = Enum.ItemLineAlignment.Center
				})
			}),
			chance = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBlack,
				LayoutOrder = 3,
				Size = UDim2.fromOffset(0, module.RarityGroupHeaderHeight),
				Text = formatChance,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = module.RarityGroupPercentTextSize,
				TextXAlignment = Enum.TextXAlignment.Right
			}, {
				flex = createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.None }),
				padding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 10) })
			})
		}
	)
end

return React.memo(RarityGroupHeader)