local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionButton = require(ReplicatedStorage.Client.Interfaces.Components.ActionButton)
local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)
local RewardList = require(script.Parent.RewardList)
local StudioElements = require(script.Parent.StudioElements)

local createElement = React.createElement
local Event = React.Event
local scaledStroke = StudioElements.scaledStroke
local strokedText = StudioElements.strokedText
local textStroke = StudioElements.textStroke

local function progressBar(progress: number)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.9),
		BackgroundColor3 = Color3.fromRGB(29, 29, 29),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.new(0.5, 0, 0.9, 0),
		Size = UDim2.new(0.8025, 0, 0.2395, 0)
	}, {
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 100) }),
		InnerBar = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				Size = UDim2.new(math.clamp(progress, 0, 1), 0, 1, 0)
			},
			{
				Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 100) }),
				Gradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 124, 0)),
						ColorSequenceKeypoint.new(0.3633, Color3.fromRGB(255, 165, 11)),
						ColorSequenceKeypoint.new(0.7422, Color3.fromRGB(255, 207, 22)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
					})
				})
			}
		)
	})
end

local function getObjectiveCompletion(record)
	local v = #record.quest.objectives
	local count = 0

	for _, objective in record.quest.objectives do
		if (objective.current or 0) >= (objective.amount or 0) then
			count += 1
		end
	end

	return count, (math.max(v, 1))
end

local function getCompactProgressText(record) -- 1 equivalent call inferred from this helper
	local progress = ClientAdapter.getProgress(record)
	return `{Comma((math.min(progress.current, progress.amount)))}/{Comma(progress.amount)}`
end

local function coinButton(props)
	local variant = props.Variant or props.ShowCoin == false and "primary" or "purchase"

	local v = {
		Disabled = props.Disabled,
		Label = props.Label,
		LayoutOrder = 5,
		OnActivated = props.OnActivated,
		Position = UDim2.new(0.4592, 0, 0.9495, 0),
		ShowCurrency = props.ShowCoin ~= false,
		Size = UDim2.new(0.4275, 0, 0.126, 0),
		StrokeColor = 0,
		TextSize = 25,
		Variant = 0,
		ZIndex = 1
	}
	local strokeColor

	if variant == "danger" then
		strokeColor = Color3.fromRGB(163, 55, 55)
	else
		strokeColor = Color3.fromRGB(62, 244, 69)
	end

	v.StrokeColor = strokeColor

	v.Variant = variant
	return createElement(ActionButton, v)
end

local function getAction(record, props) -- 1 equivalent call inferred from this helper
	if props.Locked then
		return nil
	end

	return ClientAdapter.getQuestAction(record, {
		groupName = "missions",
		isAvailableMission = props.IsAvailableMission
	})
end

local function getActionLabel(record, action)
	if action then
		if action.kind == "purchaseMission" then
			return Comma(record.price or 0), true
		end

		if action.kind == "startMission" then
			return "Start", false
		end

		if action.kind == "claim" then
			return "Claim", false
		end

		if action.kind ~= "cancelMission" then
			return string.upper(action.label), false
		end

		if (record.price or 0) > 0 then
			return Comma(record.price or 0), true
		end

		return "View", false
	elseif (record.price or 0) > 0 then
		return Comma(record.price or 0), true
	else
		return "View", false
	end
end

local function getRewardLayout(p: number, isMobile: boolean?)
	if isMobile then
		if p <= 2 then
			return {
				cellPadding = UDim2.new(0.04, 0, 0, 0),
				cellSize = UDim2.new(0.42, 0, 0.9, 0),
				maxCells = 2
			}
		end

		if p == 3 then
			return {
				cellPadding = UDim2.new(0.025, 0, 0, 0),
				cellSize = UDim2.new(0.31, 0, 0.9, 0),
				maxCells = 3
			}
		end

		return {
			cellPadding = UDim2.new(0.025, 0, 0.04, 0),
			cellSize = UDim2.new(0.44, 0, 0.48, 0),
			maxCells = 2
		}
	end

	if p <= 2 then
		return {
			cellPadding = UDim2.new(0.0317, 0, 0, 0),
			cellSize = UDim2.new(0.3575, 0, 0.8602, 0),
			maxCells = 2
		}
	end

	if p == 3 then
		return {
			cellPadding = UDim2.new(0.025, 0, 0, 0),
			cellSize = UDim2.new(0.3, 0, 0.8602, 0),
			maxCells = 3
		}
	end

	return {
		cellPadding = UDim2.new(0.005, 0, 0.0936, 0),
		cellSize = UDim2.new(0.2452, 0, 1.4473, 0),
		maxCells = 4
	}
end

local function textSizeConstraint(maxTextSize: number, value: number?) -- 7 equivalent calls inferred from this helper
	return createElement("UITextSizeConstraint", {
		MaxTextSize = maxTextSize,
		MinTextSize = value or 8
	})
end

