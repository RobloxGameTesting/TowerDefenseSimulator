local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneDirector = require(script.Parent.CutsceneDirector)

local CutsceneSubtitle = require(ReplicatedStorage.Client.Interfaces.Game.Components.CutsceneSubtitle)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useState = React.useState

local v = {
	{
		id = "2025_A1C1",
		rawId = "NullNight1Cutscene1",
		label = "Halloween 2025 / Night 1 / Opening"
	},
	{ id = "NullNight1Cutscene2", label = "Halloween 2025 / Night 1 / Midpoint" },
	{ id = "NullNight1Cutscene3", label = "Halloween 2025 / Night 1 / Finale" },
	{
		id = "long",
		label = "A scene with a very long title to inspect library and transport overflow"
	}
}

local markers = {
	{ id = "vfx", label = "Explosion", time = 8 },
	{ id = "camera", label = "Camera cut", time = 18 },
	{ id = "dialogue", label = "Dialogue", time = 31 }
}

local v2 = {
	{
		id = "camera",
		label = "Camera",
		tracks = 2,
		keys = 14,
		times = { 0, 3, 8, 12, 18, 25, 31, 42 }
	},
	{
		id = "rig",
		label = "Rig transforms",
		tracks = 26,
		keys = 1394,
		times = {
			0,
			1,
			2,
			3,
			4,
			6,
			8,
			9,
			12,
			14,
			17,
			18,
			19,
			21,
			23,
			25,
			28,
			29,
			31,
			33,
			35,
			38,
			40,
			42
		}
	},
	{
		id = "effects",
		label = "Effects",
		tracks = 6,
		keys = 196,
		times = {
			0,
			8,
			9,
			10,
			12,
			18,
			31,
			32,
			33,
			38
		}
	},
	{
		id = "sound",
		label = "Audio",
		tracks = 1,
		keys = 4,
		times = { 0, 8, 31, 42 }
	},
	{
		id = "scene",
		label = "Scene properties",
		tracks = 3,
		keys = 34,
		times = { 0, 12, 18, 25, 31, 42 }
	}
}

local v3 = {
	total = 10,
	clips = {
		{
			id = "sound1",
			kind = "audio",
			startTime = 3,
			endTime = 9,
			label = "Sound · radio · offset 1.25s",
			detail = "Illustrative authored sound window. Media offset does not move its timeline start."
		},
		{
			id = "video1",
			kind = "video",
			startTime = 25,
			endTime = 35,
			label = "Video · briefing · offset 0s",
			detail = [[
Illustrative authored video window.
Fullscreen: true
Fit: Cover
When: {"Op":"Flag","Name":"Briefing"} (not evaluated)]]
		},
		{
			id = "fxOverlap",
			kind = "enabled",
			startTime = 8,
			endTime = 20,
			label = "Fog",
			detail = "Illustrative overlapping Enabled interval: Fog\nUse the Effects enabled track list to select this."
		},
		{
			id = "vfxNear",
			kind = "vfx",
			startTime = 8.02,
			endTime = 8.02,
			label = "Dust",
			detail = "Illustrative nearby VFX trigger: Dust"
		},
		{
			id = "vfx1",
			kind = "vfx",
			startTime = 8,
			endTime = 8,
			label = "Explosion",
			detail = "Illustrative VFX trigger: Explosion\nTarget: Scene.Explosion"
		},
		{
			id = "vfx2",
			kind = "vfx",
			startTime = 8,
			endTime = 8,
			label = "Debris",
			detail = "Illustrative VFX trigger: Debris\nTarget: Scene.Debris"
		},
		{
			id = "emit1",
			kind = "emit",
			startTime = 18,
			endTime = 18,
			label = "Sparks",
			detail = "Illustrative particle burst: Sparks"
		},
		{
			id = "fx1",
			kind = "enabled",
			startTime = 8,
			endTime = 25,
			label = "Smoke",
			detail = "Illustrative Enabled interval: Smoke"
		},
		{
			id = "sub1",
			kind = "subtitle",
			startTime = 4,
			endTime = 10,
			label = "Commander: Hold your position.",
			detail = [[
Commander
Hold your position.

Illustrative subtitle fixture.]]
		},
		{
			id = "sub2",
			kind = "subtitle",
			startTime = 16,
			endTime = 22,
			label = "Commander: Here they come.",
			detail = [[
Commander
Here they come.

Illustrative subtitle fixture.]]
		}
	}
}

