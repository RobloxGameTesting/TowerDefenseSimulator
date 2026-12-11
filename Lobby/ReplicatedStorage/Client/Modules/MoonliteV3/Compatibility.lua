local Compiler = require(script.Parent.Compiler)
local Document = require(script.Parent.Document)
local Media = require(script.Parent.Media)
local Paths = require(script.Parent.Paths)
local Player = require(script.Parent.Player)
local Reader = require(script.Parent.Reader)
require(script.Parent.Types)

local Compatibility = {}
local v = {}
local object = setmetatable({}, { __mode = "k" })
local count = 0

local function state(p) -- 47 equivalent calls inferred from this helper
	return (rawget(p, "_state"))
end

local function finite(value): boolean -- 3 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function warnCompatibility(p, code: string, message: string)
	for _, diagnostic in state(p).Diagnostics do -- inferred equivalent call
		if diagnostic.Code == code and diagnostic.Message == message then
			return
		end
	end

	table.insert(state(p).Diagnostics, { Severity = "Warning", Code = code, Message = message }) -- inferred equivalent call
end

local function signal(p, p2: string, p3: string) -- 3 equivalent calls inferred from this helper
	local v2 = state(p) -- inferred equivalent call
	assert(not v2.Destroyed, "Player has been destroyed")
	local signal2 = v2.Signals[p2]
	local v3 = signal2[p3]

	if not v3 then
		v3 = Instance.new("BindableEvent")
		signal2[p3] = v3
	end

	return v3.Event
end

local function muteSoundtrack(p, muted: boolean)
	local v2 = state(p) -- inferred equivalent call

	if v2.Muted == muted then
		return
	end

	v2.Muted = muted

	if muted then
		local function mute(sound) -- 2 equivalent calls inferred from this helper
			if v2.MutedSounds[sound] == nil then
				v2.MutedSounds[sound] = sound.Volume
			end

			sound.Volume = 0
		end

		for _, sound in v2.Core:GetElements() do
			if sound:IsA("Sound") then
				mute(sound) -- inferred equivalent call
			end
		end

		if v2.Sound then
			mute(v2.Sound) -- inferred equivalent call
		end
	else
		for k, mutedSound in v2.MutedSounds do
			pcall(function()
				k.Volume = mutedSound
			end)
		end

		table.clear(v2.MutedSounds)
	end
end

local function releaseSoundtrack(p, flag: boolean) -- 4 equivalent calls inferred from this helper
	local v2 = state(p) -- inferred equivalent call

	if v2.Soundtrack then
		v2.Soundtrack:Release(flag)
		v2.Soundtrack:Destroy()
		v2.Soundtrack = nil
	end

	v2.Sound = nil
	v2.SoundSeek = false
end

local function lockProperties(p, p2, flag: boolean, p3)
	local inspect = state(p).Core:Inspect() -- inferred equivalent call
	local v2 = p3 or p2

	for _, track in inspect.Tracks do
		if track.Target == p2 then
			state(p).Core:SetPropertyLocked(v2, track.Property, flag) -- inferred equivalent call
		end
	end

	for _, cue in inspect.Cues do
		if cue.Kind == "Action" and cue.Target == p2 then
			state(p).Core:SetPropertyLocked(v2, cue.Name, flag) -- inferred equivalent call
		end
	end
end

local function replace(p, id: string, model): boolean
	local v2 = state(p) -- inferred equivalent call

	for _, target in v2.Core:Inspect().Targets do
		if target.Id == id then
			local v3

			if target.ItemType == "Rig" then
				v3 = model:IsA("Model")
			else
				v3 = model:IsA(target.ItemType)
			end

			if not v3 then
				warnCompatibility(
					p,
					"InvalidReplacementTarget",
					`Target {id} expects {target.ItemType}; received {model.ClassName}`
				)

				return false
			end

			local instance = target.Instance
			local v4 = instance and v2.Locks[instance]

			if instance and v4 then
				lockProperties(p, instance, true, model)
				lockProperties(p, instance, false)
				v2.Locks[instance] = nil
			end

			v2.Core:ReplaceTarget(id, model)

			if v4 then
				v2.Locks[model] = v4
				lockProperties(p, model, true)
			end

			return true
		end
	end

	return false
