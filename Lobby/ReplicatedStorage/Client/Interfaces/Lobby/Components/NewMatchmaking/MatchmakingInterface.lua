local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local EventDifficultyWindow = require(script.Parent.EventDifficultyWindow)
local GamemodeBrowser = require(script.Parent.GamemodeBrowser)
local MatchmakingModel = require(script.Parent.MatchmakingModel)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local MatchmakingTrialContext = require(script.Parent.MatchmakingTrialContext)
local MatchmakingTrialData = require(script.Parent.MatchmakingTrialData)
local PartyBar = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Hud.PartyBar)
local ReplayCutscenes = require(ReplicatedStorage.Shared.Data.ReplayCutscenes)
local SquadSizeWindow = require(script.Parent.SquadSizeWindow)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement
local memo = React.memo
local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState

local function playReplayCutscene(unseenReplayCutsceneId: string, fn) -- 1 equivalent call inferred from this helper
	local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)

	CutSceneController.PlayReplayLocal(unseenReplayCutsceneId):finally(fn):catch(warn)
end

local function findUnseenReplayCutsceneId(items, current)
	for _, item in items do
		if item.replayCutscene and not (item.locked or ReplayCutscenes.isSeen(current, item.replayCutscene)) then
			return item.replayCutscene
		end
	end

	return nil
end

local function getCurrentTime() -- 2 equivalent calls inferred from this helper
	if RunService:IsRunning() then
		return (workspace:GetServerTimeNow())
	end

	return (tick())
end

