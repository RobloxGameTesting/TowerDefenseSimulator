local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionButton = require(ReplicatedStorage.Client.Interfaces.Components.ActionButton)
local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local MissionCard = require(script.Parent.MissionCard)
local MissionFilterPanel = require(script.Parent.MissionFilterPanel)
local QuestObjectivesCard = require(script.Parent.QuestObjectivesCard)
local QuestProgressSummary = require(script.Parent.QuestProgressSummary)
local QuestRewardsPanel = require(script.Parent.QuestRewardsPanel)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.Parent.StudioElements)

local createElement = React.createElement
local Event = React.Event
local useBinding = React.useBinding
local useEffect = React.useEffect
local useState = React.useState
local textStroke = StudioElements.textStroke

local function getObjectiveCompletion(record) -- 1 equivalent call inferred from this helper
	local v = #record.quest.objectives
	local count = 0

	for _, objective in record.quest.objectives do
		if objective.current >= objective.amount then
			count += 1
		end
	end

	return count, (math.max(v, 1))
end

local function getCompactProgressText(record) -- 1 equivalent call inferred from this helper
	local progress = ClientAdapter.getProgress(record)
	return `{Comma((math.min(progress.current, progress.amount)))}/{Comma(progress.amount)}`
end

local function getSelectedRecord(missionRecords, availableMissions, state: string?)
	if not state then
		return nil, false
	end

	for _, item in missionRecords do
		if item.id == state or item.quest.id == state then
			return item, false
		end
	end

	for _, item in availableMissions do
		if item.id == state or item.quest.id == state then
			return item, true
		end
	end

	return nil, false
end

local function addFilterLabel(p, value)
	if type(value) == "string" and value ~= "" then
		p[value] = true
	elseif type(value) == "table" then
		for _, item in value do
			addFilterLabel(p, item)
		end
	end
end

local function addTowerLikeLabels(p, items)
	if type(items) ~= "table" then
		return
	end

	for k, item in items do
		if type(k) ~= "string" then
			continue
		end

		local v = string.lower(k)

		if not (string.find(v, "tower", 1, true) or string.find(v, "troop", 1, true)) then
			continue
		end

		addFilterLabel(p, item)
	end
end

local function getRecordFilterLabels(p)
	local v = {}
	local recordFilterLabels = {}

	for _, reward in p.quest.rewards do
		if reward.tower then
			addFilterLabel(v, reward.tower)
		end
	end

	for _, objective in p.quest.objectives do
		addTowerLikeLabels(v, objective.filter)
	end

	addTowerLikeLabels(v, p.quest.metadata)
	addTowerLikeLabels(v, p.quest.templateVariables)

	for k in v do
		table.insert(recordFilterLabels, k)
	end

	table.sort(recordFilterLabels)
	return recordFilterLabels
end

local function getFilterOptions(missionRecords, availableMissions)
	local set = {}
	local filterOptions = {}

	for _, v in { missionRecords, availableMissions } do
		for _, v2 in v do
			for _, v3 in getRecordFilterLabels(v2) do
				set[v3] = true
			end
		end
	end

	for k in set do
		table.insert(filterOptions, k)
	end

	table.sort(filterOptions)
	return filterOptions
end

local function hasActiveFilters(items): boolean -- 3 equivalent calls inferred from this helper
	for _, item in items do
		if item then
			return true
		end
	end

	return false
end

local function recordMatchesFilters(item, items): boolean -- 1 equivalent call inferred from this helper
	if not hasActiveFilters(items) then -- inferred equivalent call
		return true
	end

	for _, v in getRecordFilterLabels(item) do
		if items[v] then
			return true
		end
	end

	return false
end

local function filterMissionRecords(items, state)
	if not hasActiveFilters(state) then -- inferred equivalent call
		return items
	end

	local result = {}

	for _, item in items do
		local v
		v = recordMatchesFilters(item, state) -- inferred equivalent call

		if v then
			table.insert(result, item)
		end
	end

	return result
end

