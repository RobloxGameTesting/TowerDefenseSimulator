local Bindings = require(script.Parent.Bindings)
local Conditions = require(script.Parent.Conditions)
local Evaluator = require(script.Parent.Evaluator)
local Media = require(script.Parent.Media)
local Scheduler = require(script.Parent.Scheduler)
require(script.Parent.Types)

local Player = {}
Player.__index = Player

local function finite(value: number): boolean -- 8 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function disconnectedListener(p)
	p.Connected = false
end

local function emptyCallback() end

local function detachOptions(options)
	for k, item in options do
		if not (type(item) == "function" or type(item) == "table" or typeof(item) == "Instance") then
			continue
		end

		options[k] = nil
	end
end

local function diagnose(p, code: string, result, frame: number?) -- 9 equivalent calls inferred from this helper
	table.insert(p.Diagnostics, {
		Severity = "Warning",
		Code = code,
		Message = tostring(result),
		Frame = frame
	})
end

local function emit(data, p: string, ...)
	local listener = data._listeners[p]

	if not listener then
		return
	end

	for _, v in table.clone(listener) do
		if not (v.Connected and data.State ~= "Destroyed") then
			continue
		end

		local success, result = pcall(v.Callback, ...)

		if not success then
			diagnose(data, "ObserverFailed", result, data.Frame) -- inferred equivalent call
		end
	end
end

local function streamWindow(state, p: number): boolean -- 2 equivalent calls inferred from this helper
	local getStreamWindow = state.Options.GetStreamWindow

	if not getStreamWindow then
		return true
	end

	local streamWindow2 = getStreamWindow(p)

	if not streamWindow2 then
		return false
	end

	if streamWindow2 ~= state._streamClip then
		state._evaluator = Evaluator.New(streamWindow2)
		state._streamClip = streamWindow2
	end

	return true
end

local function setBuffering(state, streamBuffering: boolean) -- 4 equivalent calls inferred from this helper
	if state.StreamBuffering == streamBuffering then
		return
	end

	state.StreamBuffering = streamBuffering

	if streamBuffering then
		state._media:Update(state.Position, false, true, state.Speed)

		emit(state, "TimeChanged", state.Position, state.Frame)
	end
end

local function apply(state, flag: boolean?): boolean
	local frame = math.clamp(math.floor(state.Position * state.Clip.FrameRate), 0, state.Clip.Frames)

	if streamWindow(state, frame) then -- inferred equivalent call
		setBuffering(state, false) -- inferred equivalent call
		state.Frame = frame
		local evaluate = state._evaluator:Evaluate(frame, state.Options.VisualFrameRate)

		for _ = 1, #evaluate + 1 do
			local success, result = pcall(state._bindings.Apply, state._bindings, evaluate, frame)

			if success then
				break
			end

			state._bindings:DisableFailedTrack(result, frame)
		end

		state._media:Update(state.Position, state.State == "Playing", flag, state.Speed)
		state._updates += 1

		if state.Options.OnTimeChanged then
			local success, result = pcall(state.Options.OnTimeChanged, state.Position, frame)

			if not success then
				diagnose(state, "TimeObserverFailed", result, frame) -- inferred equivalent call
			end
		end

		emit(state, "TimeChanged", state.Position, frame)
		return true
	end

	setBuffering(state, true) -- inferred equivalent call
	return false
end

local function dispatch(data, cueFrame: number, p: number, epoch: number): boolean
	for _, v in data._cueEvaluator:RangeCues(cueFrame, p) do
		if data._epoch ~= epoch or data.State ~= "Playing" then
			return false
		end

		local evaluate, v2 = Conditions.Evaluate(v.When == nil or v.When, data.Options.Flags or {})

		if evaluate then
			local success, result = pcall(data._bindings.Dispatch, data._bindings, v)

			if not success then
				diagnose(data, "CueDispatchFailed", result, v.Frame) -- inferred equivalent call
				result = nil
			end

			if data.Options.OnCue then
				local success2, result2 = pcall(data.Options.OnCue, v, result)

				if not success2 then
					diagnose(data, "CueObserverFailed", result2, v.Frame) -- inferred equivalent call
				end
			end

			emit(data, "Cue", v, result)
		else
			for _, v3 in v2 do
				table.insert(data.Diagnostics, v3)
			end
		end
	end

	return data._epoch == epoch and data.State == "Playing"
end

local function anchor(state) -- 10 equivalent calls inferred from this helper
	state._anchorClock = state._clock()
	state._anchorPosition = state.Position
