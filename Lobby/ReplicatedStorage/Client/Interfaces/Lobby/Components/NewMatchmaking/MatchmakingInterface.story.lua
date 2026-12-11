local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local MatchmakingInterface = require(script.Parent.MatchmakingInterface)
require(script.Parent.MatchmakingModel)

local MatchmakingPairing = require(ReplicatedStorage.Client.Interfaces.Universal.Components.MatchmakingPairing)
local MatchmakingStoryFixtures = require(script.Parent.MatchmakingStoryFixtures)
local MatchmakingTrialData = require(script.Parent.MatchmakingTrialData)
local StoryModeData = require(script.Parent.StoryModeData)

local createElement = React.createElement
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState
local trialNames = MatchmakingTrialData.getTrialNames()
local trialMapNames = MatchmakingTrialData.getTrialMapNames()

local function createCompletedStoryProgress()
	local chapters = {}

	for k, v in StoryModeData.getDefinitions() do
		local missions = {}

		for k2 in v.Missions do
			missions[k2] = { Stars = 3 }
		end

		chapters[k] = { Missions = missions }
	end

	return { Chapters = chapters }
end

local completedStoryProgress = createCompletedStoryProgress()
local sections = StoryModeData.getSections(completedStoryProgress)
local v = MatchmakingStoryFixtures.withMockStoryRewards(sections)
local values = {}
local chapterNumbers = {}
local v2 = {
	{ Name = "Test Player 69492859", UserId = 69492859 },
	{ Name = "Test Player 16983447", UserId = 16983447 },
	{ Name = "Test Player 11643", UserId = 11643 },
	{ Name = "Test Player 49601674", UserId = 49601674 }
}

for _, section in sections do
	local formatted = `{section.chapterNumber}: {section.title}`
	table.insert(values, formatted)
	chapterNumbers[formatted] = section.chapterNumber
end

local function useStoryFullscreen(p) -- 1 equivalent call inferred from this helper
	useEffect(function()
		local current = p.current
		local screenGui

		if current then
			screenGui = current:FindFirstAncestorWhichIsA("ScreenGui")
		else
			screenGui = nil
		end

		local ignoreGuiInset

		if screenGui then
			ignoreGuiInset = screenGui.IgnoreGuiInset
		else
			ignoreGuiInset = nil
		end

		local screenInsets

		if screenGui then
			screenInsets = screenGui.ScreenInsets
		else
			screenInsets = nil
		end

		local clipToDeviceSafeArea

		if screenGui then
			clipToDeviceSafeArea = screenGui.ClipToDeviceSafeArea
		else
			clipToDeviceSafeArea = nil
		end

		if screenGui then
			screenGui.IgnoreGuiInset = true
			screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
			screenGui.ClipToDeviceSafeArea = true
		end

		return function()
			if screenGui and screenGui.Parent then
				screenGui.IgnoreGuiInset = ignoreGuiInset
				screenGui.ScreenInsets = screenInsets
				screenGui.ClipToDeviceSafeArea = clipToDeviceSafeArea
			end
		end
	end, { p })
end

local function getCurrentTime() -- 2 equivalent calls inferred from this helper
	if RunService:IsRunning() then
		return (workspace:GetServerTimeNow())
	end

	return (tick())
end