local function selectedMissionView(props)
	local record = props.Record
	local isAvailableMission = props.IsAvailableMission
	local onStartMission = props.OnStartMission
	local onClaimQuest = props.OnClaimQuest
	local onPurchaseMission = props.OnPurchaseMission
	local onSkipMission = props.OnSkipMission
	local onReturn = props.OnReturn
	local isMobile = props.IsMobile
	local progress = ClientAdapter.getProgress(record)
	local questAction = ClientAdapter.getQuestAction(record, {
		groupName = "missions",
		isAvailableMission = isAvailableMission
	})

	local kind = questAction and questAction.kind or nil
	local objectiveCompletion, v = getObjectiveCompletion(record) -- inferred equivalent call
	local v2 = not isAvailableMission

	if v2 then
		if kind == "cancelMission" and record.productId ~= nil then
			v2 = progress.currentObjectiveIndex < progress.totalObjectives
		else
			v2 = false
		end
	end

	local v3 = kind == "purchaseMission" or (kind == "startMission" or v2)
	local text = v2 and "Want to skip to the rewards?"
		or isAvailableMission and "Want to begin this mission?"
		or "Start this mission?"

	local function purchase() -- 1 equivalent call inferred from this helper
		if props.Busy then
			return
		end

		onPurchaseMission(record.id, record.quest.name, record.price or 0)
	end

	local function skipToRewards()
		if props.Busy then
			return
		end

		if onSkipMission and record.productId then
			onSkipMission(record.id, record.productId, record.quest.name)
		end
	end

	local function primaryAction()
		if props.Busy then
			return
		end

		if kind == "claim" then
			onClaimQuest(record.id)
		elseif kind == "startMission" then
			onStartMission(record.id)
		elseif kind == "purchaseMission" then
			purchase() -- inferred equivalent call
		end
	end

	local children = {}

	if isAvailableMission or kind == "cancelMission" then
		children.ReturnButton = createElement(ActionButton, {
			Label = "Return",
			OnActivated = onReturn,
			Position = UDim2.new(0.5, 0, 0.925, 0),
			Size = UDim2.new(0.62, 0, 0.095, 0),
			Variant = "danger"
		})
	elseif kind == "claim" then
		children.ClaimButton = createElement(ActionButton, {
			Disabled = props.Busy,
			Label = "Claim",
			OnActivated = primaryAction,
			Position = UDim2.new(0.5, 0, 0.925, 0),
			Size = UDim2.new(0.62, 0, 0.095, 0),
			Variant = "primary"
		})
	end

	local v4 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0.12, 0),
		Size = UDim2.new(1, 0, 0.86, 0)
	}
	local children2 = {
		MissionCard = createElement(QuestObjectivesCard, {
			ActiveObjectiveIndex = progress.currentObjectiveIndex,
			ActionChildren = children,
			ObjectivesLabel = `Objective ({objectiveCompletion}/{v})`,
			Record = record,
			Title = record.quest.name
		}),
		ProgressSummary = createElement(QuestProgressSummary, {
			Description = progress.description or "",
			IsMobile = isMobile,
			Label = `Current Objective ({progress.currentObjectiveIndex}/{progress.totalObjectives})`,
			Progress = progress.progress,
			Value = `({getCompactProgressText(record)})`
		}),
		RewardsPanel = createElement(QuestRewardsPanel, {
			IsMobile = isMobile,
			Rewards = record.quest.rewards,
			Title = "Mission Completion Rewards",
			TooltipKeyPrefix = `SelectedMissionReward_{record.id}`
		}),
		PurchasePromptLabel = 0,
		PurchaseButton = 0
	} -- inferred equivalent call
	local purchasePromptLabel

	if v3 then
		purchasePromptLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(0.645, 0, 0.86, 0),
			Size = UDim2.new(0.22, 0, 0.11, 0),
			Text = text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 20,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center
		}, {
			Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0), Transparency = 0.35 }),
			TextSizeConstraint = createElement("UITextSizeConstraint", {
				MaxTextSize = 20,
				MinTextSize = isMobile and 8 or 10
			})
		})
	end

	children2.PurchasePromptLabel = purchasePromptLabel
	local purchaseButton

	if v2 then
		purchaseButton = createElement(ActionButton, {
			Disabled = props.Busy,
			Label = "0",
			LayoutOrder = 0,
			OnActivated = skipToRewards,
			Position = UDim2.new(0.84, 0, 0.86, 0),
			ProductId = record.productId,
			Size = UDim2.new(0.16, 0, 0.09, 0),
			Variant = "purchase"
		})
	elseif kind == "purchaseMission" then
		purchaseButton = createElement(ActionButton, {
			Disabled = props.Busy,
			Label = Comma(record.price or 0),
			LayoutOrder = 0,
			OnActivated = primaryAction,
			Position = UDim2.new(0.84, 0, 0.86, 0),
			Size = UDim2.new(0.16, 0, 0.09, 0),
			Variant = "purchase"
		})
	elseif kind == "startMission" then
		purchaseButton = createElement(ActionButton, {
			Disabled = props.Busy,
			Label = "Start",
			LayoutOrder = 0,
			OnActivated = primaryAction,
			Position = UDim2.new(0.84, 0, 0.86, 0),
			Size = UDim2.new(0.16, 0, 0.09, 0),
			Variant = "primary"
		})
	end

	children2.PurchaseButton = purchaseButton
	return createElement("Frame", v4, children2)