end

local function playbackRange(p) -- 2 equivalent calls inferred from this helper
	return p.Clip.PlaybackStartFrame / p.Clip.FrameRate, p.Clip.PlaybackEndFrame / p.Clip.FrameRate
end

local function acquire(data)
	local success, result = pcall(function()
		data._media:ValidateSpeed(data.Speed)
		data._media.Speed = data.Speed
		data._media:Acquire()
		data._bindings:Capture()

		if not data.Options.ManualStep then
			Scheduler.Add(data)
		end
	end)

	if not success then
		Scheduler.Remove(data)
		data._bindings:Release(true)
		data._media:Release(true)
		error(result, 0)
	end
end

function Player.New(clip, options)
	for _, diagnostic in clip.Diagnostics do
		assert(diagnostic.Severity ~= "Error", `{diagnostic.Code}: {diagnostic.Message}`)
	end

	local clone = table.clone(options or {})
	local visualFrameRate = clone.VisualFrameRate
	local v

	if visualFrameRate == nil then
		v = true
	else
		v = finite(visualFrameRate) -- inferred equivalent call

		if v then
			if visualFrameRate > 0 then
				v = clip.FrameRate / visualFrameRate % 1 == 0
			else
				v = false
			end
		end
	end

	assert(v, "VisualFrameRate must divide the source frame rate")

	assert(clone.FinalizeCamera == nil or type(clone.FinalizeCamera) == "boolean", "FinalizeCamera must be a boolean")

	local playbackSpeed = clone.PlaybackSpeed or 1
	assert(finite(playbackSpeed) and playbackSpeed > 0, "PlaybackSpeed must be positive and finite") -- inferred equivalent call
	local clone2 = table.clone(clip.Diagnostics)
	local bindings = nil
	local media = Media.New(clip, {
		ResolveTarget = function(p)
			return bindings and bindings.Targets[p]
		end,
		BindMedia = clone.BindMedia,
		SetSoundtrackMuted = clone.SetSoundtrackMuted,
		Flags = clone.Flags,
		Speed = playbackSpeed,
		DriftTolerance = clone.MediaDriftTolerance
	}, clone2)

	local success, result = pcall(media.ValidateSpeed, media, playbackSpeed)

	if not success then
		media:Destroy()
		error(result, 0)
	end

	bindings = Bindings.New(clip, clone, clone2)
	local object = setmetatable({
		Clip = clip,
		Options = clone,
		Position = 0,
		Frame = 0,
		Duration = clip.Frames / clip.FrameRate,
		Speed = playbackSpeed,
		Looped = clip.Looped,
		State = "Stopped",
		Diagnostics = clone2,
		_bindings = bindings,
		_evaluator = Evaluator.New(clip),
		_cueEvaluator = Evaluator.New(clip),
		_streamClip = nil,
		StreamBuffering = false,
		_media = media,
		_listeners = {},
		_clock = clone.Clock or os.clock,
		_anchorClock = 0,
		_anchorPosition = 0,
		_epoch = 0,
		_cueFrame = -1,
		_updates = 0,
		_updating = false
	}, Player)
	anchor(object) -- inferred equivalent call
	return object
end

function Player:On(p: string, callback)
	assert(self.State ~= "Destroyed", "Player has been destroyed")
	assert(
		p == "Cue" or p == "TimeChanged" or p == "StateChanged" or p == "Completed" or p == "Looped",
		`Unknown player event {p}`
	)

	local v = self._listeners[p]

	if not v then
		v = {}
		self._listeners[p] = v
	end

	local v2 = {
		Connected = true,
		Callback = callback,
		Disconnect = function(p2)
			p2.Connected = false
			local index = table.find(v, p2)

			if index then
				table.remove(v, index)
			end
		end
	}

	table.insert(v, v2)
	return v2
end