end

function v:IsPlaying(): boolean
	local state2 = state(self).Core.State -- inferred equivalent call
	return state2 == "Playing" or state2 == "Paused"
end

function v.IsPaused(p): boolean
	return state(p).Core.State == "Paused" -- inferred equivalent call
end

function v.GetTimeLength(p)
	return state(p).Core.Duration -- inferred equivalent call
end

function v.GetMarkerReachedSignal(p, p2: string)
	return signal(p, "MarkerStart", p2) -- inferred equivalent call
end

function v.GetMarkerEndedSignal(p, p2: string)
	return signal(p, "MarkerEnd", p2) -- inferred equivalent call
end

function v.GetAnimationEventSignal(p, p2: string)
	return signal(p, "AnimationEvent", p2) -- inferred equivalent call
end

function v.GetAnimationEvents(p)
	local animationEvents = {}

	for k, cue in state(p).Core.Clip.Cues do -- inferred equivalent call
		if cue.Kind == "AnimationEvent" then
			table.insert(animationEvents, {
				Frame = cue.Frame,
				Name = cue.Name,
				Parameter = cue.Parameter or "",
				Order = cue.Order or k,
				Index = k
			})
		end
	end

	table.sort(animationEvents, function(a, b): boolean
		if a.Frame ~= b.Frame then
			return a.Frame < b.Frame
		end

		if a.Order == b.Order then
			return a.Index < b.Index
		end

		return a.Order < b.Order
	end)

	return animationEvents
end

function v:Play(sound)
	local v2 = state(self) -- inferred equivalent call
	assert(not v2.Destroyed, "Cannot play a destroyed player")

	if self:IsPlaying() then
		return
	end

	local pendingPosition = v2.PendingPosition or v2.Core.Position
	local v3 = v2.Core.Duration <= pendingPosition and 0 or pendingPosition

	local success, result = pcall(function()
		if sound then
			assert(sound:IsA("Sound"), "Play expects a Sound or nil")
			local v4 = {
				Id = "legacy-soundtrack",
				Kind = "Sound",
				AssetId = sound.SoundId,
				StartFrame = 0,
				EndFrame = v2.Core.Clip.Frames,
				Volume = sound.Volume,
				Looped = sound.Looped
			}

			v2.Sound = sound
			v2.Soundtrack = Media.New({
				FrameRate = v2.Core.Clip.FrameRate,
				Media = { v4 }
			}, {
				BindMedia = function(p)
					return Media.BindNative(p, sound)
				end,
				Speed = v2.Core.Speed
			}, v2.Diagnostics)

			v2.Soundtrack:Acquire()
			v2.Soundtrack:Update(v3, false, true)
		end

		v2.PendingPosition = nil
		v2.AnnouncePlay = true
		v2.SoundSeek = true
		v2.Core:Play(v3)
	end)

	if not success then
		v2.AnnouncePlay = false
		releaseSoundtrack(self, true) -- inferred equivalent call
		error(result, 0)
	end
end

function v:Stop()
	local v2 = state(self) -- inferred equivalent call

	if v2.Destroyed then
		return
	end

	v2.PendingPosition = nil
	v2.Core:Stop()
	releaseSoundtrack(self, v2.Core.Options.RestoreDefaults ~= false) -- inferred equivalent call
	v2.Completed:Fire(Enum.PlaybackState.Cancelled)
end

function v:Pause(): boolean
	local v2 = state(self) -- inferred equivalent call

	if v2.Core.State ~= "Playing" then
		return false
	end

	v2.Core:Pause()

	if v2.Soundtrack then
		v2.Soundtrack:Update(v2.Core.Position, false, false, v2.Core.Speed)
	end

	return true
end

function v.Resume(p): boolean
	local v2 = state(p) -- inferred equivalent call

	if v2.Core.State ~= "Paused" then
		return false
	end

	v2.Core:Play()
	return true
end

function v:Seek(value: number)
	if not self:IsPlaying() then
		return nil
	end

	assert(finite(value), "Seek time must be finite") -- inferred equivalent call
	local v2 = state(self) -- inferred equivalent call
	v2.SoundSeek = true
	v2.Core:Seek(value)
	return v2.Core.Position
end