local function overlay(p)
	local v = p.Kind == "completed"
	local backgroundColor

	if v then
		backgroundColor = Color3.fromRGB(16, 34, 0)
	else
		backgroundColor = Color3.fromRGB(0, 0, 0)
	end

	local v2 = {
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 8
	}

	local v3 = {
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0.0417, 0) }),
		Elementcontainer = 0
	}

	local v4 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.7292, 0, 0.5177, 0),
		ZIndex = 9
	}

	local v5 = {
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 15),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		Icon = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = v and "rbxassetid://15303988233" or "rbxassetid://137052204118126",
			LayoutOrder = 1,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.new(0.5714, 0, 0.5714, 0),
			ZIndex = 10
		}),
		State = 0,
		Required = 0
	}

	local v6 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		LayoutOrder = 2,
		Size = UDim2.new(2.1714, 0, 0.0971, 0),
		Text = v and "Mission Completed" or "Mission Locked",
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 24,
		TextXAlignment = 0,
		ZIndex = 10,
		Children = 0
	}
	local textColor

	if v then
		textColor = Color3.fromRGB(63, 243, 63)
	else
		textColor = Color3.fromRGB(255, 255, 255)
	end

	v6.TextColor3 = textColor

	v6.TextXAlignment = Enum.TextXAlignment.Center

	v6.Children = { TextSizeConstraint = textSizeConstraint(24, 10) } -- inferred equivalent call
	v5.State = strokedText(v6)
	local required

	if not (v or not p.RequiredText) then
		required = strokedText({
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			LayoutOrder = 3,
			Size = UDim2.new(1.76, 0, 0.08, 0),
			Text = p.RequiredText,
			TextColor3 = Color3.fromRGB(248, 86, 46),
			TextScaled = true,
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 10,
			Children = { TextSizeConstraint = textSizeConstraint(20) } -- inferred equivalent call
		})
	end

	v5.Required = required
	v3.Elementcontainer = createElement("Frame", v4, v5)
	return createElement("Frame", v2, v3)
end

