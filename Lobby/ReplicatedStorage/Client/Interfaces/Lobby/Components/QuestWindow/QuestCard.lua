local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionButton = require(ReplicatedStorage.Client.Interfaces.Components.ActionButton)
local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local PinButton = require(script.Parent.PinButton)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)
local RewardList = require(script.Parent.RewardList)
local StudioElements = require(script.Parent.StudioElements)
local QuestViewModels = require(script.Parent.QuestViewModels)

local createElement = React.createElement
local Event = React.Event
local scaledStroke = StudioElements.scaledStroke
local textStroke = StudioElements.textStroke

local function progressBar(progress: number)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.9),
		BackgroundColor3 = Color3.fromRGB(44, 44, 44),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.new(0.4752, 0, 0.9016, 0),
		Size = UDim2.new(0.8025, 0, 0.2232, 0)
	}, {
		Fill = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				Size = UDim2.new(math.clamp(progress, 0, 1), 0, 1, 0)
			},
			{
				Gradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 124, 0)),
						ColorSequenceKeypoint.new(0.3633, Color3.fromRGB(255, 165, 11)),
						ColorSequenceKeypoint.new(0.7422, Color3.fromRGB(255, 207, 22)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
					})
				}),
				Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 100) })
			}
		),
		Stroke = scaledStroke({
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 0.015,
			Transparency = 1
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 100) })
	})
end

local function textSizeConstraint(maxTextSize: number, value: number?) -- 3 equivalent calls inferred from this helper
	return createElement("UITextSizeConstraint", {
		MaxTextSize = maxTextSize,
		MinTextSize = value or 8
	})
end