function v:Reset(): boolean
	if self:IsPlaying() then
		self:Seek(0)
	else
		local state_2 = state(self) -- inferred equivalent call
		state_2.PendingPosition = 0
	end

	return true
end

function v:Step(value: number)
	local v2 = state(self) -- inferred equivalent call
	assert(v2.Core.Options.ManualStep, "Step is only available for manual players")
	assert(finite(value) and value >= 0, "Step requires a finite nonnegative delta time") -- inferred equivalent call

	if v2.Destroyed then
		return false
	end

	v2.Core:Step(value)
	return self:IsPlaying()
end

function v:GetElements()
	local instanceSet = {}
	local instances = {}

	for _, target in state(self).Core:Inspect().Targets do -- inferred equivalent call
		if not target.Instance or instanceSet[target.Instance] then
			continue
		end

		instanceSet[target.Instance] = true
		table.insert(instances, target.Instance)
	end

	return instances
end

function v:FindElement(p: string)
	for _, v2 in self:GetElements() do
		if v2.Name == p then
			return v2
		end
	end

	return nil
end

function v:FindElementOfType(className: string)
	for _, v2 in self:GetElements() do
		if v2:IsA(className) then
			return v2
		end
	end

	return nil
end

function v.ReplaceElement(p, p2, p3)
	local v2 = false

	for _, target in state(p).Core:Inspect().Targets do -- inferred equivalent call
		v2 = target.Instance == p2 and replace(p, target.Id, p3) or v2
	end

	return v2
end

function v.ReplaceElementByPath(p, value: string, p2)
	for _, target in state(p).Core:Inspect().Targets do -- inferred equivalent call
		if table.concat(target.Path, "."):lower() == value:lower() then
			return replace(p, target.Id, p2)
		end
	end

	return false
end

function v.LockElement(p, p2, p3): boolean
	local v2 = state(p) -- inferred equivalent call
	local v3 = v2.Locks[p2] or {}

	if p3 then
		v3[p3] = true
	end

	v2.Locks[p2] = v3
	lockProperties(p, p2, true)
	return true
end

function v.UnlockElement(p, p2, value): boolean
	local v2 = state(p) -- inferred equivalent call
	local lock = v2.Locks[p2]

	if not lock then
		return true
	end

	lock[value or "Default"] = nil

	if not next(lock) then
		v2.Locks[p2] = nil
		lockProperties(p, p2, false)
	end

	return true
end

function v.IsElementLocked(p, p2): boolean
	return state(p).Locks[p2] ~= nil -- inferred equivalent call
end

function v:SetCameraEnabled(cameraEnabled: boolean)
	local state_2 = state(self) -- inferred equivalent call
	state_2.Settings.CameraEnabled = cameraEnabled
	state(self).Core:SetCameraEnabled(cameraEnabled) -- inferred equivalent call
end

function v.GetSetting(p, p2: string)
	if p2 == "PlaybackSpeed" then
		return state(p).Core.Speed -- inferred equivalent call
	end

	return state(p).Settings[p2] -- inferred equivalent call
end

function v:SetSetting(p: string, p2)
	if p == "CameraEnabled" then
		assert(type(p2) == "boolean", "CameraEnabled must be a boolean")
		self:SetCameraEnabled(p2)
	elseif p == "PlaybackSpeed" then
		local v2 = state(self) -- inferred equivalent call
		v2.Core:SetSpeed(p2)

		if v2.Soundtrack then
			v2.Soundtrack:Update(
				v2.Core.Position,
				v2.Core.State == "Playing" and not v2.Core.StreamBuffering,
				false,
				p2
			)
		end
	elseif p == "KeepCameraType" and p2 == false then
		local state_2 = state(self) -- inferred equivalent call
		state_2.Settings.KeepCameraType = false
	else
		local state_2 = state(self) -- inferred equivalent call
		state_2.Settings[p] = p2
		warnCompatibility(
			self,
			"UnsupportedLegacySetting",
			`Legacy setting {p} does not control v3 playback; use the documented v3 player options`
		)
	end
end

function v:GetDiagnostics()
	local diagnostics = state(self).Core:GetDiagnostics() -- inferred equivalent call

	for _, diagnostic in state(self).Diagnostics do -- inferred equivalent call
		table.insert(diagnostics, table.clone(diagnostic))
	end

	return diagnostics