end

local v = { adidas = "Adidas", evergreen = "Evergreen" }

local v2 = { evergreen = 1, adidas = 2 }

local v3 = { [3594835461] = true, [3594835623] = true, [3594835830] = true }

local function hasText(value, p: string): boolean -- 1 equivalent call inferred from this helper
	return type(value) == "string" and string.find(string.lower(value), p, 1, true) ~= nil
end

local function valueContainsAdidas(items, value: number?): boolean
	local v4 = value or 0

	if v4 > 4 then
		return false
	end

	if hasText(items, "adidas") then -- inferred equivalent call
		return true
	end

	if type(items) ~= "table" then
		return false
	end

	for k, item in items do
		if valueContainsAdidas(k, v4 + 1) or valueContainsAdidas(item, v4 + 1) then
			return true
		end
	end

	return false
end

local function normalizeMissionSection(value: string)
	local v4 = string.lower(value)
	local v5 = string.gsub(v4, "%s+", "_")

	if string.find(v5, "adidas", 1, true) then
		return "adidas"
	end

	if v5 == "missions" or v5 == "mission" or v5 == "permanent" then
		return "evergreen"
	end

	return v5
end

local function getExplicitMissionSection(data)
	local metadata = data.quest.metadata or {}

	for _, v4 in {
		"missionSection",
		"missionCategory",
		"missionGroup",
		"section",
		"event",
		"eventName",
		"campaign"
	} do
		local v5 = metadata[v4]

		if type(v5) == "string" and v5 ~= "" then
			return normalizeMissionSection(v5)
		end
	end

	return nil
end

local function getMissionSectionKey(data)
	local explicitMissionSection = getExplicitMissionSection(data)

	if explicitMissionSection then
		return explicitMissionSection
	end

	if
		valueContainsAdidas(data.id)
		or valueContainsAdidas(data.source)
		or v3[data.productId or 0] == true
		or valueContainsAdidas(data.quest.name)
		or valueContainsAdidas(data.quest.tags)
		or valueContainsAdidas(data.quest.metadata)
	then
		return "adidas"
	end

	for _, objective in data.quest.objectives do
		if
			valueContainsAdidas(objective.type)
			or valueContainsAdidas(objective.description)
			or valueContainsAdidas(objective.filter)
		then
			return "adidas"
		end
	end

	return "evergreen"
end

local function getMissionSectionTitle(value: string)
	local v4 = v[value]

	if v4 then
		return v4
	end

	local v5 = string.gsub(value, "_", " ")
	return (string.gsub(v5, "(%a)([%w_']*)", function(value2, value3)
		return string.upper(value2) .. string.lower(value3)
	end))
end

local function missionSectionHeader(p)
	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = p.LayoutOrder,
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
				Position = UDim2.new(0.025, 0, 0.5, 0),
				Size = UDim2.new(0.52, 0, 0.72, 0),
				Text = string.upper(p.Title),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left
			}, {
				Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0), Transparency = 0.5 })
			})
		}
	)
end

local function getMissionGridHeight(p: number, p2: number, missionGridColumns: number) -- 1 equivalent call inferred from this helper
	if p <= 0 then
		return 70
	end

	local v4 = math.ceil(p / missionGridColumns)
	return v4 * p2 + math.max(v4 - 1, 0) * 14
end

