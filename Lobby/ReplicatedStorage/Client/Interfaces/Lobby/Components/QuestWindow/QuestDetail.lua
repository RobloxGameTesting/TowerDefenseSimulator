local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionButton = require(ReplicatedStorage.Client.Interfaces.Components.ActionButton)
local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local QuestObjectivesCard = require(script.Parent.QuestObjectivesCard)
local QuestProgressSummary = require(script.Parent.QuestProgressSummary)
local QuestRewardsPanel = require(script.Parent.QuestRewardsPanel)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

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

return function(props)
	local record = props.Record
	local progress = ClientAdapter.getProgress(record)
	local questAction = ClientAdapter.getQuestAction(record, {
		groupName = props.GroupName,
		trackedQuestIds = props.TrackedQuestIds,
		trackedQuestId = props.TrackedQuestId
	})

	local tracked = ClientAdapter.isTracked(record, {
		trackedQuestIds = props.TrackedQuestIds,
		trackedQuestId = props.TrackedQuestId
	})
	local objectiveCompletion, v = getObjectiveCompletion(record) -- inferred equivalent call
	local formatted = `{Comma((math.min(progress.current, progress.amount)))}/{Comma(progress.amount)}`
	local v2

	if questAction == nil then
		v2 = false
	else
		v2 = questAction.kind == "claim"
	end

	local v3 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0.12, 0),
		Size = UDim2.new(1, 0, 0.86, 0)
	}
	local v4 = {
		ObjectivesCard = createElement(QuestObjectivesCard, {
			ActiveObjectiveIndex = progress.currentObjectiveIndex,
			ActionChildren = {
				ReturnButton = createElement(ActionButton, {
					Label = "Return",
					OnActivated = props.OnReturn,
					Position = UDim2.new(0.5, 0, 0.925, 0),
					Size = UDim2.new(0.62, 0, 0.095, 0),
					Variant = "danger"
				})
			},
			ObjectivesLabel = `Objectives ({objectiveCompletion}/{v})`,
			Record = record,
			Title = record.quest.name
		}),
		ProgressSummary = createElement(QuestProgressSummary, {
			Description = progress.description or "",
			IsMobile = props.IsMobile,
			Label = `Current Objective ({progress.currentObjectiveIndex}/{progress.totalObjectives})`,
			Progress = progress.progress,
			Value = `({formatted})`
		}),
		RewardsPanel = createElement(QuestRewardsPanel, {
			IsMobile = props.IsMobile,
			Rewards = record.quest.rewards,
			Title = "Quest Completion Rewards",
			TooltipKeyPrefix = `SelectedQuestReward_{record.id}`
		}),
		TrackButton = createElement(ActionButton, {
			Disabled = props.Busy,
			Label = tracked and "Untrack" or "Track",
			OnActivated = function()
				if props.Busy then
					return
				end

				props.OnTrackQuest(record.id)
			end,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(v2 and 0.66 or 0.75, 0, 0.86, 0),
			Size = UDim2.new(0.16, 0, 0.09, 0),
			Variant = tracked and "danger" or "primary"
		}),
		ClaimButton = 0
	}
	local claimButton

	if v2 then
		claimButton = createElement(ActionButton, {
			Disabled = props.Busy,
			Label = "Claim",
			OnActivated = function()
				if props.Busy then
					return
				end

				props.OnClaimQuest(record.id)
			end,
			Position = UDim2.new(0.84, 0, 0.86, 0),
			Size = UDim2.new(0.16, 0, 0.09, 0),
			Variant = "primary"
		})
	end

	v4.ClaimButton = claimButton
	return createElement("Frame", v3, v4)
end