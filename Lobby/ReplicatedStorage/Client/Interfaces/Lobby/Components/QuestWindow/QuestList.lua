local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local QuestCard = require(script.Parent.QuestCard)
local QuestDetail = require(script.Parent.QuestDetail)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.Parent.StudioElements)
local QuestViewModels = require(script.Parent.QuestViewModels)
local useCountdown = require(ReplicatedStorage.Client.Interfaces.Hooks.useCountdown)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState
local scaledStroke = StudioElements.scaledStroke
local textStroke = StudioElements.textStroke

local function textSizeConstraint(maxTextSize: number, value: number?) -- 3 equivalent calls inferred from this helper
	return createElement("UITextSizeConstraint", {
		MaxTextSize = maxTextSize,
		MinTextSize = value or 8
	})
end

local v = {
	daily = "rbxassetid://77379119157860",
	seasonal = "rbxassetid://128460064413219",
	weekly = "rbxassetid://86361624497791"
}

local v2 = { "daily", "weekly" }
local v3 = { "daily", "weekly" }
local v4 = { missions = true }

local function getQuestGroupNames(p)
	local groups = p and p.groups or nil
	local v5 = {}
	local v6 = {}

	for _, v7 in v2 do
		v5[v7] = true
	end

	if groups then
		for k in groups do
			if not v4[k] then
				v5[k] = true
			end
		end
	end

	local questGroupNames = {}

	for _, v7 in v3 do
		if not v5[v7] then
			continue
		end

		table.insert(questGroupNames, v7)
		v5[v7] = nil
	end

	for k in v5 do
		table.insert(v6, k)
	end

	table.sort(v6)

	for _, v7 in v6 do
		table.insert(questGroupNames, v7)
	end

	return questGroupNames
end

local function RefreshTimerLabel(p)
	local v5 = useCountdown(p.Expires)
	local text = not p.Expires and "Refreshes in --:--:--" or v5:map(function(p2)
		return `Refreshes in {QuestViewModels.formatSecondsLeft(p2)}`
	end)

	return createElement("TextLabel", {
		BackgroundTransparency = 1,
		BorderSizePixel = 1,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = UDim2.new(0.137, 0, 0.1494, 0),
		Size = UDim2.new(0.8456, 0, 0.6372, 0),
		Text = text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 20,
		TextWrapped = true
	}, {
		Stroke = textStroke({
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 0.04,
			Transparency = 0.35
		}),
		TextSizeConstraint = textSizeConstraint(20) -- inferred equivalent call
	})
end

local function sectionDivider(props)
	local groupName = props.GroupName

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = props.LayoutOrder,
			Size = UDim2.new(1, 0, 0, 48)
		},
		{
			Title = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.new(0.0707, 0, 0.5, 0),
				Size = UDim2.new(0.4355, 0, 0.7, 0),
				Text = string.upper(QuestViewModels.getSectionTitle(groupName)),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left
			}, {
				Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0), Transparency = 0.5 }),
				TextSizeConstraint = textSizeConstraint(26, 10) -- inferred equivalent call
			}),
			DividerIcon = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = v[groupName] or "rbxassetid://77379119157860",
				Position = UDim2.new(0.028, 0, 0.5, 0),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.new(0.0559, 0, 1, 0)
			}, {
				AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
			}),
			Timer = createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.4,
				BorderSizePixel = 1,
				Position = UDim2.new(0.9704, 0, 0.5, 0),
				Size = UDim2.new(0.292, 0, 0.75, 0)
			}, {
				TimerIcon = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://82991540492128",
					Position = UDim2.new(0.08, 0, 0.5, 0),
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.new(0.0875, 0, 0.6907, 0),
					ZIndex = 2
				}),
				TimerLabel = createElement(RefreshTimerLabel, { Expires = props.Expires }),
				Stroke = scaledStroke({
					Color = Color3.fromRGB(255, 255, 255),
					Thickness = 0.018,
					Transparency = 0.8
				})
			})
		}
	)
end

local function getQuestCardHeight(state: Vector2, flag: boolean, isMobile: boolean) -- 1 equivalent call inferred from this helper
	local v5 = math.max(state.X, 0) * 1 / (isMobile and 6.8 or 9.54)

	local v6 = state.Y * (isMobile and 0.36 or flag and 0.2249 or 0.6358)

	if not (v6 <= 0) then
		return (math.max(math.min(v5, v6), 1))
	end

	if v5 > 0 then
		return v5
	end

	return if isMobile then 88 else 72
end

local function addRowHeight(total: number, p: number, p2: number)
	if p > 0 then
		total += 12
	end

	return total + p2, p + 1
