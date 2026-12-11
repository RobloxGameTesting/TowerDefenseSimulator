local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local GamemodeSectionParts = require(script.Parent.GamemodeSectionParts)
require(script.Parent.MatchmakingModel)
local MatchmakingSections = require(script.Parent.MatchmakingSections)

local createElement = React.createElement

local headers = MatchmakingSections.headers
local CARD_GAP = GamemodeSectionParts.CARD_GAP
local MosaicModeLayout = GamemodeSectionParts.MosaicModeLayout
local SECTION_BOTTOM_PADDING = GamemodeSectionParts.SECTION_BOTTOM_PADDING
local SURVIVAL_MOSAIC_SLOTS = GamemodeSectionParts.SURVIVAL_MOSAIC_SLOTS
local SectionHeader = GamemodeSectionParts.SectionHeader
local TwoColumnModeLayout = GamemodeSectionParts.TwoColumnModeLayout
local VerticalModeList = GamemodeSectionParts.VerticalModeList
local getEntries = GamemodeSectionParts.getEntries
local getMosaicHeight = GamemodeSectionParts.getMosaicHeight
local getPvpCardHeight = GamemodeSectionParts.getPvpCardHeight
local getSectionHeaderHeight = GamemodeSectionParts.getSectionHeaderHeight
local getVerticalListHeight = GamemodeSectionParts.getVerticalListHeight

local v = { "easy", "casual", "intermediate", "molten", "fallen", "frost" }

local v2 = { "hardcore", "voidcore" }

local function SurvivalDocumentSection(props)
	local entries = getEntries(props.entries, v)
	local entries2 = getEntries(props.entries, v2)
	local sectionHeaderHeight = getSectionHeaderHeight(props.compact)

	local height = getMosaicHeight(props.documentWidth, #entries, props.narrow, props.compact)
	local pvpCardHeight = getPvpCardHeight(props.documentWidth, props.narrow, props.compact)
	local height2

	if props.narrow and not props.compact then
		height2 = getVerticalListHeight(#entries2, pvpCardHeight, false)
	else
		height2 = pvpCardHeight
	end

	if props.compact and not props.narrow then
		height = math.clamp(
			math.max(props.viewportHeight - 8, 420) - sectionHeaderHeight - CARD_GAP - SECTION_BOTTOM_PADDING - height2,
			190,
			300
		)
	end

	local v3 = sectionHeaderHeight + height + CARD_GAP + height2 + SECTION_BOTTOM_PADDING

	local v4 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Name = "Section_Survival",
		Size = UDim2.new(1, 0, 0, v3),
		ref = props.sectionRef
	}
	local v5 = {
		Layout = createElement("UIListLayout", {
			Padding = UDim.new(0, CARD_GAP),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Header = createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, sectionHeaderHeight - CARD_GAP)
		}, {
			Content = createElement(SectionHeader, {
				category = "Survival",
				compact = props.compact,
				mostPopularCategory = props.mostPopularCategory,
				playerCount = props.playerCount,
				subtitle = headers.Survival.subtitle,
				title = headers.Survival.title
			})
		}),
		SurvivalModes = createElement(
			"Frame",
			{ BackgroundTransparency = 1, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, height) },
			{
				Content = createElement(MosaicModeLayout, {
					compact = props.compact,
					entries = entries,
					height = height,
					narrow = props.narrow,
					onEntryActivated = props.onModeActivated,
					revealContext = props.revealContext,
					slots = SURVIVAL_MOSAIC_SLOTS
				})
			}
		),
		HardcoreModes = 0
	}

	local v6 = { BackgroundTransparency = 1, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, height2) }
	local content

	if props.narrow and not props.compact then
		content = createElement(VerticalModeList, {
			compact = false,
			entries = entries2,
			onEntryActivated = props.onModeActivated,
			revealContext = props.revealContext,
			rowHeight = pvpCardHeight,
			size = UDim2.new(1, 0, 0, height2)
		})
	else
		content = createElement(TwoColumnModeLayout, {
			compact = props.compact,
			entries = entries2,
			height = height2,
			onEntryActivated = props.onModeActivated,
			revealContext = props.revealContext
		})
	end

	v5.HardcoreModes = createElement("Frame", v6, { Content = content })
	return createElement("Frame", v4, v5)
end

return SurvivalDocumentSection