local v4 = {
	state = "ready",
	message = "Illustrative waveform fixture",
	duration = 42,
	waveform = {
		0,
		0.1,
		-0.2,
		0.4,
		-0.8,
		0.6,
		-0.4,
		0.1,
		0,
		0.1,
		-0.3,
		0.7,
		-0.9,
		0.8,
		-0.4,
		0.2,
		0.1,
		-0.3,
		0.5,
		-0.2,
		0
	},
	spectrum = {
		[70] = { 0.6, 0.8, 0.7, 0.4, 0.3, 0.2, 0.1, 0.1 },
		[71] = { 0.5, 0.7, 0.8, 0.6, 0.4, 0.3, 0.2, 0.1 }
	},
	columns = 192,
	bands = 8
}

local function CutsceneDirectorStory(p)
	local state, setState = useState("2025_A1C1")
	local state2, setState2 = useState("Moonlite2")
	local state3, setState3 = useState(function()
		local result = {}

		for i = 1, p.controls.longQueue and 60 or 3 do
			table.insert(result, v[(i - 1) % 3 + 1])
		end

		return result
	end)

	local state4, setState4 = useState(true)
	local state5, setState5 = useState(true)
	local state6, setState6 = useState(false)
	local state7, setState7 = useState(false)
	local state8, setState8 = useState(18)
	local state9, setState9 = useState({
		{ id = "1", label = "Cue 1", time = 8, hasViewpoint = false },
		{ id = "2", label = "Cue 2", time = 18, hasViewpoint = true }
	})

	local ref = React.useRef(2)
	local state10, setState10 = useState(true)
	local state11, setState11 = useState(false)
	local state12, setState12 = useState("waveform")
	local state13, setState13 = useState({
		{ time = 30, duration = 7, title = "ILLUSTRATIVE TITLE", caption = "CAPTION" }
	})

	local state14, setState14 = useState("UI Labs fixture. Timeline controlled manually.")
	local title = "Halloween 2025 / Night 1 / Opening"

	for _, v5 in v do
		if v5.id == state then
			title = v5.label
		end
	end

	local v5 = {
		BackgroundColor3 = Color3.fromRGB(63, 65, 69),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1)
	}
	local v6 = {
		previewLabel = createElement("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.4),
			Size = UDim2.fromOffset(320, 30),
			Font = Enum.Font.Code,
			Text = "UI LABS / EMPTY VIEWPORT",
			TextColor3 = Color3.fromRGB(153, 157, 166),
			TextSize = 12
		}),
		director = 0
	}

	local v7 = {}
	v7.engine = state2

	function v7.onEngine(p2)
		if state2 ~= p2 then
			setState2(p2)
			setState4(false)
			setState5(false)
			setState6(false)
			setState8(0)
			setState14("Engine selected. Press Play scene to preview the selected engine.")
		end
	end

	v7.queue = state3

	function v7.onQueueAdd()
		for _, v8 in v do
			if v8.id == state then
				local clone = table.clone(state3)
				table.insert(clone, v8)
				setState3(clone)
				break
			end
		end
	end
	function v7.onQueueRemove(p2)
		local clone = table.clone(state3)
		table.remove(clone, p2)
		setState3(clone)
	end
	function v7.onQueuePlay()
		setState14("Queue playback requested. The runtime advances scenes and repeats the sequence.")
	end
	v7.subtitle = createElement(CutsceneSubtitle, {
		size = UDim2.new(0.94, 0, 1, -12),
		position = UDim2.new(0.5, 0, 1, -12),
		anchorPoint = Vector2.new(0.5, 1),
		speaker = "Dispatcher",
		speakerColor = Color3.fromRGB(0, 174, 255),
		text = p.controls.longSubtitle and "If you can hear this, <b>hold your position</b>. Keep the path clear while we find a way through. We will contact you as soon as the signal returns." or "If you can hear this, <b>hold your position</b>.",
		visible = p.controls.subtitles and state4 and not (p.controls.loading or p.controls.emptyLibrary)
	})

	v7.entries = p.controls.emptyLibrary and {} or v
	local selectedId

	if not p.controls.emptyLibrary then
		selectedId = state
	end

	v7.selectedId = selectedId
	v7.title = title
	v7.status = p.controls.errorState and "Preview error: scene package unavailable. Select another scene or retry."
		or state14

	v7.loading = p.controls.loading
	v7.playing = state4 and not p.controls.emptyLibrary
	v7.paused = state5
	v7.timePosition = state8
	v7.duration = p.controls.emptyLibrary and 0 or 42
	v7.frameRate = 30
	v7.freecam = state6
	v7.looped = state7
	v7.shotGuideEnabled = state10
	v7.guidesEnabled = state11
	v7.lanes = (p.controls.emptyLibrary or p.controls.loading) and {} or v2
	v7.media = (p.controls.emptyLibrary or p.controls.loading) and { clips = {}, total = 0 } or v3

	v7.titleCards = (p.controls.emptyLibrary or p.controls.loading) and {} or state13

	v7.titleCardsLuau = [[
TitleCards = {
	{
		time = 30,
		duration = 7,
		title = "ILLUSTRATIVE TITLE",
	},
},]]
	function v7.onTitleCardChange(p2, p3)
		local clone = table.clone(state13)
		clone[p2] = p3
		setState13(clone)
	end
	function v7.onAddTitleCard()
		local clone = table.clone(state13)
		table.insert(clone, { time = state8, duration = 7, title = "TITLE" })
		setState13(clone)
	end
	function v7.onRemoveTitleCard(p2)
		local clone = table.clone(state13)
		table.remove(clone, p2)
		setState13(clone)
	end
	function v7.onCopyTitleCards()
		setState14("Copy requested. The runtime session prints title card Luau to Output.")
	end

	local audio

	if p.controls.emptyLibrary or p.controls.loading or p.controls.audioUnavailable then
		audio = {
			state = p.controls.emptyLibrary and "none" or p.controls.loading and "loading" or "unavailable",
			message = p.controls.loading and "Loading soundtrack waveform..." or "Audio analysis unavailable in this fixture",
			duration = 0,
			waveform = {},
			spectrum = {},
			columns = 192,
			bands = 16
		}
	else
		audio = v4
	end

	v7.audio = audio

	v7.audioMode = p.controls.spectrogram and "spectrum" or state12
	v7.onAudioMode = setState12
	v7.markers = markers
	v7.bookmarks = state9
	v7.stats = {
		tracks = 38,
		keyframes = 1642,
		issues = p.controls.errorState and 3 or 0
	}

	v7.onSelect = setState
	function v7.onPlay()
		setState4(true)
		setState5(false)
		setState8(0)
		setState14("Playback state preview. Time is controlled manually in this story.")
	end
	function v7.onStop()
		setState4(false)
		setState5(false)
		setState6(false)
		setState8(0)
		setState14("Stopped. Camera and scene cleanup are owned by the runtime session.")
	end
	function v7.onTogglePause()
		setState5(function(p2): boolean
			return not p2
		end)
	end
	v7.onSeek = setState8
	function v7.onStep(p2)
		setState5(true)
		setState8(function(p3)
			return (math.clamp(p3 + p2 / 30, 0, 42))
		end)
	end
	function v7.onToggleFreecam()
		setState6(function(p2): boolean
			return not p2
		end)
	end
	function v7.onToggleLoop()
		setState7(function(p2): boolean
			return not p2
		end)
	end
	function v7.onBookmark()
		if #state9 >= 8 then
			return
		end

		ref.current += 1
		local current = tostring(ref.current)
		setState9(function(p2)
			local clone = table.clone(p2)
			table.insert(clone, {
				id = current,
				label = "Cue " .. current,
				time = state8,
				hasViewpoint = state6
			})

			return clone
		end)
	end
	function v7.onRecallCue(p2)
		for _, v8 in state9 do
			if v8.id ~= p2 then
				continue
			end

			setState8(v8.time)
			setState6(v8.hasViewpoint == true)
			setState5(true)
		end
	end
	function v7.onRemoveCue(p2)
		setState9(function(items)
			local result = {}

			for _, item in items do
				if item.id ~= p2 then
					table.insert(result, item)
				end
			end

			return result
		end)
	end
	function v7.onToggleShotGuide()
		setState10(function(p2): boolean
			return not p2
		end)
	end
	function v7.onToggleGizmos()
		setState11(function(p2): boolean
			return not p2
		end)
	end
	function v7.onTogglePresentation()
		setState14("Hide UI requested. Runtime view owns presentation mode.")
	end
	function v7.onClose()
		setState14("Close requested. Remount this story to reset the presentation preview.")
	end

	v6.director = createElement(CutsceneDirector, v7)
	return createElement("Frame", v5, v6)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		longQueue = false,
		subtitles = true,
		longSubtitle = false,
		loading = false,
		emptyLibrary = false,
		errorState = false,
		audioUnavailable = false,
		spectrogram = false
	},
	story = CutsceneDirectorStory
}