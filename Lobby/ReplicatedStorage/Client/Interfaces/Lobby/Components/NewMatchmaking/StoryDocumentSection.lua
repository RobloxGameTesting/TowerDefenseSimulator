local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local GamemodeSectionParts = require(script.Parent.GamemodeSectionParts)
require(script.Parent.MatchmakingModel)
local MatchmakingSections = require(script.Parent.MatchmakingSections)
local StoryModeWindow = require(script.Parent.StoryModeWindow)

local createElement = React.createElement

local headers = MatchmakingSections.headers
local SECTION_BOTTOM_PADDING = GamemodeSectionParts.SECTION_BOTTOM_PADDING
local SectionHeader = GamemodeSectionParts.SectionHeader
local getSectionHeaderHeight = GamemodeSectionParts.getSectionHeaderHeight

local function StoryDocumentSection(props)
	local sectionHeaderHeight = getSectionHeaderHeight(props.compact)
	local v

	if props.compact then
		v = math.clamp(props.viewportHeight - 100, 330, 500)
	else
		v = math.clamp(props.viewportHeight - 150, 690, 900)
	end

	local v2 = sectionHeaderHeight + v + SECTION_BOTTOM_PADDING

	return createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Name = "Section_Story",
		Size = UDim2.new(1, 0, 0, v2),
		ref = props.sectionRef
	}, {
		Header = createElement(SectionHeader, {
			category = "Story",
			compact = props.compact,
			mostPopularCategory = props.mostPopularCategory,
			playerCount = props.playerCount,
			statusIsError = props.statusIsError,
			statusText = props.statusText,
			subtitle = headers.Story.subtitle,
			title = headers.Story.title
		}),
		Window = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, sectionHeaderHeight),
				Size = UDim2.new(1, 0, 0, v)
			},
			{
				Content = createElement(StoryModeWindow, {
					active = props.active,
					compact = props.compact,
					getSuggestedTowerActionColor = props.getSuggestedTowerActionColor,
					getSuggestedTowerActionText = props.getSuggestedTowerActionText,
					isSuggestedTowerActionDisabled = props.isSuggestedTowerActionDisabled,
					isPartyLeader = props.isPartyLeader,
					loadMissionRewards = props.loadMissionRewards,
					onCutsceneActivated = props.onCutsceneActivated,
					onActivated = props.onActivated,
					onEntryActivated = props.onEntryActivated,
					onPlayActivated = props.onPlayActivated,
					onSectionActivated = props.onSectionActivated,
					onSuggestedTowerView = props.onSuggestedTowerView,
					revealCycle = props.revealCycle,
					sections = props.sections,
					selectedEntryId = props.selectedEntryId,
					selectedSectionId = props.selectedSectionId,
					viewportRef = props.viewportRef
				})
			}
		)
	})
end

return StoryDocumentSection