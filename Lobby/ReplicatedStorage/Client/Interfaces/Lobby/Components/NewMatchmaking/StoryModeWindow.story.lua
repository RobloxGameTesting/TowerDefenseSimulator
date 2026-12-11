local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local MatchmakingModel = require(script.Parent.MatchmakingModel)
local MatchmakingStoryFixtures = require(script.Parent.MatchmakingStoryFixtures)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local StoryModeData = require(script.Parent.StoryModeData)
local StoryModeWindow = require(script.Parent.StoryModeWindow)

local createElement = React.createElement
local useState = React.useState

local v = MatchmakingStoryFixtures.withMockStoryRewards(StoryModeData.getSections({
	Chapters = {
		{
			Missions = {
				{ Stars = 2 }
			}
		}
	}
}))

local function getSections(sectionCount: number) -- 1 equivalent call inferred from this helper
	local v2 = math.clamp(math.floor(sectionCount), 0, #v)
	local sections = table.create(v2)

	for i = 1, v2 do
		sections[i] = v[i]
	end

	return sections
end

local function render(p)
	local props = p.props

	local sections = getSections(props.controls.SectionCount) -- inferred equivalent call
	local state, setState = useState(nil)
	local state2, setState2 = useState(nil)

	local storyEntrySelection, v2 = MatchmakingModel.resolveStoryEntrySelection(sections, state, state2)

	local v3 = {
		BackgroundColor3 = MatchmakingStyle.colors.background,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1)
	}
	local size

	if props.controls.Compact then
		size = UDim2.new(1, 0, 0, 560)
	else
		size = UDim2.fromScale(1, 1)
	end

	local v4 = {
		compact = props.controls.Compact,
		isPartyLeader = props.controls.IsPartyLeader,
		maxStars = props.controls.MaxStars,
		onCutsceneActivated = function(p2, p3, callback)
			print(`Play story cutscene {p2}/{p3}`)
			callback()
		end,
		onEntryActivated = function(p2)
			setState2(p2)
		end,
		onPlayActivated = function() end,
		getSuggestedTowerActionColor = function(_)
			return Color3.fromRGB(80, 255, 86)
		end,
		getSuggestedTowerActionText = function(_): string
			return "Purchase"
		end,
		isSuggestedTowerActionDisabled = function(_): boolean
			return false
		end,
		onSectionActivated = function(p2)
			local _, v4 = MatchmakingModel.resolveStoryEntrySelection(sections, p2, nil)

			setState(p2)
			local v5

			if v4 then
				v5 = v4.id
			end

			setState2(v5)
		end,
		onSuggestedTowerView = function(p2)
			print(`View suggested tower {p2}`)
		end,
		revealCycle = props.controls.RevealCycle,
		sections = sections,
		selectedEntryId = 0,
		selectedSectionId = 0
	}
	local selectedEntryId

	if v2 then
		selectedEntryId = v2.id
	end

	v4.selectedEntryId = selectedEntryId
	local selectedSectionId

	if storyEntrySelection then
		selectedSectionId = storyEntrySelection.id
	end

	v4.selectedSectionId = selectedSectionId
	return createElement("Frame", v3, {
		Window = createElement("Frame", { BackgroundTransparency = 1, Size = size }, {
			Content = createElement(StoryModeWindow, v4)
		})
	})
end

local function StoryModeWindowStory(props)
	return createElement(render, { props = props })
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		SectionCount = UILabs.Slider(#v, 0, #v, 1),
		MaxStars = UILabs.Slider(3, 0, 5, 1),
		RevealCycle = UILabs.Slider(0, 0, 10, 1),
		Compact = UILabs.Boolean(false),
		IsPartyLeader = UILabs.Boolean(true)
	},
	story = StoryModeWindowStory
}