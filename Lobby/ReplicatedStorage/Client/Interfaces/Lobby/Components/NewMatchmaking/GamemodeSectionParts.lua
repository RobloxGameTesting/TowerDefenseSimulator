local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local GameModeData = require(ReplicatedStorage.Shared.Data.GameModeData)
local MatchmakingCard = require(script.Parent.MatchmakingCard)
local MatchmakingModel = require(script.Parent.MatchmakingModel)
require(script.Parent.MatchmakingSections)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local MatchmakingTrialContext = require(script.Parent.MatchmakingTrialContext)
local MostPopularBadge = require(script.Parent.MostPopularBadge)
local PlayerCountBadge = require(script.Parent.PlayerCountBadge)
local ServerCountStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.ServerCountStore)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)
local useOnScreen = require(ReplicatedStorage.Client.Interfaces.Hooks.useOnScreen)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useContext = React.useContext
local useRef = React.useRef
local useState = React.useState

local textMuted = MatchmakingStyle.colors.textMuted
local color = Color3.fromRGB(52, 218, 91)
local danger = MatchmakingStyle.colors.danger

local function createHoverDetails(title: string)
	local v = GameModeData[title:gsub(" II$", ""):gsub("%s+", "")]

	if v then
		return { boss = v.Boss, estimatedTime = v.EstimatedTime, rewards = v.Rewards }
	end

	return nil
end

local function getCompactGridHeight(p: number, p2: number, p3: number) -- 1 equivalent call inferred from this helper
	local v = math.ceil(p / p2)

	if v == 0 then
		return 0
	end

	return v * p3 + math.max(v - 1, 0) * 12
end

local function getSectionHeaderHeight(flag: boolean): number -- 2 equivalent calls inferred from this helper
	return if flag then 79 else 95
end

local function getSectionTitleExtraHeight(titleScale: number?) -- 1 equivalent call inferred from this helper
	return (math.floor(36 * ((titleScale or 1) - 1)))
end

local function getMosaicHeight(p: number, p2: number, flag: boolean, flag2: boolean) -- 1 equivalent call inferred from this helper
	if flag then
		if flag2 then
			return getCompactGridHeight(p2, 3, 112) -- inferred equivalent call
		elseif p2 == 0 then
			return 0
		else
			return math.max(p2 - 1, 0) * 176 + 206
		end
	elseif flag2 then
		return (math.clamp(p / 2.7, 250, 340))
	else
		return (math.clamp(p / 2.55, 430, 680))
	end
end

local function SectionBadges(props)
	local category = props.category
	local playerCount = props.playerCount
	local playerCount2 = useCharmSelector(ServerCountStore.getState, function(p)
		if playerCount == nil then
			return MatchmakingModel.getPopularCategoryCounts(p.serverCount)[category]
		end

		return playerCount
	end, { category, playerCount })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Position = UDim2.new(1, -48, 0.5, 0),
		Size = UDim2.new(0.5, -24, 1, 0),
		ZIndex = 4
	}, {
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		MostPopularBadge = createElement(MostPopularBadge, {
			LayoutOrder = 1,
			ZIndex = 4,
			category = category,
			compact = props.compact,
			mostPopularCategory = props.mostPopularCategory
		}),
		PlayerCountBadge = createElement(PlayerCountBadge, {
			LayoutOrder = 2,
			ZIndex = 4,
			compact = props.compact,
			playerCount = playerCount2
		})
	})
end