local function createPartyStoryAvailability(list, player2ChapterUnlocked: string, player2MissionsUnlocked: number)
	local v3 = chapterNumbers[player2ChapterUnlocked] or sections[1].chapterNumber

	local userIds = table.create(#list)
	local chapters = {}

	for k, item in list do
		userIds[k] = item.UserId
	end

	for _, section in sections do
		local chapterNumber = section.chapterNumber
		local unlockedForParty = chapterNumber <= v3
		local v4 = { unlockedForParty = unlockedForParty }

		if unlockedForParty then
			local missions = table.create(#section.missions)

			for _, mission in section.missions do
				missions[mission.missionNumber] = chapterNumber < v3 or mission.missionNumber <= player2MissionsUnlocked
			end

			v4.missions = missions
		end

		chapters[chapterNumber] = v4
	end

	return { chapters = chapters, memberUserIds = userIds }
end

local function MatchmakingStory(p)
	local formatted = `{p.controls.InitialTab}:{p.controls.MatchmakingState}`
	local ref = useRef(nil)

	local state, setState = useState(p.controls.MatchmakingState)
	local state2, setState2 = useState(p.controls.CurrentPartySize)
	local trialRotation = useMemo(function()
		return {
			expiresAt = MatchmakingTrialData.getRotationEndsAt(getCurrentTime()), -- inferred equivalent call
			mapName = p.controls.TrialMap,
			trialName = p.controls.TrialModifier
		}
	end, { p.controls.TrialMap, p.controls.TrialModifier })

	local eventNightReleasesAt = useMemo(function()
		local result = {}
		local currentTime = getCurrentTime() -- inferred equivalent call

		for i = p.controls.UnreleasedFromNight, 4 do
			local v3 = i - p.controls.UnreleasedFromNight
			result[i] = currentTime + 90 + v3 * 7 * 86400
		end

		return result
	end, { p.controls.UnreleasedFromNight })
	local partyMembers = useMemo(function()
		local result = {}

		for i = 1, p.controls.CurrentPartySize do
			result[i] = v2[i]
		end

		return result
	end, { p.controls.CurrentPartySize })
	local storySections = useMemo(function()
		if #partyMembers < 2 then
			return v
		end

		local partyStoryAvailability = createPartyStoryAvailability(
			partyMembers,
			p.controls.Player2ChapterUnlocked,
			p.controls.Player2MissionsUnlocked
		)

		return MatchmakingStoryFixtures.withMockStoryRewards(StoryModeData.getSections(
			completedStoryProgress,
			nil,
			nil,
			partyStoryAvailability
		))
	end, { partyMembers, p.controls.Player2ChapterUnlocked, p.controls.Player2MissionsUnlocked })

	useEffect(function()
		setState(p.controls.MatchmakingState)
		setState2(p.controls.CurrentPartySize)
	end, { p.controls.CurrentPartySize, p.controls.MatchmakingState })
	useStoryFullscreen(ref) -- inferred equivalent call
	local v3 = state == "Searching"
	local v4 = state == "Matched"
	local visible = state == "Idle"
	local v5 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ref = ref
	}

	local children = {
		[`Interface_{formatted}`] = createElement(MatchmakingInterface, {
			canStartMatchmaking = visible and p.controls.IsPartyLeader,
			currentPartySize = p.controls.CurrentPartySize,
			eventNightReleasesAt = eventNightReleasesAt,
			hasSandboxAdmin = p.controls.HasAdminGamepass,
			hasVoidcoreAccess = p.controls.HasVoidcoreAccess,
			initialTab = p.controls.InitialTab,
			isPartyLeader = p.controls.IsPartyLeader,
			mostPopularCategory = p.controls.MostPopularCategory,
			partyLeader = partyMembers[1],
			partyMembers = partyMembers,
			playerLevel = p.controls.PlayerLevel,
			playerCounts = {
				Arcade = p.controls.PlayerCount,
				PVP = p.controls.PlayerCount,
				Sandbox = p.controls.PlayerCount,
				Story = p.controls.PlayerCount,
				Survival = p.controls.PlayerCount
			},
			size = UDim2.fromScale(1, 1),
			storySections = storySections,
			trialRotation = trialRotation,
			unlockedEventNight = p.controls.UnlockedEventNight,
			visible = visible,
			pvpEnabled = p.controls.PvpEnabled,
			sandboxEnabled = p.controls.SandboxEnabled,
			onMatchmakingRequested = function(p2): boolean
				setState2(p2.playerCount)
				setState("Searching")
				return true
			end
		})
	}

	local v6 = {
		animateStatusDots = v3,
		canCancel = v3,
		elapsedSeconds = 50,
		onCancel = function()
			setState("Idle")
		end,
		playerCountText = 0,
		showElapsedTime = 0,
		statusText = 0,
		visible = 0
	}
	local playerCountText

	if v4 then
		playerCountText = `{state2}/{state2} Players`
	else
		playerCountText = `{p.controls.CurrentPartySize}/{state2} Players`
	end

	v6.playerCountText = playerCountText

	v6.showElapsedTime = v3
	v6.statusText = v4 and "Game found!" or "Searching for players"
	v6.visible = v3 or v4
	children.Pairing = createElement(MatchmakingPairing, v6)
	return createElement("Frame", v5, children)
end

local function MatchmakingInterfaceStory(p)
	return createElement(MatchmakingStory, p)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		CurrentPartySize = UILabs.Slider(2, 1, 4, 1),
		HasAdminGamepass = UILabs.Boolean(true),
		HasVoidcoreAccess = UILabs.Boolean(true),
		InitialTab = UILabs.Choose({ "Event", "Story", "Survival", "PVP", "Arcade", "Sandbox" }),
		IsPartyLeader = UILabs.Boolean(true),
		MatchmakingState = UILabs.Choose({ "Idle", "Searching", "Matched" }),
		MostPopularCategory = UILabs.Choose({ "Story", "Survival", "PVP", "Arcade", "Sandbox" }),
		PlayerCount = UILabs.Slider(1250, 0, 100000, 50),
		PlayerLevel = UILabs.Slider(250, 0, 500, 10),
		Player2ChapterUnlocked = UILabs.Choose(values),
		Player2MissionsUnlocked = UILabs.Slider(1, 1, 10, 1),
		PvpEnabled = UILabs.Boolean(true),
		SandboxEnabled = UILabs.Boolean(true),
		TrialModifier = UILabs.Choose(trialNames),
		TrialMap = UILabs.Choose(trialMapNames),
		UnlockedEventNight = UILabs.Slider(2, 1, 4, 1),
		UnreleasedFromNight = UILabs.Slider(3, 1, 5, 1)
	},
	story = MatchmakingInterfaceStory
}