return function(props)
	local record = props.Record
	local progress = ClientAdapter.getProgress(record)
	local objectiveCompletion, v = getObjectiveCompletion(record)
	local action = getAction(record, props) -- inferred equivalent call
	local tracked = ClientAdapter.isTracked(record, {
		trackedQuestIds = props.TrackedQuestIds,
		trackedQuestId = props.TrackedQuestId
	})

	local label, showCoin = getActionLabel(record, action)

	local isMobile = props.IsMobile == true
	local rewardLayout = getRewardLayout(#record.quest.rewards, isMobile)

	local v2 = string.len(record.quest.name)
	local v3 = v2 > 14
	local textSize = v2 > 24 and 20 or v3 and 22 or 26
	local variant

	if action and action.kind == "cancelMission" then
		label = tracked and "Untrack" or "Track"
		showCoin = false
		variant = if tracked then "danger" else "primary"
	end

	local completedOverlay = props.CompletedOverlay == true

	local function triggerAction()
		if props.Locked or props.Busy then
			return
		end

		if action and action.kind == "claim" then
			props.OnClaimQuest(record.id)
		elseif action and action.kind == "cancelMission" then
			props.OnTrackQuest(record.id)
		elseif action and action.kind == "startMission" then
			props.OnStartMission(record.id)
		elseif action and action.kind == "purchaseMission" then
			props.OnPurchaseMission(record.id, record.quest.name, record.price or 0)
		else
			props.OnSelected(record.id)
		end
	end

	local v4 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(56, 56, 56),
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -1
	}
	local color

	if props.Selected then
		color = Color3.fromRGB(0, 170, 255)
	else
		color = Color3.fromRGB(255, 255, 255)
	end

	local children = {
		Stroke = scaledStroke({
			Color = color,
			Thickness = props.Selected and 0.018 or 0.012,
			Transparency = props.Selected and 0 or 0.4
		}, {
			Gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.4663, Color3.fromRGB(54, 54, 54)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
				}),
				Rotation = 90
			})
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0.0417, 0) }),
		Gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
			}),
			Rotation = 90
		}),
		AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 0.7 }),
		SelectButton = createElement("TextButton", {
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Text = "",
			ZIndex = 2,
			[Event.Activated] = function()
				if not props.Locked then
					props.OnSelected(record.id)
				end
			end
		}),
		InfoContainer = 0,
		StateOverlay = 0
	}

	local v5 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1.0044, 0, 1, 0),
		ZIndex = 3
	}

	local children2 = {
		Padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0.0444, 0),
			PaddingLeft = UDim.new(0.0333, 0),
			PaddingTop = UDim.new(0.0163, 0)
		}),
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0.0239, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		Title = 0,
		Description = 0,
		Progression = 0,
		RewardContainer = 0,
		ActionButton = 0
	}
	local size

	if v3 then
		size = UDim2.new(0.9483, 0, 0.205, 0)
	else
		size = UDim2.new(0.9483, 0, 0.1543, 0)
	end

	local v6 = {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = 0,
		SortOrder = 0,
		VerticalAlignment = 0
	}
	local padding

	if v3 then
		padding = UDim.new(0.035, 0)
	else
		padding = UDim.new(0.102, 0)
	end

	v6.Padding = padding
	v6.SortOrder = Enum.SortOrder.LayoutOrder
	v6.VerticalAlignment = Enum.VerticalAlignment.Top
	local v7 = {
		Layout = createElement("UIListLayout", v6),
		TitleLabel = 0,
		SubtitleLabel = 0
	}

	local v8 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		LayoutOrder = 1,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 0,
		TextWrapped = true,
		TextXAlignment = 0,
		ZIndex = 4,
		Children = 0
	}
	local size2

	if v3 then
		size2 = UDim2.new(1, 0, 0.62, 0)
	else
		size2 = UDim2.new(1, 0, 0.4649, 0)
	end

	v8.Size = size2

	v8.Text = record.quest.name
	v8.TextColor3 = Color3.fromRGB(255, 255, 255)

	v8.TextSize = textSize

	v8.TextXAlignment = Enum.TextXAlignment.Left

	v8.Children = {
		TextSizeConstraint = textSizeConstraint(textSize, 10) -- inferred equivalent call
	}
	v7.TitleLabel = strokedText(v8)

	local v9 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		LayoutOrder = 2,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 0,
		TextWrapped = true,
		TextXAlignment = 0,
		ZIndex = 4,
		Children = 0
	}
	local size3

	if v3 then
		size3 = UDim2.new(0.7864, 0, 0.24, 0)
	else
		size3 = UDim2.new(0.7864, 0, 0.3265, 0)
	end

	v9.Size = size3

	v9.Text = `Objective ({objectiveCompletion}/{v})`
	v9.TextColor3 = Color3.fromRGB(255, 255, 255)

	v9.TextSize = v3 and 15 or 17

	v9.TextXAlignment = Enum.TextXAlignment.Left

	v9.Children = {
		TextSizeConstraint = textSizeConstraint(v3 and 15 or 17) -- inferred equivalent call
	}
	v7.SubtitleLabel = strokedText(v9)
	children2.Title = createElement(
		"Frame",
		{ BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 0, Size = size },
		v7
	)

	children2.Description = createElement("TextLabel", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		LayoutOrder = 1,
		Size = UDim2.new(0.9526, 0, 0.1606, 0),
		Text = progress.description or record.quest.description,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 20,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4
	}, {
		Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0) }),
		TextSizeConstraint = textSizeConstraint(20) -- inferred equivalent call
	})
	children2.Progression = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Size = UDim2.new(0.9529, 0, 0.141, 0),
		ZIndex = 4
	}, {
		ProgressLabel = createElement("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(0.2811, 0, 0.167, 0),
			Size = UDim2.new(0.6202, 0, 0.2935, 0),
			Text = `({getCompactProgressText(record)})`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 22,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 4
		}, {
			Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0) }),
			TextSizeConstraint = textSizeConstraint(22) -- inferred equivalent call
		}),
		ProgressBar = progressBar(progress.progress)
	})

	children2.RewardContainer = createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Size = UDim2.new(0.9526, 0, 0.3349, 0),
		ZIndex = 4
	}, {
		RewardLabel = strokedText({
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.new(0.0452, 0, -0.0076, 0),
			Size = UDim2.new(0.905, 0, 0.1945, 0),
			Text = "Rewards",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 18,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 4,
			Children = { TextSizeConstraint = textSizeConstraint(18) } -- inferred equivalent call
		}),
		Rewards = createElement(RewardList, {
			CellPadding = rewardLayout.cellPadding,
			CellSize = rewardLayout.cellSize,
			FillDirectionMaxCells = rewardLayout.maxCells,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			IsMobile = isMobile,
			Position = UDim2.new(0, 0, 0.1696, 0),
			PreviewScale = isMobile and 1.25 or 1,
			Rewards = record.quest.rewards,
			ShowQuantity = true,
			Size = UDim2.new(1, 0, 0.8747, 0),
			TooltipKeyPrefix = `MissionCardReward_{record.id}_{props.LayoutOrder or 0}`
		})
	})

	children2.ActionButton = coinButton({
		Disabled = props.Locked or props.Busy or completedOverlay,
		Label = label,
		OnActivated = triggerAction,
		ShowCoin = showCoin,
		Variant = variant
	})
	children.InfoContainer = createElement("Frame", v5, children2)
	local stateOverlay

	if props.Locked then
		stateOverlay = overlay({
			Kind = "locked",
			RequiredText = props.RequiredText or "Mission requirements not met"
		})
	elseif completedOverlay then
		stateOverlay = overlay({ Kind = "completed" })
	end

	children.StateOverlay = stateOverlay
	return createElement("Frame", v4, children)
end