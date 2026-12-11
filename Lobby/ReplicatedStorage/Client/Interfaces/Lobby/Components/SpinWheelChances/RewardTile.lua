local ReplicatedStorage = game:GetService("ReplicatedStorage")

local module = require("../../Utility/SpinWheelChances/Constants")
local React = require(ReplicatedStorage.Shared.UI.React)
local SharedDailyRewards = require(ReplicatedStorage.Shared.Modules.SharedDailyRewards)
local module2 = require("../../Utility/SpinWheelChances/SpinWheelRewardData")
local TextMarquee = require(ReplicatedStorage.Client.Interfaces.Universal.Components.TextMarquee)
local module3 = require("../../Utility/SpinWheelChances/Utils")

local createElement = React.createElement

local function RewardTile(props)
	local entry = props.entry
	local shownRewardKeys = props.shownRewardKeys
	local layoutOrder = props.layoutOrder
	local itemDisplayBasisPoints = props.itemDisplayBasisPoints
	local v = SharedDailyRewards.CrateItemRarityColors[entry.rarity] or Color3.fromRGB(255, 255, 255)
	local isRewardCurrent = module3.IsRewardCurrent(entry, shownRewardKeys)
	local text

	if isRewardCurrent then
		text = module2.FormatChance(itemDisplayBasisPoints)
	end

	local v2 = isRewardCurrent and 0 or 0.25
	local v3 = {
		BackgroundColor3 = module.RowBackground,
		BackgroundTransparency = isRewardCurrent and 0 or 0.26,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		Size = UDim2.fromScale(1, 1)
	}
	local v4 = {
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		stroke = createElement("UIStroke", {
			Color = module.RowStroke,
			Thickness = 1,
			Transparency = 0.2
		}),
		rarityStrip = createElement(
			"Frame",
			{
				BackgroundColor3 = v,
				BackgroundTransparency = v2,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 5)
			},
			{
				corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) })
			}
		),
		iconBackground = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(12, 14, 17),
			BackgroundTransparency = isRewardCurrent and 0 or 0.08,
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 0, 14),
			Size = UDim2.fromOffset(48, 48)
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			icon = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = entry.icon,
				ImageTransparency = v2,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(0.78, 0.78)
			})
		}),
		name = createElement(TextMarquee, {
			AnchorPoint = Vector2.new(0.5, 0),
			alwaysMarquee = true,
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			padding = UDim.new(0, 3),
			Position = UDim2.new(0.5, 0, 0, 64),
			Size = UDim2.new(1, -10, 0, 20),
			Text = entry.name,
			TextColor3 = module.HeaderText,
			TextTransparency = v2,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Center
		}),
		rarity = createElement("TextLabel", {
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Position = UDim2.new(0, 5, 0, 82),
			Size = UDim2.new(1, -10, 0, 14),
			Text = entry.rarityName,
			TextColor3 = v,
			TextTransparency = v2,
			TextSize = 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Center
		}),
		chance = 0,
		shade = 0
	}
	local chance

	if text then
		chance = createElement("TextLabel", {
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBlack,
			Position = UDim2.new(0, 5, 0, 96),
			Size = UDim2.new(1, -10, 0, 15),
			Text = text,
			TextColor3 = module.HeaderText,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Center
		})
	end

	v4.chance = chance
	local shade

	if not isRewardCurrent then
		shade = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.58,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 10
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) })
		})
	end

	v4.shade = shade
	return createElement("Frame", v3, v4)
end

return React.memo(RewardTile)