end

function v:ClearDiagnostics()
	state(self).Core:ClearDiagnostics() -- inferred equivalent call
	table.clear(state(self).Diagnostics) -- inferred equivalent call
end

function v.GetDriftStats(p): nil
	warnCompatibility(
		p,
		"LegacyDriftTelemetryReplaced",
		"V3 media uses the central player clock; use GetMediaSnapshot and GetStats instead of legacy audio correction counters"
	)

	return nil
end

function v:Inspect()
	local inspect = state(self).Core:Inspect() -- inferred equivalent call
	inspect.Diagnostics = self:GetDiagnostics()
	return inspect
end

function v:GetStats()
	return state(self).Core:GetStats() -- inferred equivalent call
end

function v:GetPoseSnapshot()
	return state(self).Core:GetPoseSnapshot() -- inferred equivalent call
end

function v:GetCameraSnapshot()
	return state(self).Core:GetCameraSnapshot() -- inferred equivalent call
end

function v:GetMediaSnapshot()
	local mediaSnapshot = state(self).Core:GetMediaSnapshot() -- inferred equivalent call

	if state(self).Soundtrack then -- inferred equivalent call
		for _, v2 in state(self).Soundtrack:GetSnapshot() do -- inferred equivalent call
			table.insert(mediaSnapshot, v2)
		end
	end

	return mediaSnapshot
end

function v:Destroy()
	local v2 = state(self) -- inferred equivalent call

	if v2.Destroyed then
		return
	end

	v2.Destroyed = true
	object[self] = nil
	v2.Core:Destroy()
	releaseSoundtrack(self, v2.Core.Options.RestoreDefaults ~= false) -- inferred equivalent call
	muteSoundtrack(self, false)

	for _, list in v2.Signals do
		for _, item in list do
			item:Destroy()
		end

		table.clear(list)
	end

	v2.Completed:Destroy()
	table.clear(v2.Locks)
end

local v2 = {
	__index = function(p, p2: string)
		local v2 = state(p) -- inferred equivalent call

		if p2 == "Player" then
			return v2.Core
		elseif p2 == "Completed" then
			return v2.Completed.Event
		elseif p2 == "TimePosition" then
			return v2.PendingPosition or v2.Core.Position
		elseif p2 == "Frames" then
			return v2.Core.Clip.Frames
		elseif p2 == "FrameRate" then
			return v2.Core.Clip.FrameRate
		elseif p2 == "Looped" then
			return v2.Core.Looped
		elseif p2 == "RestoreDefaults" then
			return v2.Core.Options.RestoreDefaults ~= false
		end

		return v[p2]
	end,
	__newindex = function(object2, p: string, value)
		local v2 = state(object2) -- inferred equivalent call
		assert(not v2.Destroyed, "Player has been destroyed")

		if p == "TimePosition" then
			assert(finite(value), "TimePosition must be finite") -- inferred equivalent call

			if object2:IsPlaying() then
				object2:Seek(value)
			else
				v2.PendingPosition = math.clamp(value, 0, v2.Core.Duration)
			end
		elseif p == "Looped" then
			assert(type(value) == "boolean", "Looped must be a boolean")
			v2.Core.Looped = value
		else
			if p ~= "RestoreDefaults" then
				error(`Unsupported legacy player field {p}; use the documented v3 options`, 0)

				return
			end

			assert(type(value) == "boolean", "RestoreDefaults must be a boolean")
			v2.Core.Options.RestoreDefaults = value
		end
	end
}