local function getMissionGridColumns(isMobile: boolean?): number -- 1 equivalent call inferred from this helper
	return if isMobile then 3 else 4
end

local function MissionGrid(props)
	local currentMissions = props.CurrentMissions
	local availableMissions = props.AvailableMissions
	local selectedQuestId = props.SelectedQuestId
	local setSelectedQuestId = props.SetSelectedQuestId
	local windowProps = props.WindowProps
	local isFiltered = props.IsFiltered
	local isMobile = props.IsMobile == true
	local missionGridColumns = getMissionGridColumns(isMobile) -- inferred equivalent call
	local v4 = 1 / missionGridColumns
	local state, setState = useState(Vector2.zero)
	local canvasSize, v5 = useBinding(UDim2.new())
	local v6 = not (state.X > 0) and 260 or math.max(math.floor(((state.X - 40) * v4 - 16) / 0.7), 1)

	local v7 = {}
	local v8 = {}
	local count = 0

	local function getSection(value: string)
		local v9 = v7[value]

		if v9 then
			return v9
		end

		local title = v[value]

		if not title then
			local v10 = string.gsub(value, "_", " ")
			title = string.gsub(v10, "(%a)([%w_']*)", function(value2, value3)
				return string.upper(value2) .. string.lower(value3)
			end)
		end

		local v10 = { Key = value, Title = title, Records = {} }

		v7[value] = v10
		table.insert(v8, v10)
		return v10
	end

	local function addRecord(record, isAvailableMission: boolean?, locked: boolean?, requiredText: string?)
		local missionSectionKey = getMissionSectionKey(record)
		table.insert(getSection(missionSectionKey).Records, {
			Record = record,
			IsAvailableMission = isAvailableMission,
			Locked = locked,
			RequiredText = requiredText
		})

		count += 1
	end

	for _, currentMission in currentMissions do
		table.insert(getSection(getMissionSectionKey(currentMission)).Records, {
			Record = currentMission,
			IsAvailableMission = false,
			Locked = false,
			RequiredText = nil
		})

		count += 1
	end

	for _, availableMission in availableMissions do
		local missionLockText = ClientAdapter.getMissionLockText(availableMission)
		local locked = missionLockText ~= nil
		table.insert(getSection(getMissionSectionKey(availableMission)).Records, {
			Record = availableMission,
			IsAvailableMission = true,
			Locked = locked,
			RequiredText = missionLockText
		})

		count += 1
	end

	local record3 = currentMissions[1] or availableMissions[1]

	while not isFiltered and record3 and count < missionGridColumns do
		table.insert(getSection(getMissionSectionKey(record3)).Records, {
			Record = record3,
			IsAvailableMission = true,
			Locked = true,
			RequiredText = "More missions coming soon"
		})

		count += 1
	end

	table.sort(v8, function(a, b): boolean
		local v9 = v2[a.Key] or 100
		local v10 = v2[b.Key] or 100

		if v9 == v10 then
			return a.Title < b.Title
		end

		return v9 < v10
	end)

	local children = {
		ListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 18),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		Padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 0),
			PaddingLeft = UDim.new(0, 20),
			PaddingRight = UDim.new(0, 20),
			PaddingTop = UDim.new(0, 20)
		})
	}

	local total = 56
	local layoutOrder = 1

	if #v8 == 0 then
		total += 70
		children.Empty = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.9,
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			LayoutOrder = 1,
			Size = UDim2.new(0.9704, 0, 0, 70),
			Text = isFiltered and "No missions match the selected filters." or "No missions are available right now.",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true
		}, {
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) })
		})
	else
		for _, v9 in v8 do
			local records = v9.Records
			local missionGridHeight = getMissionGridHeight(#records, v6, missionGridColumns) -- inferred equivalent call

			local v10 = missionGridHeight + 56

			local children2 = {
				GridLayout = createElement("UIGridLayout", {
					CellPadding = UDim2.fromOffset(16, 14),
					CellSize = UDim2.new(v4, -16, 0, v6),
					FillDirection = Enum.FillDirection.Horizontal,
					FillDirectionMaxCells = missionGridColumns,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top
				})
			}

			local v11 = {
				Layout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top
				}),
				Header = missionSectionHeader({ LayoutOrder = 1, Title = v9.Title }),
				Grid = createElement(
					"Frame",
					{
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, missionGridHeight)
					},
					children2
				)
			}

			for k, record in records do
				local record2 = record.Record
				children2[`Mission_{record2.id}_{k}`] = createElement(MissionCard, {
					Busy = windowProps.Busy,
					CompletedOverlay = ClientAdapter.isComplete(record2) and not ClientAdapter.isClaimable(record2),
					IsAvailableMission = record.IsAvailableMission,
					IsMobile = isMobile,
					LayoutOrder = k,
					Locked = record.Locked,
					OnCancelQuest = windowProps.OnCancelQuest,
					OnClaimQuest = windowProps.OnClaimQuest,
					OnPurchaseMission = windowProps.OnPurchaseMission,
					OnSelected = setSelectedQuestId,
					OnStartMission = windowProps.OnStartMission,
					OnTrackQuest = windowProps.OnTrackQuest,
					Record = record2,
					RequiredText = record.RequiredText,
					Selected = selectedQuestId == record2.id,
					TrackedQuestIds = windowProps.TrackedQuestIds,
					TrackedQuestId = windowProps.TrackedQuestId
				})
			end

			children[`Section_{v9.Key}`] = createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = layoutOrder,
					Size = UDim2.new(1, 0, 0, v10)
				},
				v11
			)

			total += v10

			if layoutOrder < #v8 then
				total += 18
			end

			layoutOrder += 1
		end
	end

	useEffect(function()
		v5(UDim2.fromOffset(0, (math.ceil(total))))
	end, { total })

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
		Position = UDim2.new(0.5, 0, 0.13, 0),
		Selectable = true,
		SelectionGroup = true,
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarImageTransparency = 0.15,
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = true,
		Size = UDim2.new(0.96, 0, 0.85, 0),
		TopImage = "",
		[React.Change.AbsoluteSize] = function(p)
			local absoluteSize = p.AbsoluteSize

			if absoluteSize ~= state then
				setState(absoluteSize)
			end
		end
	}, children)