function Player:Play(value: number?)
	assert(self.State ~= "Destroyed", "Player has been destroyed")

	if self.State == "Playing" and value == nil then
		return
	end

	local position, v = playbackRange(self) -- inferred equivalent call
	local v2

	if self.Clip.Profile == "Moon34000" then
		v2 = self.Clip.LoopRegionStart ~= nil
	else
		v2 = false
	end

	if value == nil then
		if self.State == "Completed" then
			self.Position = position
			self._cueFrame = math.floor(position * self.Clip.FrameRate) - 1
		end
	else
		assert(finite(value), "Start time must be finite") -- inferred equivalent call
		self.Position = math.clamp(value, 0, self.Duration)
		self._cueFrame = self.Position == 0 and -1 or math.floor(self.Position * self.Clip.FrameRate)
	end

	if v2 and (self.Position < position or v <= self.Position) then
		self.Position = position
		self._cueFrame = math.floor(position * self.Clip.FrameRate) - 1
	end

	acquire(self)
	self._epoch += 1
	local epoch = self._epoch
	self.State = "Playing"
	anchor(self) -- inferred equivalent call
	local v3 = apply(self, true)
	emit(self, "StateChanged", self.State)

	if v3 and self._cueFrame < self.Frame and (position < v or not v2) then
		local cueFrame = self._cueFrame
		self._cueFrame = self.Frame
		dispatch(self, cueFrame, self.Frame, epoch)
	end

	if v == position and self._epoch == epoch and self.State == "Playing" then
		if v2 then
			self._cueFrame = self.Frame
		end

		self:_Advance(position)
	end
end

function Player:Pause()
	if self.State ~= "Playing" then
		return
	end

	self._epoch += 1
	self.State = "Paused"
	anchor(self) -- inferred equivalent call
	self._media:Update(self.Position, false, false, self.Speed)
	emit(self, "StateChanged", self.State)
end

function Player:Stop(flag: boolean?)
	if
		self.State == "Destroyed"
		or self.State == "Stopped" and not (self._bindings.Captured or self._media.Acquired)
	then
		return
	end

	self._epoch += 1
	Scheduler.Remove(self)
	local bindings = self._bindings
	local v

	if flag == nil then
		v = self.Options.RestoreDefaults ~= false
	else
		v = flag
	end

	bindings:Release(v)

	local media = self._media

	if flag == nil then
		flag = self.Options.RestoreDefaults ~= false
	end

	media:Release(flag)

	self.State = "Stopped"
	self.Position = 0
	self.Frame = 0
	self._cueFrame = -1
	self._evaluator:Reset()
	self._cueEvaluator:Reset()
	self.StreamBuffering = false
	anchor(self) -- inferred equivalent call
	emit(self, "StateChanged", self.State)
end

function Player:Seek(value: number)
	assert(self.State ~= "Destroyed", "Player has been destroyed")
	assert(finite(value), "Seek time must be finite") -- inferred equivalent call
	acquire(self)
	self._epoch += 1
	self.Position = math.clamp(value, 0, self.Duration)
	self._cueFrame = math.floor(self.Position * self.Clip.FrameRate)
	local v

	if self.State == "Stopped" or self.State == "Completed" then
		self.State = "Paused"
		v = true
	else
		v = false
	end

	anchor(self) -- inferred equivalent call
	apply(self, true)

	if v and self.State == "Paused" then
		emit(self, "StateChanged", self.State)
	end
end

function Player:SeekFrame(value: number)
	assert(finite(value), "Seek frame must be finite") -- inferred equivalent call
	self:Seek(value / self.Clip.FrameRate)
end

function Player:SetSpeed(speed: number)
	assert(self.State ~= "Destroyed", "Player has been destroyed")
	assert(finite(speed) and speed > 0, "Playback speed must be positive and finite") -- inferred equivalent call
	self._media:ValidateSpeed(speed)
	self.Speed = speed
	self._media.Speed = speed
	anchor(self) -- inferred equivalent call

	if self._media.Acquired then
		self._media:Update(self.Position, self.State == "Playing" and not self.StreamBuffering, false, speed)
	end
end