local function MatchmakingInterface(props)
	local onActivated = useSound("Click")
	local modeGroups = props.modeGroups or MatchmakingModel.MODE_GROUPS
	local v = math.clamp(math.floor(props.currentPartySize or 1), 1, 8)
	local state, setState = useState(0)
	local unreleasedEventNights = useMemo(function()
		local result = {}
		local currentTime = getCurrentTime() -- inferred equivalent call

		for k, v2 in props.eventNightReleasesAt or {} do
			if currentTime < v2 then
				result[k] = v2
			end
		end

		return result
	end, { props.eventNightReleasesAt, state })

	useEffect(function()
		local minValue = 1e999

		for _, v2 in unreleasedEventNights do
			minValue = math.min(minValue, v2)
		end

		if minValue == 1e999 then
			return
		end

		local thread = task.delay(math.max(minValue - getCurrentTime(), 0) + 0.05, function() -- inferred equivalent call
			setState(function(p)
				return p + 1
			end)
		end)

		return function()
			task.cancel(thread)
		end
	end, { unreleasedEventNights })

	local v2 = useMemo(function()
		return {
			hasSandboxAdmin = props.hasSandboxAdmin ~= false,
			hasVoidcoreAccess = props.hasVoidcoreAccess ~= false,
			isPartyLeader = props.isPartyLeader ~= false,
			partySize = v,
			playerLevel = props.playerLevel or 1e999,
			pvpEnabled = props.pvpEnabled ~= false,
			sandboxEnabled = props.sandboxEnabled ~= false,
			unlockedEventNight = props.unlockedEventNight,
			unreleasedEventNights = unreleasedEventNights
		}
	end, {
		v,
		props.hasSandboxAdmin,
		props.hasVoidcoreAccess,
		props.isPartyLeader,
		props.playerLevel,
		props.pvpEnabled,
		props.sandboxEnabled,
		props.unlockedEventNight,
		unreleasedEventNights
	})

	local modeGroups2 = useMemo(function()
		return MatchmakingModel.applyAvailability(modeGroups, v2)
	end, { v2, modeGroups })
	local v3 = useMemo(function()
		local resolved

		if props.trialRotation then
			resolved = MatchmakingTrialData.resolve(props.trialRotation)
		end

		if not resolved then
			return nil
		end

		local queueAvailability = MatchmakingModel.getQueueAvailability(resolved, v2)
		local clone = table.clone(resolved)
		clone.locked = queueAvailability.locked
		clone.lockReason = queueAvailability.lockReason
		return clone
	end, { v2, props.trialRotation })
	local canStartMatchmaking = props.canStartMatchmaking ~= false

	local state2, setState2 = useState(Vector2.zero)
	local state3, setState3 = useState(0)
	local v4 = useMemo(function()
		local eventNightEntries = MatchmakingModel.findEventNightEntries(
			props.directEventMode,
			props.directEventNight,
			modeGroups2
		)

		if #eventNightEntries == 0 then
			return nil
		end

		return {
			entries = MatchmakingModel.createEventDifficultyEntries(eventNightEntries),
			focusFirstCard = false,
			kind = "EventDifficulty",
			title = `Night {props.directEventNight}`
		}
	end, { modeGroups2, props.directEventMode, props.directEventNight })

	local state4, setState4 = useState(v4 or props.directMode and {
		focusFirstCard = false,
		kind = "SquadSize",
		modeEntry = props.directMode,
		modeTab = props.directModeTab or "Arcade",
		selectedSizeId = nil
	} or { kind = "Browse" })
	local v5 = useRef(true)
	local v6 = useRef(false)

	useEffect(function()
		return function()
			v5.current = false
		end
	end, {})

	useEffect(function()
		if canStartMatchmaking then
			v6.current = false
		end
	end, { canStartMatchmaking })

	local compact = state2.X < 1000 or state2.Y < 800
	local v7 = useCallback(function(p)
		if MatchmakingModel.getQueueAvailability(p, v2).locked then
			return nil
		end

		local clone = table.clone(p)
		clone.locked = false
		clone.lockReason = nil
		return clone
	end, { v2 })
	local v8

	if state4.kind == "SquadSize" then
		v8 = state4
	end

	local v9

	if state4.kind == "EventDifficulty" then
		v9 = state4
	else
		v9 = nil
	end

	local modeEntry

	if v8 then
		local v10 = MatchmakingModel.findMode(v8.modeTab, v8.modeEntry.id, modeGroups2)

		if not v10 then
			if v3 and v3.id == v8.modeEntry.id then
				v10 = v3
			else
				v10 = v8.modeEntry
			end
		end

		modeEntry = v7(v10)
	else
		modeEntry = nil
	end

	local v10

	if state4.kind == "Browse" then
		v10 = true
	elseif state4.kind == "SquadSize" then
		v10 = modeEntry == nil
	else
		v10 = false
	end

	local visible = props.visible ~= false

	local v11 = useAtom(ClientAtoms.elevatorAtom) ~= nil
	local v12 = useRef(props.replayCutscenesSeen)
	v12.current = props.replayCutscenesSeen
	local v13 = useRef(false)

	local onEventNightActivated = useCallback(function(title: string, entries, focusFirstCard: boolean)
		if not canStartMatchmaking or #entries == 0 then
			return
		end

		local function openWindow()
			setState3(function(p)
				return p + 1
			end)

			setState4({
				entries = entries,
				focusFirstCard = focusFirstCard,
				kind = "EventDifficulty",
				title = title
			})
		end

		local unseenReplayCutsceneId = findUnseenReplayCutsceneId(entries, v12.current)

		if not unseenReplayCutsceneId or v11 then
			openWindow()
			return
		end

		if v13.current then
			return
		end

		v13.current = true
		local function fn()
			v13.current = false

			if v5.current then
				openWindow()
			end
		end

		playReplayCutscene(unseenReplayCutsceneId, fn) -- inferred equivalent call
	end, { canStartMatchmaking, v11 })

	local v14 = useCallback(function(modeTab, p, focusFirstCard: boolean)
		if not canStartMatchmaking then
			return
		end

		local modeEntry2 = v7(p)

		if not modeEntry2 then
			return
		end

		setState3(function(p2)
			return p2 + 1
		end)

		setState4({
			focusFirstCard = focusFirstCard,
			kind = "SquadSize",
			modeEntry = modeEntry2,
			modeTab = modeTab,
			selectedSizeId = nil
		})
	end, { canStartMatchmaking, v7 })

	local function returnToBrowse()
		if v4 and state4.kind == "SquadSize" then
			setState4(v4)
		elseif v4 or props.directMode then
			if props.onClose then
				props.onClose()
			end
		else
			setState4({ kind = "Browse" })
		end
	end

	local onClose = useCallback(function()
		setState3(function(p)
			return p + 1
		end)

		if props.onClose then
			props.onClose()
		end
	end, { props.onClose })

	local v15 = useCallback(function(modeTab, modeEntry2, playerCount: number, squadSizeId)
		if not canStartMatchmaking or v6.current or not props.onMatchmakingRequested then
			return
		end

		v6.current = true

		local success, result, v15 = pcall(props.onMatchmakingRequested, {
			modeEntry = modeEntry2,
			modeTab = modeTab,
			playerCount = playerCount,
			squadSizeId = squadSizeId
		})

		if not v5.current then
			return
		end

		if success and result then
			onClose()
			return
		end

		v6.current = false

		if not success then
			warn(`[NewMatchmaking] Failed to request matchmaking: {result}`)
		elseif v15 then
			warn(`[NewMatchmaking] Matchmaking request was rejected: {v15}`)
		end
	end, { canStartMatchmaking, onClose, props.onMatchmakingRequested })

	local function selectSquadSize(selectedSizeId)
		if state4.kind ~= "SquadSize" then
			return
		end

		local squadSize = MatchmakingModel.findSquadSize(selectedSizeId)
		local maxPlayers = modeEntry and modeEntry.maxPlayers or 4

		if not squadSize or not modeEntry or squadSize.playerCount < v or maxPlayers < squadSize.playerCount then
			return
		end

		setState4({
			focusFirstCard = state4.focusFirstCard,
			kind = "SquadSize",
			modeEntry = state4.modeEntry,
			modeTab = state4.modeTab,
			selectedSizeId = selectedSizeId
		})

		v15(state4.modeTab, modeEntry, squadSize.playerCount, selectedSizeId)
	end

	local onModeActivated = useCallback(function(p, p2, flag: boolean)
		local v16 = v7(p2)

		if not v16 then
			return
		end

		local queue = v16.queue

		if queue and queue.targetPlayerCount then
			v15(p, v16, queue.targetPlayerCount, nil)
		elseif queue then
			v14(p, v16, flag)
		end
	end, { v7, v14, v15 })

	local v16 = {
		AnchorPoint = props.anchorPoint,
		BackgroundColor3 = MatchmakingStyle.colors.background,
		BackgroundTransparency = not visible and 1 or MatchmakingStyle.transparency.background,
		BorderSizePixel = 0,
		Name = "MatchmakingInterface",
		Position = props.position,
		Size = props.size or UDim2.fromScale(1, 1),
		[React.Change.AbsoluteSize] = function(p)
			setState2(p.AbsoluteSize)
		end
	}
	local v17 = {
		BackgroundGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, MatchmakingStyle.colors.backgroundGradientStart),
				ColorSequenceKeypoint.new(0.48, MatchmakingStyle.colors.background),
				ColorSequenceKeypoint.new(1, MatchmakingStyle.colors.backgroundGradientEnd)
			}),
			Enabled = visible,
			Rotation = 8
		}),
		Window = 0
	}

	local v18 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Active = visible,
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
		Visible = visible
	}

	local v19 = {
		AspectRatio = not compact and createElement("UIAspectRatioConstraint", {
			AspectRatio = MatchmakingStyle.aspectRatios.regular
		}),
		Browser = createElement(MatchmakingTrialContext.Provider, { value = v3 }, {
			Content = createElement(GamemodeBrowser, {
				active = v10 and visible,
				compact = compact,
				getSuggestedTowerActionColor = props.getSuggestedTowerActionColor,
				getSuggestedTowerActionText = props.getSuggestedTowerActionText,
				hasTrialMode = v3 ~= nil,
				initialTab = props.initialTab,
				isPartyLeader = v2.isPartyLeader,
				loadStoryMissionRewards = props.loadStoryMissionRewards,
				modeGroups = modeGroups2,
				mostPopularCategory = props.mostPopularCategory,
				onClose = onClose,
				onActivated = onActivated,
				onEventNightActivated = onEventNightActivated,
				onModeActivated = onModeActivated,
				isSuggestedTowerActionDisabled = props.isSuggestedTowerActionDisabled,
				onSuggestedTowerView = props.onSuggestedTowerView,
				playerCounts = props.playerCounts,
				revealCycle = state3,
				storySections = props.storySections,
				viewportSize = state2
			})
		}),
		SquadSize = 0,
		EventDifficulty = 0,
		PartyBar = 0
	}
	local squadSize

	if modeEntry and v8 then
		local v20 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = 0,
			ZIndex = 4
		}
		local size

		if compact then
			size = UDim2.fromScale(0.82, 1)
		else
			size = UDim2.fromScale(1, 1)
		end

		v20.Size = size
		squadSize = createElement("Frame", v20, {
			Window = createElement(SquadSizeWindow, {
				currentPartySize = v,
				focusFirstCard = v8.focusFirstCard,
				maxPlayers = modeEntry.maxPlayers or 4,
				modeEntry = modeEntry,
				onBack = returnToBrowse,
				onClose = onClose,
				onActivated = onActivated,
				onSquadSizeActivated = selectSquadSize,
				selectedSizeId = v8.selectedSizeId
			})
		})
	end

	v19.SquadSize = squadSize
	local eventDifficulty

	if v9 then
		local v20 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = 0,
			ZIndex = 4
		}
		local size

		if compact then
			size = UDim2.fromScale(0.82, 1)
		else
			size = UDim2.fromScale(1, 1)
		end

		v20.Size = size
		eventDifficulty = createElement("Frame", v20, {
			Window = createElement(EventDifficultyWindow, {
				entries = v9.entries,
				focusFirstCard = v9.focusFirstCard,
				onBack = returnToBrowse,
				onClose = onClose,
				onActivated = onActivated,
				onModeActivated = function(p)
					onModeActivated("Event", p, v9.focusFirstCard)
				end,
				onReplayCutscene = playReplayCutscene,
				replayCutscenesSeen = props.replayCutscenesSeen,
				title = v9.title
			})
		})
	end

	v19.EventDifficulty = eventDifficulty

	local v20 = {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = 0,
		ZIndex = 230,
		clicked = 0,
		interactive = 0,
		layout = "vertical",
		leader = 0,
		members = 0,
		showAddButton = 0
	}
	local position

	if compact then
		position = UDim2.new(0, 42, 1, -12)
	else
		position = UDim2.new(0, 56, 1, -24)
	end

	v20.Position = position

	v20.clicked = props.onPartyActivated
	v20.interactive = props.onPartyActivated ~= nil

	v20.leader = props.partyLeader
	v20.members = props.partyMembers
	local showAddButton

	if props.partyMembers then
		showAddButton = #props.partyMembers < (props.partyCapacity or 4)
	end

	v20.showAddButton = showAddButton
	v19.PartyBar = createElement(PartyBar, v20)
	v17.Window = createElement("Frame", v18, v19)
	return createElement("Frame", v16, v17)
end

return memo(MatchmakingInterface)