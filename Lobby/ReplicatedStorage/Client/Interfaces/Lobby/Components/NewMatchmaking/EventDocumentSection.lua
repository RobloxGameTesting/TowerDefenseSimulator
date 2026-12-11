local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local GamemodeSectionParts = require(script.Parent.GamemodeSectionParts)
local MatchmakingEventGears = require(script.Parent.MatchmakingEventGears)
local MatchmakingModel = require(script.Parent.MatchmakingModel)
local MatchmakingSections = require(script.Parent.MatchmakingSections)

local createElement = React.createElement

local COMPACT_GRID_ROW_HEIGHT = GamemodeSectionParts.COMPACT_GRID_ROW_HEIGHT
local SECTION_BOTTOM_PADDING = GamemodeSectionParts.SECTION_BOTTOM_PADDING
local headers = MatchmakingSections.headers

local CompactGridModeLayout = GamemodeSectionParts.CompactGridModeLayout
local SectionHeader = GamemodeSectionParts.SectionHeader
local VerticalModeList = GamemodeSectionParts.VerticalModeList
local getCompactGridHeight = GamemodeSectionParts.getCompactGridHeight
local getMosaicHeight = GamemodeSectionParts.getMosaicHeight
local getSectionHeaderHeight = GamemodeSectionParts.getSectionHeaderHeight
local getSectionTitleExtraHeight = GamemodeSectionParts.getSectionTitleExtraHeight
local getVerticalListHeight = GamemodeSectionParts.getVerticalListHeight

local function createEventNightCards(entries)
	local difficultiesByNight = {}
	local nights = {}

	for _, item in entries do
		local queue = item.queue
		local night = queue and queue.night

		if not night then
			continue
		end

		local v = difficultiesByNight[night]

		if not v then
			v = {}
			difficultiesByNight[night] = v
			table.insert(nights, night)
		end

		table.insert(v, item)
	end

	table.sort(nights)

	local clones = table.create(#nights)
	local nightByCardId = {}

	for _, v in nights do
		local v2 = difficultiesByNight[v]
		local v3 = v2[1]

		if not v3 then
			continue
		end

		local subtitle = nil
		local flag = false

		for _, v4 in v2 do
			if v4.locked then
				subtitle = subtitle or v4.lockReason
			else
				flag = true
			end
		end

		local formatted = `halloween-2026-night-{v}`
		local clone = table.clone(v3)
		clone.id = formatted
		clone.title = `Night {v}`
		clone.subtitle = "Easy / Hard"
		clone.queue = nil
		clone.locked = not flag
		local lockReason

		if not flag then
			lockReason = subtitle
		end

		clone.lockReason = lockReason

		if clone.locked and clone.lockedImage and subtitle then
			clone.subtitle = subtitle
		end

		nightByCardId[formatted] = v
		table.insert(clones, clone)
	end

	return {
		difficultiesByNight = difficultiesByNight,
		nightByCardId = nightByCardId,
		nightCards = clones
	}
end

local function EventDocumentSection(props)
	local eventNightCards = createEventNightCards(props.entries)
	local v = getSectionHeaderHeight(props.compact) + getSectionTitleExtraHeight(headers.Event.titleScale)
	local rowHeight

	if props.narrow then
		rowHeight = not props.compact and 180 or COMPACT_GRID_ROW_HEIGHT
	else
		rowHeight = getMosaicHeight(props.documentWidth, #eventNightCards.nightCards, false, props.compact)
	end

	local height

	if props.narrow then
		height = getVerticalListHeight(#eventNightCards.nightCards, rowHeight, true)
	else
		height = getCompactGridHeight(#eventNightCards.nightCards, 4, rowHeight)
	end

	local v2 = false

	for _, nightCard in eventNightCards.nightCards do
		if nightCard.releasesAt then
			v2 = true
			break
		end
	end

	local v3 = v + (not v2 and 0 or math.ceil(math.max(rowHeight * 0.1, 24) / 2) + 12)
	local v4 = v3 + height + SECTION_BOTTOM_PADDING

	local v5 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Name = "Section_Event",
		Size = UDim2.new(1, 0, 0, v4),
		ref = props.sectionRef
	}
	local v6 = {
		Header = createElement(SectionHeader, {
			category = "Event",
			compact = props.compact,
			mostPopularCategory = props.mostPopularCategory,
			playerCount = props.playerCount,
			subtitle = headers.Event.subtitle,
			title = headers.Event.title,
			titleGradient = headers.Event.titleGradient,
			titleScale = headers.Event.titleScale
		}),
		Gears = 0,
		Content = 0
	}
	local gears

	if not props.narrow then
		gears = createElement(MatchmakingEventGears, {
			active = props.revealContext.active,
			height = height,
			position = UDim2.fromOffset(0, v3),
			zIndex = 0
		})
	end

	v6.Gears = gears

	local v7 = {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, v3),
		Size = UDim2.new(1, 0, 0, height)
	}
	local layout

	if props.narrow then
		layout = createElement(VerticalModeList, {
			compact = props.compact,
			entries = eventNightCards.nightCards,
			onEntryActivated = function(p)
				local v8 = eventNightCards.nightByCardId[p.id]
				local v9 = v8 and eventNightCards.difficultiesByNight[v8]

				if v9 then
					props.onNightActivated(p.title, MatchmakingModel.createEventDifficultyEntries(v9))
				end
			end,
			primaryFirst = true,
			revealContext = props.revealContext,
			rowHeight = rowHeight,
			size = UDim2.new(1, 0, 0, height)
		})
	else
		layout = createElement(CompactGridModeLayout, {
			columnCount = 4,
			compact = props.compact,
			entries = eventNightCards.nightCards,
			height = height,
			onEntryActivated = function(p)
				local v8 = eventNightCards.nightByCardId[p.id]
				local v9 = v8 and eventNightCards.difficultiesByNight[v8]

				if v9 then
					props.onNightActivated(p.title, MatchmakingModel.createEventDifficultyEntries(v9))
				end
			end,
			revealContext = props.revealContext
		})
	end

	v6.Content = createElement("Frame", v7, { Layout = layout })
	return createElement("Frame", v5, v6)
end

return EventDocumentSection