local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local Objectives = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Objectives)
local PlayerListStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.PlayerListStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local useQuestState = require(ReplicatedStorage.Client.Interfaces.Hooks.useQuestState)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useView = require(ReplicatedStorage.Client.Interfaces.Hooks.useView)

local createElement = React.createElement
local useState = React.useState

local v = FFlagController.get("quests.active", false)

local v2 = {
	Inventory = true,
	Shop = true,
	Settings = true,
	Achievements = true,
	Quests = true,
	Crate = true,
	XmasQuests = true,
	ChallengeMaps = true,
	PromptMatchmaking = true
}

local function getTrackedQuestObjectives(state)
	local trackedQuestObjectives = {}

	if not state then
		return trackedQuestObjectives
	end

	local trackedQuestIdSet = ClientAdapter.getTrackedQuestIdSet(state)

	for k, group in state.groups do
		for _, v3 in group do
			if not (trackedQuestIdSet[v3.id] and v3.started) then
				continue
			end

			local progress = ClientAdapter.getProgress(v3)

			local v4 = {
				Title = v3.quest.name,
				GoalDescription = ClientAdapter.isComplete(v3) and "Claim your reward in the lobby!" or progress.description,
				GoalDescriptionTextSize = 18,
				Progress = progress.summaryProgress,
				ObjectiveColor = 0,
				LayoutOrder = 0
			}
			local objectiveColor

			if k == "weekly" then
				objectiveColor = Color3.fromRGB(255, 128, 130)
			end

			v4.ObjectiveColor = objectiveColor

			v4.LayoutOrder = k == "weekly" and 100 or nil
			table.insert(trackedQuestObjectives, v4)
		end
	end

	return trackedQuestObjectives
end

return function(_)
	local v3 = useMediaQuery("large")

	local state, setState = useState(false)
	useReactBindings(function(p)
		if v2[p] then
			setState(not v2[p])
		else
			setState(true)
		end
	end, { (useView(true)) }, {})

	local v4 = useGameStateValue("GameMode") == "Sandbox"
	local v5 = useQuestState(v(), true)

	local v6 = useCharmSelector(PlayerListStore.getState, function(p)
		return if v() then p.visible else false
	end)

	local scale = useScale(1.5)

	local v7 = useCharmSelector(PlayerListStore.getState, function(p)
		return p.contentSize
	end)

	local v8 = useCharmSelector(PlayerListStore.getState, function(p)
		return p.absolutePosition
	end)

	local v9 = useCharmSelector(PlayerListStore.getState, function(p)
		return p.absoluteSize
	end)

	local trackedQuestObjectives = getTrackedQuestObjectives(v5.State)

	local state2, setState2 = useState(Vector2.zero)

	if #trackedQuestObjectives == 0 or not state or not v() or v4 then
		return nil
	end

	local v10

	if v6 and v3 then
		v10 = v8.Y + v7.Y + 16
	else
		v10 = v8.Y
	end

	local v11 = -32

	local anchorPoint = Vector2.xAxis
	local v12

	if v10 < v9.Y * 0.5 + state2.Y or not v3 then
		v10 = -GuiService:GetGuiInset().Y

		anchorPoint = Vector2.new(1, 0.5)

		if v3 then
			v12 = 0.5
		else
			anchorPoint = Vector2.xAxis
			v11 = 0
			v12 = 0
			v10 = 16
		end
	else
		v12 = 0
	end

	return createElement(Objectives, {
		Position = UDim2.new(1, v11, v12, v10),
		Size = UDim2.fromOffset(300, 0),
		AnchorPoint = anchorPoint,
		Objectives = trackedQuestObjectives,
		Scale = scale,
		SetWindowSize = setState2
	})
end