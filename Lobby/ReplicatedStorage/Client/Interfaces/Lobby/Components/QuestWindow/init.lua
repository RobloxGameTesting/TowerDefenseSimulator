local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionButton = require(ReplicatedStorage.Client.Interfaces.Components.ActionButton)
local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local Inventory = ReplicatedStorage.Client.Interfaces.Universal.Components.Inventory
local MissionList = require(script.MissionList)
local Navigation = require(Inventory.Navigation)
local NavButton = require(Inventory.NavButton)
local Objectives = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Objectives)
local QuestList = require(script.QuestList)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.StudioElements)

local createElement = React.createElement
local useState = React.useState
local Event = React.Event
local scaledStroke = StudioElements.scaledStroke
local textStroke = StudioElements.textStroke

local function noop() end

local function statusOverlay(props)
	local v = {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 40
	}

	local v2 = {
		InputBlocker = createElement("TextButton", {
			Active = true,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Selectable = false,
			Size = UDim2.fromScale(1, 1),
			Text = "",
			ZIndex = 40
		}),
		Panel = 0
	}

	local v3 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(45, 45, 45),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.53),
		Size = UDim2.fromScale(0.58, 0.28),
		ZIndex = 41
	}

	local v4 = {
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
		Stroke = scaledStroke({
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 0.012,
			Transparency = 0.35
		}),
		Message = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, props.OnAction and 0.38 or 0.5),
			Size = UDim2.fromScale(0.86, props.OnAction and 0.42 or 0.62),
			Text = props.Message,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextWrapped = true,
			ZIndex = 42
		}, {
			Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0), Transparency = 0.35 }),
			TextSizeConstraint = createElement("UITextSizeConstraint", {
				MaxTextSize = 22,
				MinTextSize = 10
			})
		}),
		Action = 0
	}
	local action

	if props.OnAction then
		action = createElement(ActionButton, {
			Label = props.ActionLabel or "Retry",
			OnActivated = props.OnAction,
			Position = UDim2.fromScale(0.5, 0.76),
			Size = UDim2.fromScale(0.42, 0.25),
			Variant = "primary",
			ZIndex = 42
		})
	end

	v4.Action = action
	v2.Panel = createElement("Frame", v3, v4)
	return createElement("Frame", v, v2)
end

local v = {
	{ icon = "rbxassetid://78615667890896", title = "Quests" },
	{ icon = "rbxassetid://92104766216829", title = "Missions" }
}

local function findTrackedRecords(state)
	local trackedRecords = {}

	if not state then
		return trackedRecords
	end

	local trackedQuestIdSet = ClientAdapter.getTrackedQuestIdSet(state)

	for _, group in state.groups do
		for _, v2 in group do
			if trackedQuestIdSet[v2.id] then
				table.insert(trackedRecords, v2)
			end
		end
	end

	table.sort(trackedRecords, function(a, b): boolean
		return (a.order or 0) < (b.order or 0)
	end)

	return trackedRecords
end

local function toTrackedObjective(item)
	if not item then
		return nil
	end

	local progress = ClientAdapter.getProgress(item)

	local v2 = {
		Title = item.quest.name,
		GoalDescription = ClientAdapter.isComplete(item) and "Claim your reward in the lobby!" or progress.description,
		GoalDescriptionTextSize = 18,
		Progress = progress.summaryProgress,
		ObjectiveColor = 0,
		LayoutOrder = 0
	}
	local objectiveColor

	if item.group == "weekly" then
		objectiveColor = Color3.fromRGB(255, 128, 130)
	end

	v2.ObjectiveColor = objectiveColor
	v2.LayoutOrder = item.group == "weekly" and 100 or nil
	return v2
end