end

return function(props)
	local state, setState = useState(nil)
	local state2, setState2 = useState({})
	local isMobile = props.IsMobile == true
	local missionRecords = ClientAdapter.getMissionRecords(props.State)
	local availableMissions = ClientAdapter.getAvailableMissions(props.State)
	local filterOptions = getFilterOptions(missionRecords, availableMissions)
	local currentMissions = filterMissionRecords(missionRecords, state2)
	local availableMissions2 = filterMissionRecords(availableMissions, state2)
	local activeFilters = hasActiveFilters(state2) -- inferred equivalent call
	local selectedRecord, isAvailableMission = getSelectedRecord(missionRecords, availableMissions, state)

	local function toggleFilter(p: string)
		setState2(function(p2)
			local clone = table.clone(p2)

			if clone[p] then
				clone[p] = nil
				return clone
			end

			clone[p] = true

			return clone
		end)

		setState(nil)
	end

	local content

	if selectedRecord then
		content = selectedMissionView({
			Busy = props.Busy,
			IsAvailableMission = isAvailableMission,
			IsMobile = isMobile,
			OnClaimQuest = props.OnClaimQuest,
			OnPurchaseMission = props.OnPurchaseMission,
			OnReturn = function()
				setState(nil)
			end,
			OnSkipMission = props.OnSkipMission,
			OnStartMission = props.OnStartMission,
			Record = selectedRecord
		})
	else
		content = createElement(MissionGrid, {
			AvailableMissions = availableMissions2,
			CurrentMissions = currentMissions,
			IsFiltered = activeFilters,
			IsMobile = isMobile,
			SelectedQuestId = state,
			SetSelectedQuestId = setState,
			WindowProps = props
		})
	end

	local v4 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5
	}
	local dismissFilters

	if props.FiltersVisible == true then
		dismissFilters = createElement("TextButton", {
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Text = "",
			ZIndex = 18,
			[Event.Activated] = props.OnDismissFilters
		})
	end

	return createElement("Frame", v4, {
		Content = content,
		DismissFilters = dismissFilters,
		FilterPanel = createElement(MissionFilterPanel, {
			ActiveFilters = state2,
			Options = filterOptions,
			Visible = props.FiltersVisible == true,
			OnToggleFilter = toggleFilter
		})
	})
end