local function ModeCardSlot(props)
	local v = useRef(nil)
	local active = props.revealContext.active
	local cycle = props.revealContext.cycle
	local id = props.entry.id
	local revealedEntries = props.revealContext.revealedEntries
	local viewportRef = props.revealContext.viewportRef
	local v2 = useRef(cycle)
	local v3 = useRef(revealedEntries[id] == cycle)
	local v4 = useRef({ active = active, cycle = cycle })

	v4.current.active = active
	v4.current.cycle = cycle
	local revealImmediately = v2.current == cycle and v3.current
	local v5

	if v3.current then
		v5 = cycle
	end

	local state, setState = useState(v5)
	local enabled = active and state ~= cycle
	local v6 = useOnScreen({ enabled = enabled, targetRef = v, viewportRef = viewportRef })

	useEffect(function()
		if not (enabled and v6) then
			return
		end

		local current = v4.current

		if not current.active or current.cycle ~= cycle then
			return
		end

		revealedEntries[id] = cycle
		setState(cycle)
	end, { v6, enabled, cycle, revealedEntries, id, viewportRef })

	return createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Size = props.size,
		ref = v
	}, {
		Card = createElement(MatchmakingCard, {
			artworkDescriptor = props.entry.artworkDescriptor,
			compact = props.compact,
			denseChin = props.compact and props.entry.trialName == nil,
			hoverDetails = createHoverDetails(props.entry.title),
			image = props.entry.image,
			imageOffset = props.entry.imageOffset,
			imageScale = props.entry.imageScale,
			scaleType = props.entry.scaleType,
			locked = props.entry.locked,
			lockedImage = props.entry.lockedImage,
			releasesAt = props.entry.releasesAt,
			lockReason = props.entry.lockReason,
			onActivated = function()
				props.revealContext.onActivated()

				if props.onActivated then
					props.onActivated(props.entry)
				end
			end,
			parallaxSensitivity = MatchmakingStyle.motion.parallaxSensitivity,
			revealCycle = cycle,
			revealImmediately = revealImmediately,
			revealOrder = props.revealOrder or props.layoutOrder or 1,
			revealed = state == cycle,
			selected = false,
			size = UDim2.fromScale(1, 1),
			subtitle = props.entry.subtitle,
			tag = props.entry.tag,
			timerEndsAt = props.entry.timerEndsAt,
			title = props.entry.title
		})
	})
end

local function TrialModeCardSlot(props)
	local entry = useContext(MatchmakingTrialContext)

	if entry then
		return createElement(ModeCardSlot, {
			compact = props.compact,
			entry = entry,
			layoutOrder = props.layoutOrder,
			onActivated = props.onActivated,
			position = props.position,
			revealContext = props.revealContext,
			revealOrder = props.revealOrder,
			size = props.size
		})
	end

	return nil
end

local memoizedTrialModeCardSlot = memo(TrialModeCardSlot)

local function VerticalModeList(props)
	local v = props.includeTrialMode and 1 or 0
	local children = {
		Layout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}

	if props.includeTrialMode then
		local v2

		if props.primaryFirst then
			v2 = props.rowHeight + 42
		else
			v2 = props.rowHeight
		end

		children.Mode_trial = createElement(memoizedTrialModeCardSlot, {
			compact = props.compact,
			layoutOrder = 1,
			onActivated = props.onEntryActivated,
			revealContext = props.revealContext,
			revealOrder = 1,
			size = UDim2.new(1, 0, 0, v2)
		})
	end

	for k, entry in props.entries do
		local v2 = k + v
		local v3

		if props.primaryFirst and v2 == 1 then
			v3 = props.rowHeight + 42
		else
			v3 = props.rowHeight
		end

		children[`Mode_{entry.id}`] = createElement(ModeCardSlot, {
			compact = props.compact,
			entry = entry,
			layoutOrder = v2,
			onActivated = props.onEntryActivated,
			revealContext = props.revealContext,
			revealOrder = v2,
			size = UDim2.new(1, 0, 0, v3)
		})
	end

	return createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = props.size
	}, children)
end

