local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local GamemodeSectionParts = require(script.Parent.GamemodeSectionParts)
require(script.Parent.MatchmakingModel)
local MatchmakingSections = require(script.Parent.MatchmakingSections)

local createElement = React.createElement

local headers = MatchmakingSections.headers
local CARD_GAP = GamemodeSectionParts.CARD_GAP
local CompactGridModeLayout = GamemodeSectionParts.CompactGridModeLayout
local ModeCardSlot = GamemodeSectionParts.ModeCardSlot
local SECTION_BOTTOM_PADDING = GamemodeSectionParts.SECTION_BOTTOM_PADDING
local SectionHeader = GamemodeSectionParts.SectionHeader
local VerticalModeList = GamemodeSectionParts.VerticalModeList
local getCompactGridHeight = GamemodeSectionParts.getCompactGridHeight
local getPvpCardHeight = GamemodeSectionParts.getPvpCardHeight
local getSectionHeaderHeight = GamemodeSectionParts.getSectionHeaderHeight
local getVerticalListHeight = GamemodeSectionParts.getVerticalListHeight

local function PvpDocumentSection(props)
	local entries = props.entries
	local sectionHeaderHeight = getSectionHeaderHeight(props.compact)
	local pvpCardHeight = getPvpCardHeight(props.documentWidth, props.narrow, props.compact)
	local height

	if props.narrow then
		if props.compact then
			height = getCompactGridHeight(#entries, 2, pvpCardHeight)
		else
			height = getVerticalListHeight(#entries, pvpCardHeight, false)
		end
	else
		height = pvpCardHeight * 2 + CARD_GAP
	end

	local v = sectionHeaderHeight + height + SECTION_BOTTOM_PADDING
	local layout

	if props.narrow and props.compact then
		layout = createElement(CompactGridModeLayout, {
			columnCount = 2,
			compact = true,
			entries = entries,
			height = height,
			onEntryActivated = props.onModeActivated,
			revealContext = props.revealContext
		})
	elseif props.narrow then
		layout = createElement(VerticalModeList, {
			compact = false,
			entries = entries,
			onEntryActivated = props.onModeActivated,
			revealContext = props.revealContext,
			rowHeight = pvpCardHeight,
			size = UDim2.new(1, 0, 0, height)
		})
	else
		local v2 = { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height) }
		local v3 = {
			Grid = createElement("UIGridLayout", {
				CellPadding = UDim2.fromOffset(CARD_GAP, CARD_GAP),
				CellSize = UDim2.new(0.5, -CARD_GAP / 2, 0.5, -CARD_GAP / 2),
				FillDirectionMaxCells = 2,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			Cards = 0
		}

		local fragment = React.Fragment

		local children = {}

		for k, entry in entries do
			children[`Mode_{entry.id}`] = createElement(ModeCardSlot, {
				compact = props.compact,
				entry = entry,
				layoutOrder = k,
				onActivated = props.onModeActivated,
				revealContext = props.revealContext,
				revealOrder = k,
				size = UDim2.fromScale(1, 1)
			})
		end

		v3.Cards = createElement(fragment, nil, children)
		layout = createElement("Frame", v2, v3)
	end

	return createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Name = "Section_PVP",
		Size = UDim2.new(1, 0, 0, v),
		ref = props.sectionRef
	}, {
		Header = createElement(SectionHeader, {
			category = "PVP",
			compact = props.compact,
			mostPopularCategory = props.mostPopularCategory,
			playerCount = props.playerCount,
			subtitle = headers.PVP.subtitle,
			title = headers.PVP.title
		}),
		Content = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, sectionHeaderHeight),
				Size = UDim2.new(1, 0, 0, height)
			},
			{ Layout = layout }
		)
	})
end

return PvpDocumentSection