local function header(props)
	local title = props.Title

	local v2 = {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(56, 56, 56),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(1.015, 0, 0.1072, 0),
		Visible = props.Visible,
		ZIndex = 4
	}

	local children = {
		DropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "http://www.roblox.com/asset/?id=9239716855",
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -2
		}),
		Background = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(56, 56, 56),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1.0228, 0, 1.0433, 0),
			ZIndex = -1
		}, {
			Stroke = scaledStroke({
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 0.012,
				Transparency = 0.4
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
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0.1887, 0) }),
			Gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
				}),
				Rotation = 90
			})
		}),
		Icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = props.Icon,
			Position = UDim2.new(0.0491, 0, 0.2777, 0),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.new(0.1019, 0, 1.3977, 0),
			ZIndex = 2
		}),
		Title = 0,
		Leave = 0,
		FilterToggleButton = 0
	}

	local v3 = {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new(
			"rbxasset://fonts/families/GothamSSm.json",
			Enum.FontWeight.ExtraBold,
			Enum.FontStyle.Normal
		),
		Position = 0,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextScaled = 0,
		TextSize = 0,
		TextWrapped = true,
		TextXAlignment = 0
	}
	local position

	if title == "Quests" then
		position = UDim2.new(0.0916, 0, 0.4468, 0)
	else
		position = UDim2.new(0.1001, 0, 0.5009, 0)
	end

	v3.Position = position
	local size

	if title == "Quests" then
		size = UDim2.new(0.2396, 0, 0.8122, 0)
	else
		size = UDim2.new(0.5577, 0, 0.7677, 0)
	end

	v3.Size = size

	v3.Text = title
	v3.TextColor3 = Color3.fromRGB(255, 255, 255)
	v3.TextScaled = title == "Quests"
	v3.TextSize = title == "Quests" and 48 or 40

	v3.TextXAlignment = Enum.TextXAlignment.Left
	children.Title = createElement("TextLabel", v3, {
		Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0) })
	})

	children.Leave = createElement(IconButton, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Clicked = props.OnClose,
		Color = Color3.fromRGB(255, 45, 70),
		LayoutOrder = 6,
		Position = UDim2.new(0.97, 0, 0.5009, 0),
		Size = UDim2.new(0.0473, 0, 0.7677, 0),
		ZIndex = 2
	}, {
		AspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = 1,
			AspectType = Enum.AspectType.ScaleWithParentSize
		})
	})
	local filterToggleButton

	if title ~= "Quests" then
		filterToggleButton = createElement("TextButton", {
			AnchorPoint = Vector2.new(0, 0.5),
			AutoButtonColor = true,
			BackgroundColor3 = Color3.fromRGB(21, 21, 21),
			BorderSizePixel = 0,
			Position = UDim2.new(0.7989, 0, 0.5, 0),
			Size = UDim2.new(0.1332, 0, 0.5315, 0),
			Text = "",
			TextScaled = true,
			TextWrapped = true,
			ZIndex = 1,
			[Event.Activated] = props.OnToggleFilters or noop
		}, {
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Stroke = scaledStroke({ Color = Color3.fromRGB(7, 7, 7), Thickness = 0.02 }),
			FilterIcon = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = "rbxassetid://120083696589185",
				Position = UDim2.new(0.1754, 0, 0.5, 0),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.new(0.8, 0, 0.8, 0)
			}, {
				AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
			}),
			FilterLabel = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.new(0.6316, 0, 0.5, 0),
				Size = UDim2.new(0.7092, 0, 0.8385, 0),
				Text = "Filters",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextWrapped = true
			}, {
				Stroke = textStroke({
					Color = Color3.fromRGB(0, 0, 0),
					Thickness = 0.04,
					Transparency = 0.35
				}),
				TextSizeConstraint = createElement("UITextSizeConstraint", {
					MaxTextSize = 20,
					MinTextSize = 9
				})
			})
		})
	end

	children.FilterToggleButton = filterToggleButton
	return createElement("Frame", v2, children)
end

local function navigationRail(props)
	local currentTab = props.CurrentTab
	local isMobile = props.IsMobile == true
	local children = {}

	for k, v2 in v do
		children[`{v2.title}Button`] = createElement(NavButton, {
			buttonSize = isMobile and 1.75 or nil,
			icon = v2.icon,
			title = v2.title,
			layoutOrder = k,
			enabled = v2.title == currentTab,
			onClick = function()
				if v2.title ~= currentTab then
					props.SetTab(v2.title)
				end
			end
		})
	end

	children.otherChildren = {
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 0.26 })
	}

	return createElement(Navigation, {
		anchorPoint = Vector2.new(1, 0.5),
		position = UDim2.new(-0.06, 0, 0.5, 0),
		size = UDim2.new(1, 0, 0, isMobile and 175 or 100),
		flipped = true,
		childPadding = UDim.new(0, isMobile and 100 or 25),
		cornerRadius = UDim.new(0.3, 0),
		padding = { top = UDim.new(0, -4), bottom = UDim.new(0, -4) }
	}, children)
end

local function trackedObjectivesPanel(trackedRecords)
	local objectives = {}

	for _, item in trackedRecords do
		local v2 = toTrackedObjective(item)

		if v2 then
			table.insert(objectives, v2)
		end
	end

	if #objectives == 0 then
		return nil
	end

	return createElement(Objectives, {
		AnchorPoint = Vector2.xAxis,
		Objectives = objectives,
		Position = UDim2.new(1, -24, 0.23, 0),
		Scale = 0.72,
		Size = UDim2.fromOffset(300, 0),
		Title = `Tracked Quests ({#objectives})`
	})
end