return function(props)
	local record = props.Record
	local progress = ClientAdapter.getProgress(record)
	local questAction = ClientAdapter.getQuestAction(record, {
		groupName = props.GroupName,
		trackedQuestIds = props.TrackedQuestIds,
		trackedQuestId = props.TrackedQuestId
	})

	local claimable = ClientAdapter.isClaimable(record)
	local height = props.Height
	local isMobile = props.IsMobile == true
	local tracked = ClientAdapter.isTracked(record, {
		trackedQuestIds = props.TrackedQuestIds,
		trackedQuestId = props.TrackedQuestId
	})

	local v = string.len(record.quest.name)
	local v2 = v > 22
	local textSize = v > 34 and 18 or v2 and 20 or 22
	local actionButton

	if questAction and questAction.kind == "claim" then
		actionButton = createElement(ActionButton, {
			Disabled = props.Busy,
			Label = "Claim",
			OnActivated = function()
				props.OnClaimQuest(record.id)
			end,
			Position = UDim2.new(0.48, 0, 0.6, 0),
			Size = UDim2.new(0.2224, 0, 0.4001, 0),
			Variant = "primary",
			ZIndex = 6
		}) or nil
	end

	local function toggleTracking()
		if claimable or props.Busy then
			return
		end

		props.OnTrackQuest(record.id)
	end

	local v3 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = 0
	}
	local udim

	if height then
		udim = UDim2.new(1, 0, 0, height)
	elseif claimable then
		udim = UDim2.new(0.9704, 0, 0.2249, 0)
	else
		udim = UDim2.new(0.9704, 0, 0.6358, 0)
	end

	v3.Size = udim
	local color

	if tracked then
		color = Color3.fromRGB(0, 170, 255)
	else
		color = Color3.fromRGB(255, 255, 255)
	end

	local children = {
		Stroke = scaledStroke({
			Color = color,
			Thickness = tracked and 0.016 or 0.012,
			Transparency = 0
		}, {
			Gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(33, 34, 34)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
				})
			})
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0.1294, 0) }),
		Gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 58, 58)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 18))
			}),
			Rotation = 90
		}),
		AspectRatio = 0,
		SelectHitbox = 0,
		PinButton = 0,
		TextContainer = 0,
		Progression = 0,
		RewardsContainer = 0,
		ActionButton = 0
	}
	local aspectRatio

	if not height then
		aspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = 9.54,
			DominantAxis = Enum.DominantAxis.Width
		})
	end

	children.AspectRatio = aspectRatio

	children.SelectHitbox = createElement("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		ZIndex = 2,
		[Event.Activated] = function()
			props.OnSelected(record.id)
		end
	})
	local pinButton

	if not claimable then
		pinButton = createElement(PinButton, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Disabled = props.Busy,
			IsPinned = tracked,
			OnActivated = toggleTracking,
			Position = UDim2.fromScale(0.964, 0.183),
			Size = UDim2.fromScale(0.025, 0.234),
			ZIndex = 7
		})
	end

	children.PinButton = pinButton

	local v4 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0.01, 0, 0.06, 0),
		Size = UDim2.new(0.3092, 0, 0.6235, 0)
	}

	local v5 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Position = 0,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 0,
		TextWrapped = true,
		TextXAlignment = 0
	}
	local position

	if claimable then
		position = UDim2.new(0, 0, -0.1132, 0)
	else
		position = UDim2.fromScale(0, 0)
	end

	v5.Position = position
	v5.Size = UDim2.new(1, 0, 0.5094, 0)
	v5.Text = record.quest.name
	v5.TextColor3 = Color3.fromRGB(255, 255, 255)

	v5.TextSize = textSize

	v5.TextXAlignment = Enum.TextXAlignment.Left
	local children2 = {
		TitleLabel = createElement("TextLabel", v5, {
			Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0) }),
			TextSizeConstraint = textSizeConstraint(textSize, 10) -- inferred equivalent call
		}),
		Layout = createElement("UIListLayout", {
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		DescriptionLabel = 0
	}
	local v6

	if claimable then
		v6 = Enum.FontWeight.Heavy
	else
		v6 = Enum.FontWeight.Bold
	end

	local v7 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", v6, Enum.FontStyle.Normal),
		Position = 0,
		RichText = true,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 16,
		TextWrapped = true,
		TextXAlignment = 0
	}

	if claimable then
	end

	v7.Position = UDim2.new(0, 0, 0.5677, 0)

	v7.Size = UDim2.new(0.8784, 0, 0.691, 0)
	v7.Text = record.quest.description
	v7.TextColor3 = Color3.fromRGB(255, 255, 255)

	v7.TextXAlignment = Enum.TextXAlignment.Left
	children2.DescriptionLabel = createElement("TextLabel", v7, {
		Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0) }),
		TextSizeConstraint = textSizeConstraint(16) -- inferred equivalent call
	})
	children.TextContainer = createElement("Frame", v4, children2)

	local v8 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = 0,
		Size = 0
	}
	local position2

	if claimable then
		position2 = UDim2.new(0.44, 0, 0.5324, 0)
	else
		position2 = UDim2.new(0.48, 0, 0.5324, 0)
	end

	v8.Position = position2
	local size

	if claimable then
		size = UDim2.fromOffset(242, 48)
	else
		size = UDim2.new(0.3071, 0, 0.5647, 0)
	end

	v8.Size = size
	local progressLabel

	if not claimable then
		progressLabel = createElement("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.new(0.3113, 0, -0.1395, 0),
			Size = UDim2.new(0.376, 0, 0.5625, 0),
			Text = QuestViewModels.getProgressText(record),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 22
		}, {
			Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0), Transparency = 0.25 }),
			TextSizeConstraint = textSizeConstraint(22) -- inferred equivalent call
		})
	end

	local progressBar2

	if not claimable then
		progressBar2 = progressBar(progress.progress)
	end

	children.Progression = createElement("Frame", v8, {
		ProgressLabel = progressLabel,
		ProgressBar = progressBar2
	})

	local v9 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		CellSize = 0,
		IsMobile = 0,
		Position = 0,
		PreviewScale = 0,
		Rewards = 0,
		ShowQuantity = true,
		Size = 0,
		TooltipKeyPrefix = 0,
		ZIndex = 6
	}
	local cellSize

	if isMobile then
		cellSize = UDim2.new(0.2452, 0, 1.65, 0)
	end

	v9.CellSize = cellSize
	v9.IsMobile = isMobile
	local udim2

	if isMobile then
		udim2 = UDim2.new(0.75, 0, 0.5, 0)
	elseif claimable then
		udim2 = UDim2.new(0.83, 0, 0.5107, 0)
	else
		udim2 = UDim2.new(0.765, 0, 0.511, 0)
	end

	v9.Position = udim2

	v9.PreviewScale = isMobile and 1.35 or nil
	v9.Rewards = record.quest.rewards
	local size2

	if isMobile then
		size2 = UDim2.new(0.32, 0, 0.86, 0)
	else
		size2 = UDim2.new(0.3101, 0, 0.6684, 0)
	end

	v9.Size = size2

	v9.TooltipKeyPrefix = `QuestCardReward_{record.id}`
	children.RewardsContainer = createElement(RewardList, v9)

	children.ActionButton = actionButton
	return createElement("Frame", v3, children)
end