end

local function findQuestRecord(state, state2: string?)
	if not (state and state2) then
		return nil, nil
	end

	for _, v5 in getQuestGroupNames(state) do
		for _, v6 in ClientAdapter.getGroup(state, v5) do
			if v6.id == state2 or v6.quest.id == state2 then
				return v6, v5
			end
		end
	end

	return nil, nil
end

return function(props)
	local state, setState = useState(nil)
	local state2, setState2 = useState(Vector2.zero)
	local isMobile = props.IsMobile == true
	local canvasSize, v5 = useBinding(UDim2.new())
	local v6 = useRef(0)
	local v7 = 0
	local questRecord, groupName = findQuestRecord(props.State, state)

	local function updateCanvasSize(current: number?) -- 2 equivalent calls inferred from this helper
		if current then
			v6.current = current
		end

		v5(UDim2.new(0, 0, 0, (math.max(v6.current or 0, v7))))
	end

	local children = {
		ListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			[React.Change.AbsoluteContentSize] = function(p)
				updateCanvasSize(math.ceil(p.AbsoluteContentSize.Y + 24)) -- inferred equivalent call
			end
		}),
		Padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 0),
			PaddingLeft = UDim.new(0, 20),
			PaddingRight = UDim.new(0, 20),
			PaddingTop = UDim.new(0, 24)
		})
	}

	useEffect(function()
		if state and not questRecord then
			setState(nil)
		end
	end, { state, questRecord })
	local total = 0
	local count = 0
	local layoutOrder = 1

	for _, groupName2 in getQuestGroupNames(props.State) do
		local group = ClientAdapter.getGroup(props.State, groupName2)
		local expires

		if group[1] then
			expires = group[1].expires
		end

		if count > 0 then
			total += 12
		end

		total += 48
		count += 1

		children[`{groupName2}Divider`] = sectionDivider({
			Expires = expires,
			GroupName = groupName2,
			LayoutOrder = layoutOrder
		})

		layoutOrder += 1

		if #group == 0 then
			if count > 0 then
				total += 12
			end

			total += 70
			count += 1

			children[`{groupName2}Empty`] = createElement("TextLabel", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0.9,
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				LayoutOrder = layoutOrder,
				Size = UDim2.new(0.9704, 0, 0, 70),
				Text = "No quests are available right now.",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true
			}, {
				Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				TextSizeConstraint = textSizeConstraint(20) -- inferred equivalent call
			})

			layoutOrder += 1
		end

		for _, record in group do
			local questCardHeight = getQuestCardHeight(state2, ClientAdapter.isClaimable(record), isMobile) -- inferred equivalent call

			if count > 0 then
				total += 12
			end

			total += questCardHeight
			count += 1

			children[`{groupName2}_{record.id}`] = createElement(QuestCard, {
				Busy = props.Busy,
				GroupName = groupName2,
				Height = questCardHeight,
				IsMobile = isMobile,
				LayoutOrder = layoutOrder,
				OnClaimQuest = props.OnClaimQuest,
				OnSelected = setState,
				OnTrackQuest = props.OnTrackQuest,
				Record = record,
				TrackedQuestIds = props.TrackedQuestIds,
				TrackedQuestId = props.TrackedQuestId
			})

			layoutOrder += 1
		end
	end

	if count > 0 then
		if count > 0 then
			total += 12
		end

		total += 12
		local _ = count + 1

		children.BottomSpacer = createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, 12)
		})
	end

	v7 = math.ceil(total + 24)

	useEffect(function()
		updateCanvasSize() -- inferred equivalent call
	end, { v7 })

	if questRecord and groupName then
		return createElement(QuestDetail, {
			Busy = props.Busy,
			GroupName = groupName,
			IsMobile = isMobile,
			OnClaimQuest = props.OnClaimQuest,
			OnReturn = function()
				setState(nil)
			end,
			OnTrackQuest = props.OnTrackQuest,
			Record = questRecord,
			TrackedQuestIds = props.TrackedQuestIds,
			TrackedQuestId = props.TrackedQuestId
		})
	end

	return createElement("ScrollingFrame", {
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		BottomImage = "",
		CanvasSize = canvasSize,
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		Position = UDim2.new(0.5, 0, 0.12, 0),
		Selectable = true,
		SelectionGroup = true,
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarImageTransparency = 0.15,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = true,
		Size = UDim2.new(0.96, 0, 0.86, 0),
		TopImage = "",
		[React.Change.AbsoluteSize] = function(p)
			local absoluteSize = p.AbsoluteSize

			if absoluteSize ~= state2 then
				setState2(absoluteSize)
			end
		end
	}, children)
end