local function CompactGridModeLayout(props)
	local fillDirectionMaxCells = math.max(math.floor(props.columnCount), 1)
	local v = props.includeTrialMode and 1 or 0
	local v2 = math.ceil((#props.entries + v) / fillDirectionMaxCells)

	local v3 = not (v2 > 0) and 0 or (props.height - math.max(v2 - 1, 0) * 12) / v2

	local children = {
		Grid = createElement("UIGridLayout", {
			CellPadding = UDim2.fromOffset(12, 12),
			CellSize = UDim2.new(
				1 / fillDirectionMaxCells,
				-((fillDirectionMaxCells - 1) * 12) / fillDirectionMaxCells,
				0,
				v3
			),
			FillDirection = Enum.FillDirection.Horizontal,
			FillDirectionMaxCells = fillDirectionMaxCells,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}

	if props.includeTrialMode then
		children.Mode_trial = createElement(memoizedTrialModeCardSlot, {
			compact = props.compact,
			layoutOrder = 1,
			onActivated = props.onEntryActivated,
			revealContext = props.revealContext,
			revealOrder = 1,
			size = UDim2.fromScale(1, 1)
		})
	end

	for k, entry in props.entries do
		local v4 = k + v
		children[`Mode_{entry.id}`] = createElement(ModeCardSlot, {
			compact = props.compact,
			entry = entry,
			layoutOrder = v4,
			onActivated = props.onEntryActivated,
			revealContext = props.revealContext,
			revealOrder = v4,
			size = UDim2.fromScale(1, 1)
		})
	end

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, props.height)
		},
		children
	)
end

local v = {
	"sandbox-solo",
	"sandbox-duo",
	"sandbox-trio",
	"sandbox-quad",
	"sandbox-squads",
	"sandbox-mega"
}
local GamemodeSectionParts = {}
GamemodeSectionParts.SECTION_BOTTOM_PADDING = 18
GamemodeSectionParts.CARD_GAP = 12
GamemodeSectionParts.COMPACT_GRID_ROW_HEIGHT = 130

function GamemodeSectionParts.getVerticalListHeight(p: number, p2: number, flag: boolean?)
	if p == 0 then
		return 0
	end

	local v2

	if flag then
		v2 = p2 + 42
	else
		v2 = p2
	end

	return v2 + math.max(p - 1, 0) * (p2 + 12)
end

GamemodeSectionParts.getCompactGridHeight = getCompactGridHeight
GamemodeSectionParts.getSectionHeaderHeight = getSectionHeaderHeight
GamemodeSectionParts.getSectionTitleExtraHeight = getSectionTitleExtraHeight
GamemodeSectionParts.getMosaicHeight = getMosaicHeight

function GamemodeSectionParts.SectionHeader(props)
	local v2 = props.compact and 2 or 58
	local titleScale = props.titleScale or 1
	local sectionTitleExtraHeight = getSectionTitleExtraHeight(titleScale) -- inferred equivalent call
	local textSize = useFontScale(MatchmakingStyle.getFontSize("header1", props.compact)) * titleScale

	local textSize2 = useFontScale(MatchmakingStyle.getFontSize("subheader1", props.compact))
	local v3 = getSectionHeaderHeight(props.compact) + sectionTitleExtraHeight -- inferred equivalent call
	local v4 = sectionTitleExtraHeight + 36
	local v5 = props.compact and 7 or 15

	local v6 = { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, v3) }

	local v7 = {
		AnchorPoint = Vector2.zero,
		AutomaticSize = 0,
		FontWeight = "Black",
		Position = 0,
		Size = 0,
		Text = 0,
		TextScaled = false,
		TextSize = 0,
		TextTruncate = 0,
		TextXAlignment = 0
	}
	local automaticSize

	if props.titleGradient then
		automaticSize = Enum.AutomaticSize.X
	end

	v7.AutomaticSize = automaticSize

	v7.Position = UDim2.fromOffset(v2, 0)
	local size

	if props.titleGradient then
		size = UDim2.fromOffset(0, v4)
	else
		size = UDim2.new(1, -v2 - 2, 0, v4)
	end

	v7.Size = size

	v7.Text = props.title

	v7.TextSize = textSize
	local textTruncate

	if not props.titleGradient then
		textTruncate = Enum.TextTruncate.AtEnd
	end

	v7.TextTruncate = textTruncate
	v7.TextXAlignment = Enum.TextXAlignment.Left
	local gradient

	if props.titleGradient then
		gradient = createElement("UIGradient", {
			Color = props.titleGradient.color,
			Rotation = props.titleGradient.rotation
		})
	end

	local children = {
		Title = createElement(TextLabel, v7, { Gradient = gradient }),
		BadgeContainer = 0,
		Subtitle = 0,
		Separator = 0
	}
	local badgeContainer

	if props.category then
		badgeContainer = createElement(SectionBadges, {
			category = props.category,
			compact = props.compact,
			mostPopularCategory = props.mostPopularCategory,
			playerCount = props.playerCount
		})
	end

	children.BadgeContainer = badgeContainer

	local v8 = {
		AnchorPoint = Vector2.zero,
		FontWeight = "SemiBold",
		Position = UDim2.fromOffset(v2 + 1, sectionTitleExtraHeight + 39),
		Size = UDim2.new(1, -v2 - 3, 0, 24),
		Text = props.statusText or props.subtitle,
		TextColor3 = 0,
		TextScaled = false,
		TextSize = 0,
		TextTruncate = 0,
		TextXAlignment = 0
	}
	local textColor

	if props.statusText then
		textColor = if props.statusIsError then danger else color
	else
		textColor = textMuted
	end

	v8.TextColor3 = textColor

	v8.TextSize = textSize2
	v8.TextTruncate = Enum.TextTruncate.AtEnd
	v8.TextXAlignment = Enum.TextXAlignment.Left
	children.Subtitle = createElement(TextLabel, v8)

	children.Separator = createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.75,
		BorderSizePixel = 0,
		Position = UDim2.new(0, v2, 1, -v5 - 2),
		Size = UDim2.new(1, -v2 - 2, 0, 2)
	})
	return createElement("Frame", v6, children)