function Player:_Advance(value: number)
	local epoch = self._epoch
	local v, v2 = playbackRange(self) -- inferred equivalent call
	local v3 = v2 - v
	local v4 = math.clamp(value, v, v2)

	if self.Looped and v3 > 0 and v2 <= value then
		v4 = v + (value - v) % v3
	end

	if streamWindow(self, math.floor(v4 * self.Clip.FrameRate)) then -- inferred equivalent call
		setBuffering(self, false) -- inferred equivalent call
		local v5 = self.Looped

		if v5 then
			if v3 > 0 then
				v5 = v2 <= value
			else
				v5 = false
			end
		end

		if value < v then
			self._cueFrame = math.floor(v * self.Clip.FrameRate) - 1
			value = v
		end

		if self.Looped and v3 > 0 then
			while v2 <= value do
				local v6

				if self.Clip.Profile == "Moon34000" then
					v6 = self.Clip.Frames
				else
					v6 = self.Clip.PlaybackEndFrame
				end

				if not dispatch(self, self._cueFrame, v6, epoch) then
					return
				end

				value -= v3
				self._cueFrame = self.Clip.Profile == "Moon34000" and -1 or math.floor(v * self.Clip.FrameRate) - 1
				emit(self, "Looped")

				if self._epoch ~= epoch or self.State ~= "Playing" then
					return
				end
			end
		end

		self.Position = math.clamp(value, v, v2)
		apply(self, v5)

		if not dispatch(self, self._cueFrame, self.Frame, epoch) then
			return
		end

		self._cueFrame = self.Frame

		if v2 <= value and (not self.Looped or v3 == 0) then
			self.State = "Completed"
			self._epoch += 1
			self._media:Release(self.Options.RestoreDefaults ~= false)

			if not self.Options.HoldOnComplete then
				Scheduler.Remove(self)
				self._bindings:Release(self.Options.RestoreDefaults ~= false)
			end

			emit(self, "StateChanged", self.State)
			emit(self, "Completed")
		end
	else
		setBuffering(self, true) -- inferred equivalent call
		anchor(self) -- inferred equivalent call
	end
end

function Player:Step(value: number)
	assert(finite(value) and value >= 0, "Step delta must be nonnegative and finite") -- inferred equivalent call

	if self.State ~= "Playing" then
		return
	end

	assert(not self._updating, "A player update cannot recursively step itself")
	self._updating = true
	local success, result = pcall(self._Advance, self, self.Position + value * self.Speed)
	self._updating = false
	anchor(self) -- inferred equivalent call

	if not success then
		self:Stop()
		diagnose(self, "PlaybackFailed", result, self.Frame) -- inferred equivalent call
	end
end

function Player:_Tick()
	if self.State == "Playing" then
		local clock = self._clock()
		local v = self._anchorPosition + math.max(0, clock - self._anchorClock) * self.Speed

		if self._updating then
			return
		end

		self._updating = true
		local success, result = pcall(self._Advance, self, v)
		self._updating = false

		if success then
			if self.Looped and self.Clip.PlaybackEndFrame / self.Clip.FrameRate <= v then
				anchor(self) -- inferred equivalent call
			end
		else
			self:Stop()
			diagnose(self, "PlaybackFailed", result, self.Frame) -- inferred equivalent call
		end
	else
		local success, result = pcall(function()
			if self.StreamBuffering and apply(self, true) then
				anchor(self) -- inferred equivalent call
			end

			self._bindings:UpdateCameras()
		end)

		if success and self._media.Acquired then
			success, result = pcall(self._media.Update, self._media, self.Position, false, false, self.Speed)
		end

		if not success then
			self:Stop()
			diagnose(self, "CameraUpdateFailed", result, self.Frame) -- inferred equivalent call
		end
	end
end

function Player:_FinalizeCamera()
	if not self.Options.FinalizeCamera or self.State == "Destroyed" then
		return
	end

	local success, result = pcall(self._bindings.ReapplyCameraOutput, self._bindings)

	if not success then
		self:Stop()
		diagnose(self, "CameraOutputFailed", result, self.Frame) -- inferred equivalent call
	end
end

function Player:_Neutralize()
	local success, result = pcall(self._bindings.Neutralize, self._bindings)

	if not success then
		diagnose(self, "RigNeutralizeFailed", result, self.Frame) -- inferred equivalent call
		self:Stop()
	end
end

function Player:ReplaceTarget(p: string, p2, flag: boolean?)
	assert(self.State ~= "Destroyed", "Player has been destroyed")
	self._bindings:ReplaceTarget(p, p2, flag)
	self._media:ReplaceTarget(p, p2)

	if self._bindings.Captured then
		apply(self)
	end
end

function Player:SetCameraEnabled(flag: boolean)
	self._bindings:SetCameraEnabled(flag)
end

function Player:SetPropertyLocked(p, p2: string, flag: boolean)
	self._bindings:SetPropertyLocked(p, p2, flag)
end

function Player:GetElements()
	return self._bindings:GetElements()
end

function Player:GetDiagnostics()
	return table.clone(self.Diagnostics)
end

function Player:ClearDiagnostics()
	table.clear(self.Diagnostics)
	table.clear(self._media.Seen)
end