return function(props)
	local state, setState = useState("Quests")
	local state2, setState2 = useState(false)
	local tab = props.Tab or state
	local setTab = props.SetTab or setState
	local actions = props.Actions
	local state3 = props.State
	local loaded = props.Loaded == true
	local busy = props.PendingAction ~= nil
	local currentTab = tab ~= "Quests" and tab ~= "Missions" and "Quests" or tab

	local function toggleMissionFilters()
		setState2(function(p): boolean
			return not p
		end)
	end

	local function purchaseMission(p: string, p2: string, p3: number)
		if props.OnPurchaseMission then
			props.OnPurchaseMission(p, p2, p3)
		else
			actions.PurchaseMission(p)
		end
	end

	local trackedRecords = findTrackedRecords(state3)

	local v2 = { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = props.Visible }

	local v3 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.new(0.665, 0, 0.651, 0)
	}
	local v4 = {
		Scale = createElement("UIScale", {
			Scale = props.Scale or 1
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
		Stroke = scaledStroke({
			Color = Color3.fromRGB(51, 51, 51),
			Thickness = 0.006,
			Transparency = 0.7
		}),
		AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1.78 }),
		NavigationRail = navigationRail({
			CurrentTab = currentTab,
			IsMobile = props.IsMobile,
			SetTab = setTab
		}),
		QuestHeader = header({
			Icon = "rbxassetid://78615667890896",
			OnClose = props.OnClose or noop,
			Title = "Quests",
			Visible = currentTab == "Quests"
		}),
		MissionHeader = header({
			Icon = "rbxassetid://92104766216829",
			OnClose = props.OnClose or noop,
			OnToggleFilters = toggleMissionFilters,
			Title = "Missions Shop",
			Visible = currentTab == "Missions"
		}),
		QuestList = 0,
		MissionList = 0,
		StatusOverlay = 0,
		BusyLabel = 0
	}
	local questList

	if currentTab == "Quests" and loaded then
		local v5 = {
			Busy = busy,
			IsMobile = props.IsMobile,
			OnClaimQuest = actions.ClaimQuest,
			OnTrackQuest = actions.TrackQuest,
			State = state3,
			TrackedQuestIds = 0,
			TrackedQuestId = 0
		}
		local trackedQuestIds

		if state3 then
			trackedQuestIds = state3.trackedQuestIds or nil
		end

		v5.TrackedQuestIds = trackedQuestIds
		local trackedQuestId

		if state3 then
			trackedQuestId = state3.trackedQuestId or nil
		end

		v5.TrackedQuestId = trackedQuestId
		questList = createElement(QuestList, v5)
	end

	v4.QuestList = questList
	local missionList

	if currentTab == "Missions" and loaded then
		local v5 = {
			Busy = busy,
			OnCancelQuest = actions.CancelQuest,
			OnClaimQuest = actions.ClaimQuest,
			OnPurchaseMission = purchaseMission,
			OnSkipMission = props.OnSkipMission,
			OnStartMission = actions.StartMission,
			OnTrackQuest = actions.TrackQuest,
			FiltersVisible = state2,
			IsMobile = props.IsMobile,
			OnDismissFilters = function()
				setState2(false)
			end,
			State = state3,
			TrackedQuestIds = 0,
			TrackedQuestId = 0
		}
		local trackedQuestIds

		if state3 then
			trackedQuestIds = state3.trackedQuestIds or nil
		end

		v5.TrackedQuestIds = trackedQuestIds
		v5.TrackedQuestId = state3 and state3.trackedQuestId or nil
		missionList = createElement(MissionList, v5)
	end

	v4.MissionList = missionList
	local statusOverlay2

	if props.Error then
		local v5 = {
			ActionLabel = loaded and "Dismiss" or "Retry",
			Message = props.Error,
			OnAction = 0
		}
		local onAction

		if loaded then
			onAction = actions.ClearError
		else
			onAction = actions.RequestState
		end

		v5.OnAction = onAction
		statusOverlay2 = statusOverlay(v5)
	elseif not loaded then
		statusOverlay2 = statusOverlay({ Message = "Loading quests..." })
	end

	v4.StatusOverlay = statusOverlay2
	local busyLabel

	if loaded and busy and not props.Error then
		busyLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.91, 0.055),
			Size = UDim2.fromScale(0.2, 0.05),
			Text = "Updating...",
			TextColor3 = Color3.fromRGB(255, 210, 74),
			TextScaled = true,
			ZIndex = 10
		}, {
			TextSizeConstraint = createElement("UITextSizeConstraint", {
				MaxTextSize = 18,
				MinTextSize = 8
			})
		})
	end

	v4.BusyLabel = busyLabel
	return createElement("Frame", v2, {
		MenuContainer = createElement("Frame", v3, v4),
		Objectives = trackedObjectivesPanel(trackedRecords)
	})
end