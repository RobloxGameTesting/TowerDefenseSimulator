local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local GamemodeSectionParts = require(script.Parent.GamemodeSectionParts)
require(script.Parent.MatchmakingModel)
local MatchmakingSections = require(script.Parent.MatchmakingSections)

local createElement = React.createElement

local headers = MatchmakingSections.headers
local MosaicModeLayout = GamemodeSectionParts.MosaicModeLayout
local SANDBOX_MOSAIC_IDS = GamemodeSectionParts.SANDBOX_MOSAIC_IDS
local SURVIVAL_MOSAIC_SLOTS = GamemodeSectionParts.SURVIVAL_MOSAIC_SLOTS
local SectionHeader = GamemodeSectionParts.SectionHeader
local getEntries = GamemodeSectionParts.getEntries
local getMosaicHeight = GamemodeSectionParts.getMosaicHeight
local getSandboxSectionHeight = GamemodeSectionParts.getSandboxSectionHeight
local getSectionHeaderHeight = GamemodeSectionParts.getSectionHeaderHeight

local function SandboxDocumentSection(props)
	local entries = getEntries(props.entries, SANDBOX_MOSAIC_IDS)
	local sectionHeaderHeight = getSectionHeaderHeight(props.compact)
	local mosaicHeight = getMosaicHeight(props.documentWidth, #entries, props.narrow, props.compact)
	local sandboxSectionHeight = getSandboxSectionHeight(props.documentWidth, props.narrow, props.compact)

	return createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Name = "Section_Sandbox",
		Size = UDim2.new(1, 0, 0, sandboxSectionHeight),
		ref = props.sectionRef
	}, {
		Header = createElement(SectionHeader, {
			category = "Sandbox",
			compact = props.compact,
			mostPopularCategory = props.mostPopularCategory,
			playerCount = props.playerCount,
			subtitle = headers.Sandbox.subtitle,
			title = headers.Sandbox.title
		}),
		Content = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, sectionHeaderHeight),
				Size = UDim2.new(1, 0, 0, mosaicHeight)
			},
			{
				Layout = createElement(MosaicModeLayout, {
					compact = props.compact,
					entries = entries,
					height = mosaicHeight,
					narrow = props.narrow,
					onEntryActivated = props.onModeActivated,
					revealContext = props.revealContext,
					slots = SURVIVAL_MOSAIC_SLOTS
				})
			}
		)
	})
end

return SandboxDocumentSection