function Compatibility.Wrap(object2, options)
	local state2 = {
		Core = object2,
		Completed = Instance.new("BindableEvent"),
		Signals = { MarkerStart = {}, MarkerEnd = {}, AnimationEvent = {} },
		Diagnostics = table.clone(options or {}),
		Settings = {
			CameraEnabled = object2.Options.CameraEnabled ~= false
		},
		Locks = {},
		AnnouncePlay = false,
		SoundSeek = false,
		MutedSounds = {},
		Muted = false,
		Destroyed = false
	}

	local object3 = setmetatable({ _state = state2 }, v2)
	count += 1
	object[object3] = count

	object2:On("Cue", function(data, p)
		local signal2 = state2.Signals[data.Kind]
		local v3 = signal2 and signal2[data.Name]

		if v3 then
			if data.Kind == "AnimationEvent" then
				v3:Fire(data.Parameter or "", p)
			else
				v3:Fire(p, data.Data or {})
			end
		end
	end)
	object2:On("StateChanged", function(p)
		if p == "Playing" and state2.AnnouncePlay then
			state2.AnnouncePlay = false
			state2.Completed:Fire(Enum.PlaybackState.Playing)
		end
	end)
	object2:On("TimeChanged", function(p)
		if state2.Soundtrack then
			state2.Soundtrack:Update(
				p,
				object2.State == "Playing" and not object2.StreamBuffering,
				state2.SoundSeek,
				object2.Speed
			)
		end

		state2.SoundSeek = false
	end)
	object2:On("Looped", function()
		state2.SoundSeek = true
	end)
	object2:On("Completed", function()
		releaseSoundtrack(object3, object2.Options.RestoreDefaults ~= false) -- inferred equivalent call
		state2.Completed:Fire(Enum.PlaybackState.Completed)
	end)
	return object3
end

local function newTrack(p, options, p2)
	local clone = table.clone(options or {})
	local wrapped = nil
	local setSoundtrackMuted = clone.SetSoundtrackMuted
	function clone.SetSoundtrackMuted(muted)
		if wrapped then
			muteSoundtrack(wrapped, muted)
		end

		if setSoundtrackMuted then
			local success, result = pcall(setSoundtrackMuted, muted)

			if not success then
				if wrapped then
					muteSoundtrack(wrapped, false)
				end

				error(result, 0)
			end
		end
	end
	wrapped = Compatibility.Wrap(Player.New(p, clone), p2)
	return wrapped
end

function Compatibility.NewTrack(p, p2)
	return newTrack(p, p2)
end

function Compatibility.CreatePlayer(p, root, cframe: CFrame?, objectRoot, p2: string?)
	local v3 = type(objectRoot) == "table"
	local v4 = not v3 and {} or table.clone(objectRoot)

	if v3 then
		objectRoot = v4.ObjectRoot or v4.objectRoot or root
	end

	local profile = p2 == "Moon" and "Moon34000"
		or p2 == "Transform" and "Moonlite2"
		or v4.Profile
		or v4.profile
		or v3 and "Moon34000"
		or "Moonlite2"

	local read = Reader.Read
	local v5 = { Profile = profile, SceneRoot = objectRoot, ReadData = 0 }

	local readData = v4.ReadData or v4.readData

	if not readData then
		readData = if not v3 then require else nil
	end

	v5.ReadData = readData
	local v6, v7 = read(p, v5)

	for _, v8 in v7 do
		assert(v8.Severity ~= "Error", `{v8.Code}: {v8.Message}`)
	end

	local _, v8 = Document.Validate(v6)

	for _, v9 in v8 do
		assert(v9.Severity ~= "Error", `{v9.Code}: {v9.Message}`)
	end

	v4.Root = v4.Root or root
	v4.ObjectRoot = objectRoot
	v4.WorldTransform = cframe or v4.WorldTransform
	v4.ManualStep = v4.ManualStep == true or v4.manualStep == true

	if v4.resolvePath and not v4.ResolveTarget then
		function v4.ResolveTarget(data)
			return v4.resolvePath(
				{
					InstanceNames = data.Path,
					InstanceTypes = data.Classes,
					ItemType = data.ItemType
				},
				root
			)
		end
	end

	if v4.resolvePath and not v4.ResolveReference then
		function v4.ResolveReference(data)
			if data.Scope == "Scene" then
				return Paths.Reference(data, { ObjectRoot = objectRoot, Root = root })
			end

			return v4.resolvePath({
				InstanceNames = data.Path,
				InstanceTypes = data.Classes or {},
				ItemType = "Instance"
			}, root)
		end
	end

	return newTrack(Compiler.Compile(v6), v4, v7)
end

function Compatibility.GetTracks()
	local tracks = {}

	for k in object do
		table.insert(tracks, k)
	end

	table.sort(tracks, function(a, b): boolean
		return object[a] < object[b]
	end)

	return tracks
end

return Compatibility