end

GamemodeSectionParts.ModeCardSlot = ModeCardSlot
GamemodeSectionParts.MemoizedTrialModeCardSlot = memoizedTrialModeCardSlot
GamemodeSectionParts.VerticalModeList = VerticalModeList
GamemodeSectionParts.CompactGridModeLayout = CompactGridModeLayout
GamemodeSectionParts.SANDBOX_MOSAIC_IDS = v
GamemodeSectionParts.SURVIVAL_MOSAIC_SLOTS = {
	{ position = UDim2.fromScale(0, 0), size = UDim2.fromScale(0.295, 1) },
	{ position = UDim2.fromScale(0.302, 0), size = UDim2.fromScale(0.228, 0.481) },
	{ position = UDim2.fromScale(0.536, 0), size = UDim2.fromScale(0.228, 0.481) },
	{ position = UDim2.fromScale(0.772, 0), size = UDim2.fromScale(0.228, 0.481) },
	{ position = UDim2.fromScale(0.302, 0.493), size = UDim2.fromScale(0.347, 0.507) },
	{ position = UDim2.fromScale(0.653, 0.493), size = UDim2.fromScale(0.347, 0.507) }
}

function GamemodeSectionParts.getEntries(items, items2)
	local entries = {}

	for _, item in items2 do
		for _, item2 in items do
			if item2.id == item then
				table.insert(entries, item2)
				break
			end
		end
	end

	return entries
end

function GamemodeSectionParts.getSandboxSectionHeight(p: number, flag: boolean, flag2: boolean)
	return getSectionHeaderHeight(flag2) + getMosaicHeight(p, #v, flag, flag2) + 18 -- inferred equivalent call
end

function GamemodeSectionParts.getPvpCardHeight(p: number, flag: boolean, flag2: boolean)
	if flag then
		return if flag2 then 130 else 172
	else
		local v2

		if flag2 then
			v2 = math.clamp((p - 12) / 2 / 2.55 * 2 + 12, 280, 450)
		else
			v2 = math.clamp((p - 12) / 2 / 2.49 * 2 + 12, 370, 720)
		end

		return (v2 - 12) / 2
	end
end

function GamemodeSectionParts.MosaicModeLayout(props)
	if props.narrow then
		if props.compact then
			return createElement(CompactGridModeLayout, {
				columnCount = 3,
				compact = true,
				entries = props.entries,
				height = props.height,
				onEntryActivated = props.onEntryActivated,
				revealContext = props.revealContext
			})
		end

		return createElement(VerticalModeList, {
			compact = false,
			entries = props.entries,
			onEntryActivated = props.onEntryActivated,
			primaryFirst = true,
			revealContext = props.revealContext,
			rowHeight = 164,
			size = UDim2.new(1, 0, 0, props.height)
		})
	else
		local children = {}

		for k, entry in props.entries do
			local slot = props.slots[k]

			if slot then
				children[`Mode_{entry.id}`] = createElement(ModeCardSlot, {
					compact = props.compact,
					entry = entry,
					layoutOrder = k,
					onActivated = props.onEntryActivated,
					position = slot.position,
					revealContext = props.revealContext,
					revealOrder = k,
					size = slot.size
				})
			end
		end

		return createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, props.height)
			},
			children
		)
	end
end

function GamemodeSectionParts.TwoColumnModeLayout(props)
	local children = {
		Grid = createElement("UIGridLayout", {
			CellPadding = UDim2.fromOffset(12, 12),
			CellSize = UDim2.new(0.5, -6, 1, 0),
			FillDirectionMaxCells = 2,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}

	for k, entry in props.entries do
		children[`Mode_{entry.id}`] = createElement(ModeCardSlot, {
			compact = props.compact,
			entry = entry,
			layoutOrder = k,
			onActivated = props.onEntryActivated,
			revealContext = props.revealContext,
			revealOrder = k,
			size = UDim2.fromScale(1, 1)
		})
	end

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, props.height)
		},
		children
	)
end

return GamemodeSectionParts