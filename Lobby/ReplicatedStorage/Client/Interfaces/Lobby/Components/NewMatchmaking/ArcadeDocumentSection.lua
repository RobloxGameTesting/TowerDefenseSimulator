local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local GamemodeSectionParts = require(script.Parent.GamemodeSectionParts)
require(script.Parent.MatchmakingModel)
local MatchmakingSections = require(script.Parent.MatchmakingSections)

local createElement = React.createElement

local headers = MatchmakingSections.headers
local CARD_GAP = GamemodeSectionParts.CARD_GAP
local COMPACT_GRID_ROW_HEIGHT = GamemodeSectionParts.COMPACT_GRID_ROW_HEIGHT
local CompactGridModeLayout = GamemodeSectionParts.CompactGridModeLayout
local MemoizedTrialModeCardSlot = GamemodeSectionParts.MemoizedTrialModeCardSlot
local ModeCardSlot = GamemodeSectionParts.ModeCardSlot
local SECTION_BOTTOM_PADDING = GamemodeSectionParts.SECTION_BOTTOM_PADDING
local SectionHeader = GamemodeSectionParts.SectionHeader
local VerticalModeList = GamemodeSectionParts.VerticalModeList
local getCompactGridHeight = GamemodeSectionParts.getCompactGridHeight
local getSectionHeaderHeight = GamemodeSectionParts.getSectionHeaderHeight
local getVerticalListHeight = GamemodeSectionParts.getVerticalListHeight

local function ArcadeDocumentSection(props)
	local entries = props.entries
	local v = #entries + (props.hasTrialMode and 1 or 0)
	local sectionHeaderHeight = getSectionHeaderHeight(props.compact)
	local v2

	if props.compact then
		v2 = math.clamp(props.documentWidth / 5.55, 148, 190)
	else
		v2 = math.clamp(props.documentWidth / 5.55, 190, 270)
	end

	local v3

	if props.compact then
		v3 = math.clamp((props.documentWidth - CARD_GAP * 2) / 3 / 1.18, 164, 220)
	else
		v3 = math.clamp((props.documentWidth - CARD_GAP * 2) / 3 / 1.18, 238, 400)
	end

	local height

	if props.narrow then
		if props.compact then
			height = getCompactGridHeight(v, 2, COMPACT_GRID_ROW_HEIGHT)
		else
			height = getVerticalListHeight(v, 164, true)
		end
	else
		height = v2 + CARD_GAP + v3
	end

	local v4 = sectionHeaderHeight + height + SECTION_BOTTOM_PADDING
	local layout

	if props.narrow and props.compact then
		layout = createElement(CompactGridModeLayout, {
			columnCount = 2,
			compact = true,
			entries = entries,
			height = height,
			includeTrialMode = props.hasTrialMode,
			onEntryActivated = props.onModeActivated,
			revealContext = props.revealContext
		})
	elseif props.narrow then
		layout = createElement(VerticalModeList, {
			compact = false,
			entries = entries,
			includeTrialMode = props.hasTrialMode,
			onEntryActivated = props.onModeActivated,
			primaryFirst = true,
			revealContext = props.revealContext,
			rowHeight = 164,
			size = UDim2.new(1, 0, 0, height)
		})
	else
		local entry2

		if not props.hasTrialMode then
			entry2 = entries[1]
		end

		local v5 = props.hasTrialMode and 1 or 2
		local children = {
			Grid = createElement("UIGridLayout", {
				CellPadding = UDim2.fromOffset(CARD_GAP, 0),
				CellSize = UDim2.new(1 / 3, -(CARD_GAP * 2) / 3, 1, 0),
				FillDirection = Enum.FillDirection.Horizontal,
				FillDirectionMaxCells = 3,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		}

		for i = v5, #entries do
			local entry = entries[i]
			children[`Mode_{entry.id}`] = createElement(ModeCardSlot, {
				compact = props.compact,
				entry = entry,
				layoutOrder = i - v5 + 1,
				onActivated = props.onModeActivated,
				revealContext = props.revealContext,
				revealOrder = i + (props.hasTrialMode and 1 or 0),
				size = UDim2.fromScale(1, 1)
			})
		end

		local children2 = {
			SecondaryModes = createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(0, v2 + CARD_GAP),
				Size = UDim2.new(1, 0, 0, v3)
			}, children)
		}

		if props.hasTrialMode then
			children2.Mode_trial = createElement(MemoizedTrialModeCardSlot, {
				compact = props.compact,
				onActivated = props.onModeActivated,
				position = UDim2.fromOffset(0, 0),
				revealContext = props.revealContext,
				revealOrder = 1,
				size = UDim2.new(1, 0, 0, v2)
			})
		elseif entry2 then
			children2[`Mode_{entry2.id}`] = createElement(ModeCardSlot, {
				compact = props.compact,
				entry = entry2,
				onActivated = props.onModeActivated,
				position = UDim2.fromOffset(0, 0),
				revealContext = props.revealContext,
				revealOrder = 1,
				size = UDim2.new(1, 0, 0, v2)
			})
		end

		layout = createElement(
			"Frame",
			{ BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, height) },
			children2
		)
	end

	return createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Name = "Section_Arcade",
		Size = UDim2.new(1, 0, 0, v4),
		ref = props.sectionRef
	}, {
		Header = createElement(SectionHeader, {
			category = "Arcade",
			compact = props.compact,
			mostPopularCategory = props.mostPopularCategory,
			playerCount = props.playerCount,
			subtitle = headers.Arcade.subtitle,
			title = headers.Arcade.title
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

return ArcadeDocumentSection