function Player:Inspect()
	local clones = {}
	local clones2 = {}
	local clones3 = {}

	for _, target in self.Clip.Targets do
		local clone = table.clone(target)
		clone.Instance = self._bindings.Targets[target.Id]
		table.insert(clones, clone)
	end

	for _, track in self.Clip.Tracks do
		local clone = table.clone(track)
		clone.Sample = nil
		local v = self._bindings.ByTrackId[track.Id]
		clone.Target = v and v.Target
		table.insert(clones2, clone)
	end

	for _, cue in self.Clip.Cues do
		local clone = table.clone(cue)
		clone.Target = self._bindings.Targets[cue.TargetId]
		table.insert(clones3, clone)
	end

	return {
		Name = self.Clip.Name,
		Profile = self.Clip.Profile,
		FrameRate = self.Clip.FrameRate,
		VisualFrameRate = self.Options.VisualFrameRate or self.Clip.FrameRate,
		Frames = self.Clip.Frames,
		Duration = self.Duration,
		WorldTransform = self.Options.WorldTransform or CFrame.identity,
		LoopRegionStart = self.Clip.LoopRegionStart,
		LoopRegionEnd = self.Clip.LoopRegionEnd,
		PlaybackStartFrame = self.Clip.PlaybackStartFrame,
		PlaybackEndFrame = self.Clip.PlaybackEndFrame,
		Targets = clones,
		Tracks = clones2,
		Cues = clones3,
		Media = self.Clip.Media,
		MediaPlayback = self._media:GetSnapshot(),
		StreamTimeline = self.Clip.Metadata and self.Clip.Metadata.Stream and self.Clip.Metadata.Stream.TimelineLanes,
		StreamKeyCount = self.Clip.Metadata and self.Clip.Metadata.Stream and self.Clip.Metadata.Stream.KeyCount,
		Diagnostics = self:GetDiagnostics()
	}
end

function Player.SampleFrame(p, value: number)
	assert(finite(value), "Sample frame must be finite") -- inferred equivalent call

	local getStreamSampleWindow = p.Options.GetStreamSampleWindow or p.Options.GetStreamWindow
	local v

	if getStreamSampleWindow then
		v = getStreamSampleWindow(value)
	else
		v = p.Clip
	end

	if v then
		return (Evaluator.New(v):Evaluate(value, p.Options.VisualFrameRate))
	end

	return {}
end

function Player:GetPoseSnapshot()
	return self._bindings:GetPoseSnapshot()
end

function Player:GetCameraSnapshot()
	return self._bindings:GetCameraSnapshot()
end

function Player:GetMediaSnapshot()
	return self._media:GetSnapshot()
end

function Player:GetStats()
	local stats = {
		TrackCount = #self.Clip.Tracks,
		KeyCount = 0,
		CueCount = 0,
		MediaCount = 0,
		TargetCount = 0,
		Updates = 0,
		PropertyWrites = 0,
		SourceFrame = 0,
		VisualFrameRate = 0,
		Position = 0,
		State = 0,
		StreamBuffering = 0,
		FinalizeCamera = 0
	}
	local keyCount

	if self.Clip.Metadata and self.Clip.Metadata.Stream then
		keyCount = self.Clip.Metadata.Stream.KeyCount or self.Clip.KeyCount
	else
		keyCount = self.Clip.KeyCount
	end

	stats.KeyCount = keyCount

	stats.CueCount = #self.Clip.Cues
	stats.MediaCount = #self.Clip.Media
	stats.TargetCount = #self.Clip.Targets
	stats.Updates = self._updates
	stats.PropertyWrites = self._bindings.Writes
	stats.SourceFrame = self.Frame
	stats.VisualFrameRate = self.Options.VisualFrameRate or self.Clip.FrameRate
	stats.Position = self.Position
	stats.State = self.State
	stats.StreamBuffering = self.StreamBuffering
	stats.FinalizeCamera = self.Options.FinalizeCamera == true
	return stats
end

function Player:Destroy()
	if self.State == "Destroyed" then
		return
	end

	self.State = "Destroyed"
	self._epoch += 1
	Scheduler.Remove(self)
	local restoreDefaults = self.Options.RestoreDefaults ~= false
	self._bindings:Destroy(restoreDefaults)
	self._media:Release(restoreDefaults)
	self._media:Destroy()

	for _, list in self._listeners do
		for _, item in list do
			item.Connected = false
			item.Callback = emptyCallback
			item.Disconnect = disconnectedListener
		end

		table.clear(list)
	end

	table.clear(self._listeners)
	detachOptions(self.Options)
	detachOptions(self._media.Options)
	self._clock = os.clock
	self._evaluator:Reset()
end

return Player