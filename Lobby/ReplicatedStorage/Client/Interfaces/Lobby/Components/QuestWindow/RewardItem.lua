local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemPreview = require(ReplicatedStorage.Client.Interfaces.Components.ItemPreview)
local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.Parent.StudioElements)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local QuestViewModels = require(script.Parent.QuestViewModels)

local createElement = React.createElement
local textStroke = StudioElements.textStroke

return function(props)
	local rewardItemProps = QuestViewModels.toRewardItemProps(props.Reward, props.LayoutOrder or 0)
	local rewardName = rewardItemProps.RewardName
	local rewardValue = rewardItemProps.RewardValue
	local v = rewardItemProps.RewardNametag ~= nil

	if
		rewardItemProps.RewardType == "tower"
		or rewardItemProps.RewardType == "crates"
		or rewardItemProps.RewardType == "nametag"
		or rewardItemProps.RewardType == "tag"
		or rewardValue == ""
		or rewardValue == rewardName
	then
		rewardValue = nil
	end

	local tooltipKey = props.TooltipKey
		or `QuestReward_{rewardItemProps.RewardType or "reward"}_{props.LayoutOrder or 0}_{tostring(props.Reward)}`

	local previewScale = props.PreviewScale or 1
	local v2 = 0.9856 * previewScale
	local v3 = math.min(0.94, 0.7296 * previewScale)

	local v4 = {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.999,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(0.3889, 0, 1.5455, 0)
	}

	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(v2, 0, v3, 0)
	}
	local v6 = {
		AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		Background = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 0.999,
			BorderSizePixel = 0,
			Image = "rbxassetid://85205412837336",
			ImageColor3 = Color3.fromRGB(90, 90, 90),
			Position = UDim2.new(0.5, 0, 0.4901, 0),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.new(1.5962, 0, 1.6139, 0)
		}),
		Nametag = 0,
		Icon = 0,
		QuantityLabel = 0
	}
	local nametag

	if v then
		nametag = createElement(ItemPreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			CameraOffset = CFrame.new(0, 3.6, 40),
			Flat = true,
			HidePreviewText = true,
			IgnoreAnimation = true,
			IgnoreShadow = true,
			PauseAnimation = true,
			Position = UDim2.fromScale(0.5, 0.48),
			Preview = {
				Item = rewardItemProps.RewardNametag,
				Position = UDim2.fromScale(0.5, 0.15),
				Size = UDim2.fromScale(1, 0.15),
				Type = "Tags"
			},
			Size = UDim2.fromScale(1, 1)
		})
	end

	v6.Nametag = nametag
	local icon

	if rewardItemProps.RewardIcon and not v then
		icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(163, 162, 165),
			BackgroundTransparency = 0.999,
			BorderSizePixel = 0,
			Image = rewardItemProps.RewardIcon,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.new(0.8678, 0, 0.8678, 0)
		})
	elseif not v then
		icon = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.72, 0.52),
			Text = string.upper((string.sub(rewardItemProps.RewardType or "?", 1, 1))),
			TextColor3 = Color3.fromRGB(245, 245, 245),
			TextScaled = true
		}, {
			TextSizeConstraint = createElement("UITextSizeConstraint", {
				MaxTextSize = 22,
				MinTextSize = 8
			})
		})
	end

	v6.Icon = icon
	local quantityLabel

	if props.ShowQuantity and rewardItemProps.RewardValue ~= "" and not v then
		quantityLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(0.5, 0, 1, 1),
			Size = UDim2.new(1.1, 0, 0.24, 0),
			Text = rewardItemProps.RewardValue,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			ZIndex = 2
		}, {
			Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0), Transparency = 0.35 })
		})
	end

	v6.QuantityLabel = quantityLabel
	local v7 = { Item = createElement("Frame", v5, v6), Tooltip = 0 }
	local tooltip

	if rewardName ~= "" then
		tooltip = createElement(Tooltip, {
			Header = rewardName,
			Name = tooltipKey,
			Subject = rewardValue
		})
	end

	v7.Tooltip = tooltip
	return createElement("Frame", v4, v7)
end