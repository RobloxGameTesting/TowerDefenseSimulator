local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local StoryModeClient = require(ReplicatedStorage.Client.Modules.StoryModeClient)

local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local MatchmakingModel = require(script.Parent.MatchmakingModel)
local StoryModeData = require(script.Parent.StoryModeData)
local StoryModeRewards = require(script.Parent.StoryModeRewards)
local StoryModeWindow = require(script.Parent.StoryModeWindow)

local useScreenSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useScreenSize)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local function playStoryCutscene(p: number, p2: number, callback) -- 1 equivalent call inferred from this helper
	local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)

	CutSceneController.PlayStoryLocal(p, p2):finally(callback):catch(warn)
end

local function getWindowSize(vector2: Vector2, flag: boolean) -- 1 equivalent call inferred from this helper
	local v = vector2.X - (flag and 106 or 150)

	if flag then
		return v, (math.clamp(vector2.Y - 100, 330, 500))
	end

	return v, (math.clamp(vector2.Y - 150, 690, 900))
end

return function(props)
	local onActivated = useSound("Click")
	local state, setState = useState({})
	local v = useRef(nil)
	local state2, setState2 = useState(nil)
	local state3, setState3 = useState(nil)

	local storyMaxChapter = props.StoryMaxChapter
	local partySize = props.PartySize or 1

	local v2 = useScreenSize()
	local compact = v2.X < 1000 or v2.Y < 800
	local windowSize, v3 = getWindowSize(v2, compact) -- inferred equivalent call
	useEffect(function()
		if props.Visible == false then
			return
		end

		local flag = false
		task.spawn(function()
			local success, result = pcall(function()
				return StoryModeClient.getProgress()
			end)

			if flag then
				return
			end

			if not success or type(result) ~= "table" then
				warn(`[StoryModeElevatorWindow] Failed to load story progress: {result}`)

				return
			end

			v.current = result
			setState(StoryModeData.getSections(result, storyMaxChapter))
		end)

		return function()
			flag = true
		end
	end, { props.Visible, storyMaxChapter })

	useEffect(function()
		if props.Visible == false then
			return
		end

		local current = v.current
		local nextUnlockAt = StoryModeData.getNextUnlockAt(state)

		if not (current and nextUnlockAt) then
			return
		end

		local v4 = false
		local flag = false
		local thread = task.delay(math.max(0, nextUnlockAt - workspace:GetServerTimeNow()) + 0.05, function()
			v4 = true

			if flag then
				return
			end

			setState(StoryModeData.getSections(current, storyMaxChapter))
		end)

		return function()
			flag = true

			if not v4 then
				task.cancel(thread)
			end
		end
	end, { props.Visible, storyMaxChapter, state })

	local function onSectionActivated(p: string)
		local section = MatchmakingModel.findSection(state, p)

		if not section or section.locked then
			return
		end

		local _, v4 = MatchmakingModel.resolveStoryEntrySelection(state, section.id, nil)

		setState2(section.id)
		local v5

		if v4 then
			v5 = v4.id
		end

		setState3(v5)
	end

	local function onEntryActivated(p: string)
		local storyEntrySelection = MatchmakingModel.resolveStoryEntrySelection(state, state2, nil)
		local v4

		if storyEntrySelection then
			v4 = MatchmakingModel.findStoryEntry(storyEntrySelection, p)
		end

		if v4 and not v4.locked then
			setState3(v4.id)
		end
	end

	local function onPlayActivated()
		local _, v4 = MatchmakingModel.resolveStoryEntrySelection(state, state2, state3)

		if not v4 or v4.locked or v4.kind ~= "Mission" then
			return
		end

		if props.OnReady then
			props.OnReady(v4.chapterNumber, v4.missionNumber, partySize)
		end
	end

	local v4 = { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = props.Visible }

	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(windowSize, v3)
	}
	local v6 = {
		Content = createElement(StoryModeWindow, {
			compact = compact,
			loadMissionRewards = StoryModeRewards.load,
			onCutsceneActivated = function(p, p2, p3)
				playStoryCutscene(p, p2, p3) -- inferred equivalent call
			end,
			onEntryActivated = onEntryActivated,
			onActivated = onActivated,
			onPlayActivated = onPlayActivated,
			onSectionActivated = onSectionActivated,
			sections = state,
			selectedEntryId = state3,
			selectedSectionId = state2
		}),
		Close = 0
	}

	local v7 = {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 14),
		Size = 0,
		Color = 0,
		ZIndex = 10,
		Clicked = 0
	}
	local size

	if compact then
		size = UDim2.fromOffset(44, 44)
	else
		size = UDim2.fromOffset(48, 48)
	end

	v7.Size = size
	v7.Color = Color3.fromRGB(255, 60, 60)

	v7.Clicked = props.Close
	v6.Close = createElement(IconButton, v7)
	return createElement("Frame", v4, { Window = createElement("Frame", v5, v6) })
end