local Conditions = require(script.Parent.Conditions)
require(script.Parent.Types)

local Media = {}
Media.__index = Media

local function finite(value): boolean -- 5 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function diagnose(p, p2, code: string, message: string)
	local v = not p2 and "" or p2.Descriptor.Id
	local v2 = code .. ":" .. v .. ":" .. message

	if p.Seen[v2] then
		return
	end

	p.Seen[v2] = true
	table.insert(p.Diagnostics, {
		Severity = "Error",
		Code = code,
		Message = message,
		TargetId = p2 and p2.Descriptor.TargetId,
		Path = not p2 and "Media" or `Media[{v}]`
	})
end

local function releaseEntry(p, entry, flag: boolean) -- 4 equivalent calls inferred from this helper
	local adapter = entry.Adapter
	entry.Adapter = nil
	entry.Target = nil
	entry.Loaded = false
	entry.Playing = false
	entry.ActualPosition = nil
	entry.DriftSeconds = nil
	entry.AppliedSpeed = nil
	entry.LastHardSeekPosition = nil

	if adapter then
		local success, result = pcall(adapter.Release, flag)

		if not success then
			diagnose(p, entry, "MediaReleaseFailed", tostring(result))
		end
	end
end

local function setMuted(state, muted: boolean)
	if state.Muted == muted then
		return
	end

	local setSoundtrackMuted = state.Options.SetSoundtrackMuted

	if setSoundtrackMuted then
		local success, result = pcall(setSoundtrackMuted, muted)

		if not success then
			local message = tostring(result)
			local v = "SoundtrackMuteFailed" .. ":" .. "" .. ":" .. message

			if state.Seen[v] then
				return
			end

			state.Seen[v] = true
			table.insert(state.Diagnostics, {
				Severity = "Error",
				Code = "SoundtrackMuteFailed",
				Message = message,
				TargetId = nil,
				Path = "Media"
			})

			return
		end
	end

	state.Muted = muted
end

local function nativeSound(data, sound)
	local v = sound == nil

	if sound then
		assert(sound:IsA("Sound"), `Sound media {data.Id} requires a Sound target`)
	else
		sound = Instance.new("Sound")
		sound.Name = "MoonliteV3_" .. data.Id
		sound.Parent = game:GetService("SoundService")
	end

	local v2 = {
		Asset = sound.SoundId,
		Volume = sound.Volume,
		Looped = sound.Looped,
		Position = sound.TimePosition,
		Speed = sound.PlaybackSpeed,
		Playing = sound.IsPlaying
	}

	local flag = false
	local v3 = {
		IsLoaded = function()
			return sound.IsLoaded
		end,
		GetPosition = function()
			return sound.TimePosition
		end,
		SetPosition = function(timePosition)
			sound.TimePosition = timePosition
		end,
		GetDuration = function()
			return sound.TimeLength
		end,
		SetSpeed = function(playbackSpeed)
			sound.PlaybackSpeed = playbackSpeed
		end,
		SetPlaying = function(p)
			if p and not sound.IsPlaying then
				sound:Resume()
			elseif not p and sound.IsPlaying then
				sound:Pause()
			end
		end,
		Release = function(self)
			if flag then
				return
			end

			flag = true

			if v then
				sound:Destroy()
				return
			end

			sound:Pause()

			if self then
				sound.SoundId = v2.Asset
				local v3 = sound
				local v4 = sound
				local volume = v2.Volume
				local looped = v2.Looped
				v3.Volume = volume
				v4.Looped = looped
				local v5 = sound
				local v6 = sound
				local speed = v2.Speed
				local position = v2.Position
				v5.PlaybackSpeed = speed
				v6.TimePosition = position

				if v2.Playing then
					sound:Resume()
				end
			end
		end
	}

	local success, result = pcall(function()
		sound:Pause()
		sound.SoundId = data.AssetId
		sound.Looped = data.Looped == true

		if data.Volume ~= nil then
			sound.Volume = data.Volume
		end
	end)

	if not success then
		pcall(v3.Release, true)
		error(result, 0)
	end

	return v3
end

local function nativeVideo(data, videoFrame)
	assert(
		videoFrame and videoFrame:IsA("VideoFrame"),
		`Video media {data.Id} requires a VideoFrame target or BindMedia host`
	)

	local v = {
		Asset = videoFrame.Video,
		Volume = videoFrame.Volume,
		Looped = videoFrame.Looped,
		Position = videoFrame.TimePosition,
		Playing = videoFrame.Playing
	}

	local flag = false
	local v2 = {
		IsLoaded = function()
			return videoFrame.IsLoaded
		end,
		GetPosition = function()
			return videoFrame.TimePosition
		end,
		SetPosition = function(timePosition)
			videoFrame.TimePosition = timePosition
		end,
		GetDuration = function()
			return videoFrame.TimeLength
		end,
		SetPlaying = function(p)
			if p and not videoFrame.Playing then
				videoFrame:Play()
			elseif not p and videoFrame.Playing then
				videoFrame:Pause()
			end
		end,
		Release = function(self)
			if flag then
				return
			end

			flag = true
			videoFrame:Pause()

			if self then
				videoFrame.Video = v.Asset
				local volume = v.Volume
				local looped = v.Looped
				videoFrame.Volume = volume
				videoFrame.Looped = looped
				videoFrame.TimePosition = v.Position

				if v.Playing then
					videoFrame:Play()
				end
			end
		end
	}

	local success, result = pcall(function()
		videoFrame:Pause()
		videoFrame.Video = data.AssetId
		videoFrame.Looped = data.Looped == true

		if data.Volume ~= nil then
			videoFrame.Volume = data.Volume
		end
	end)

	if not success then
		pcall(v2.Release, true)
		error(result, 0)
	end

	return v2
end

function Media.BindNative(p, p2)
	if p.Kind == "Sound" then
		return nativeSound(p, p2)
	end

	return nativeVideo(p, p2)
end

local function bind(object, entry, p)
	local descriptor = entry.Descriptor
	local v = object.Options.BindMedia and object.Options.BindMedia(descriptor, p)

	if not v then
		assert(not descriptor.Fullscreen, `Fullscreen video {descriptor.Id} requires a BindMedia UI host`)

		assert(descriptor.Fit == nil, `Media layout {descriptor.Id}.Fit requires a BindMedia UI host`)

		v = Media.BindNative(descriptor, p)
	end

	for _, v2 in { "IsLoaded", "GetPosition", "SetPosition", "SetPlaying", "Release" } do
		if type(v[v2]) == "function" then
			continue
		end

		if type(v.Release) == "function" then
			pcall(v.Release, true)
		end

		error(`Media adapter {descriptor.Id} is missing {v2}()`, 0)
	end

	return v
end

function Media.New(clip, options, options2)
	local clone = table.clone(options or {})
	local driftTolerance = clone.DriftTolerance or 0.1
	assert(finite(driftTolerance) and driftTolerance >= 0, "Media DriftTolerance must be finite and nonnegative") -- inferred equivalent call

	clone.DriftTolerance = driftTolerance
	local entries = {}

	for _, descriptor in clip.Media do
		table.insert(entries, {
			Descriptor = descriptor,
			Enabled = false,
			Failed = false,
			Loaded = false,
			Playing = false,
			Expected = 0,
			HardSeeks = 0,
			State = "Idle"
		})
	end

	return (setmetatable({
		Clip = clip,
		Options = clone,
		Diagnostics = options2 or {},
		Entries = entries,
		Overrides = {},
		Seen = {},
		Acquired = false,
		Destroyed = false,
		Muted = false,
		Playing = false,
		Speed = clone.Speed or 1
	}, Media))
end

function Media:ValidateSpeed(value: number)
	assert(finite(value) and value > 0, "Media speed must be positive and finite") -- inferred equivalent call

	if value == 1 then
		return
	end

	for _, entry in self.Entries do
		local v

		if self.Acquired then
			v = entry.Enabled
		else
			v = Conditions.Evaluate(entry.Descriptor.When, self.Options.Flags or {})
		end

		if not (v and entry.Descriptor.Kind == "Video") then
			continue
		end

		local formatted = `Video media {entry.Descriptor.Id} requires playback speed 1; VideoFrame does not support playback-rate changes`
		diagnose(self, entry, "VideoPlaybackSpeedUnsupported", formatted)
		error(formatted, 0)
	end
end

function Media:Acquire()
	assert(not self.Destroyed, "Media manager has been destroyed")

	if self.Acquired then
		return
	end

	for _, entry in self.Entries do
		local evaluate, v = Conditions.Evaluate(entry.Descriptor.When, self.Options.Flags or {})

		for _, v2 in v do
			diagnose(self, entry, v2.Code, v2.Message)
		end

		entry.Enabled = evaluate
		entry.Failed = false
		entry.State = evaluate and "Scheduled" or "Disabled"

		if evaluate and entry.Descriptor.StartFrame == entry.Descriptor.EndFrame then
			entry.Failed = true
			entry.State = "Failed"
			diagnose(
				self,
				entry,
				"EmptyMediaInterval",
				`Media {entry.Descriptor.Id} requires EndFrame greater than StartFrame`
			)
		end

		if not evaluate or not entry.Descriptor.MuteSoundtrack or self.Options.SetSoundtrackMuted then
			continue
		end

		entry.Failed = true
		entry.State = "Failed"
		diagnose(
			self,
			entry,
			"MissingSoundtrackMuteHost",
			`Media {entry.Descriptor.Id}.MuteSoundtrack requires SetSoundtrackMuted`
		)
	end

	self.Acquired = true
	local success, result = pcall(self.ValidateSpeed, self, self.Speed)

	if not success then
		self.Acquired = false
		error(result, 0)
	end
end

local function updateEntry(object, entry, lastHardSeekPosition: number, playing: boolean, flag: boolean, appliedSpeed: number)
	local adapter = entry.Adapter

	if appliedSpeed ~= 1 and not adapter.SetSpeed then
		error(`Media adapter {entry.Descriptor.Id} requires SetSpeed() for playback speed {appliedSpeed}`)
	end

	local isLoaded = adapter.IsLoaded()
	assert(type(isLoaded) == "boolean", "Media IsLoaded() must return a boolean")
	local descriptor = entry.Descriptor
	local expected = (descriptor.Offset or 0) + lastHardSeekPosition - descriptor.StartFrame / object.Clip.FrameRate
	entry.Expected = expected

	if isLoaded then
		local v = false

		if adapter.GetDuration then
			local duration = adapter.GetDuration()
			assert(finite(duration) and duration >= 0, "Media GetDuration() must return a finite nonnegative number") -- inferred equivalent call

			if duration > 0 then
				if descriptor.Looped then
					expected %= duration
				else
					v = duration <= expected
					expected = math.min(expected, duration)
				end
			end
		end

		local position = adapter.GetPosition()
		assert(finite(position) and position >= 0, "Media GetPosition() must return a finite nonnegative number") -- inferred equivalent call

		local v2 = not playing and 0.0001 or object.Options.DriftTolerance
		local driftSeconds = expected - position
		entry.ActualPosition = position
		entry.DriftSeconds = driftSeconds
		local v3 = flag or not entry.Loaded

		if descriptor.Kind == "Sound" and playing and not (v or v3) then
			local v4 = math.abs(driftSeconds)

			if adapter.SetSpeed then
				if
					v4 >= 0.3
					and (entry.LastHardSeekPosition == nil or lastHardSeekPosition - entry.LastHardSeekPosition >= 0.75)
				then
					v3 = true
				elseif v4 >= 0.02 then
					appliedSpeed += math.clamp(driftSeconds * 0.2, -appliedSpeed * 0.05, appliedSpeed * 0.05)
				end
			else
				v3 = v2 < v4
			end
		elseif descriptor.Kind == "Video" and playing and not flag then
			if not v3 then
				if math.abs(driftSeconds) >= math.max(v2, 0.25) then
					v3 = entry.LastHardSeekPosition == nil
						or lastHardSeekPosition < entry.LastHardSeekPosition
						or lastHardSeekPosition - entry.LastHardSeekPosition >= 0.75
				else
					v3 = false
				end
			end
		else
			v3 = v3 or v2 < math.abs(driftSeconds)
		end

		if v3 then
			adapter.SetPosition(expected)
			entry.LastHardSeekPosition = lastHardSeekPosition

			if playing and not flag and entry.Loaded then
				entry.HardSeeks += 1
			end
		end

		if adapter.SetSpeed and entry.AppliedSpeed ~= appliedSpeed then
			adapter.SetSpeed(appliedSpeed)
			entry.AppliedSpeed = appliedSpeed
		end

		local playing2 = playing and not v
		adapter.SetPlaying(playing2)
		entry.Expected = expected
		entry.Loaded = true
		entry.Playing = playing2
		entry.State = v and "Ended" or playing and "Playing" or "Paused"
	else
		entry.ActualPosition = nil
		entry.DriftSeconds = nil

		if adapter.SetSpeed and entry.AppliedSpeed ~= appliedSpeed then
			adapter.SetSpeed(appliedSpeed)
			entry.AppliedSpeed = appliedSpeed
		end

		adapter.SetPlaying(false)
		entry.Loaded = false
		entry.Playing = false
		entry.State = "Loading"
	end
end

function Media:Update(position: number, playing: boolean, flag: boolean?, p: number?)
	assert(not self.Destroyed, "Media manager has been destroyed")
	assert(self.Acquired, "Acquire media before updating it")
	assert(finite(position) and position >= 0, "Media position must be finite and nonnegative") -- inferred equivalent call
	local speed = p or self.Speed
	self:ValidateSpeed(speed)
	self.Position = position
	self.Playing = playing
	self.Speed = speed

	if #self.Entries == 0 then
		return
	end

	local set = {}
	local count = 0
	local entrySet = {}
	local v = {}

	for _, entry in self.Entries do
		if not entry.Enabled or entry.Failed then
			continue
		end

		local descriptor = entry.Descriptor
		local v2

		if descriptor.StartFrame / self.Clip.FrameRate <= position then
			v2 = position < descriptor.EndFrame / self.Clip.FrameRate
		else
			v2 = false
		end

		if v2 then
			local success, result = pcall(function()
				return descriptor.TargetId
					and (self.Overrides[descriptor.TargetId] or self.Options.ResolveTarget and self.Options.ResolveTarget(descriptor.TargetId))
			end)

			if success then
				if descriptor.TargetId and not result then
					entry.State = "MissingTarget"
					diagnose(
						self,
						entry,
						"MissingMediaTarget",
						`Media {descriptor.Id} target {descriptor.TargetId} did not resolve`
					)
				elseif result and set[result] then
					entry.State = "Blocked"
					diagnose(
						self,
						entry,
						"MediaTargetOverlap",
						`Media {descriptor.Id} overlaps another active descriptor on the same target`
					)
				else
					if descriptor.Kind == "Video" then
						if count >= 2 then
							entry.State = "Blocked"
							diagnose(
								self,
								entry,
								"VideoCapacityExceeded",
								`Media {descriptor.Id} exceeds the two-active-video limit`
							)
							continue
						end

						count += 1
					end

					entrySet[entry] = true

					if result then
						v[entry] = result
						set[result] = true
					end
				end
			else
				entry.State = "MissingTarget"
				diagnose(self, entry, "MediaTargetResolutionFailed", tostring(result))
			end
		else
			entry.State = "Scheduled"
		end
	end

	for _, entry in self.Entries do
		if entry.Adapter and (not entrySet[entry] or entry.Target ~= v[entry]) then
			releaseEntry(self, entry, true) -- inferred equivalent call
		end
	end

	local muted = false

	for _, entry in self.Entries do
		if not entrySet[entry] then
			continue
		end

		local success, result = pcall(function()
			if not entry.Adapter then
				entry.Adapter = bind(self, entry, v[entry])
				entry.Target = v[entry]
			end

			updateEntry(self, entry, position, playing, flag == true, speed)
		end)

		if success then
			if entry.Descriptor.MuteSoundtrack then
				muted = true
			end
		else
			entry.Failed = true
			entry.State = "Failed"
			diagnose(self, entry, "MediaPlaybackFailed", `Media {entry.Descriptor.Id}: {tostring(result)}`)
			releaseEntry(self, entry, true) -- inferred equivalent call
		end
	end

	if self.Muted == muted then
		return
	end

	local setSoundtrackMuted = self.Options.SetSoundtrackMuted

	if setSoundtrackMuted then
		local success, result = pcall(setSoundtrackMuted, muted)

		if not success then
			local message = tostring(result)
			local v2 = "SoundtrackMuteFailed" .. ":" .. "" .. ":" .. message

			if self.Seen[v2] then
				return
			end

			self.Seen[v2] = true
			table.insert(self.Diagnostics, {
				Severity = "Error",
				Code = "SoundtrackMuteFailed",
				Message = message,
				TargetId = nil,
				Path = "Media"
			})

			return
		end
	end

	self.Muted = muted
end

function Media:Release(flag: boolean?)
	for _, entry in self.Entries do
		releaseEntry(self, entry, flag ~= false) -- inferred equivalent call
		entry.State = "Idle"
	end

	if self.Muted ~= false then
		local setSoundtrackMuted = self.Options.SetSoundtrackMuted

		if setSoundtrackMuted then
			local success, result = pcall(setSoundtrackMuted, false)

			if success then
				self.Muted = false
			else
				local message = tostring(result)
				local v = "SoundtrackMuteFailed" .. ":" .. "" .. ":" .. message

				if not self.Seen[v] then
					self.Seen[v] = true
					table.insert(self.Diagnostics, {
						Severity = "Error",
						Code = "SoundtrackMuteFailed",
						Message = message,
						TargetId = nil,
						Path = "Media"
					})
				end
			end
		else
			self.Muted = false
		end
	end

	self.Acquired = false
	self.Playing = false
	self.Position = nil
end

function Media:ReplaceTarget(p: string, p2)
	assert(not self.Destroyed, "Media manager has been destroyed")
	self.Overrides[p] = p2

	for _, entry in self.Entries do
		if entry.Descriptor.TargetId ~= p then
			continue
		end

		releaseEntry(self, entry, true) -- inferred equivalent call
		entry.Failed = false
	end

	if self.Acquired and self.Position then
		self:Update(self.Position, self.Playing, true, self.Speed)
	end
end

function Media.GetSnapshot(p)
	local snapshot = {}

	for _, entry in p.Entries do
		table.insert(snapshot, {
			Id = entry.Descriptor.Id,
			Kind = entry.Descriptor.Kind,
			TargetId = entry.Descriptor.TargetId,
			AssetId = entry.Descriptor.AssetId,
			State = entry.State,
			Enabled = entry.Enabled,
			Active = entry.Adapter ~= nil,
			Loaded = entry.Loaded,
			Playing = entry.Playing,
			ExpectedPosition = entry.Expected,
			ActualPosition = entry.ActualPosition,
			DriftSeconds = entry.DriftSeconds,
			HardSeeks = entry.HardSeeks,
			PlaybackSpeed = entry.AppliedSpeed
		})
	end

	return snapshot
end

function Media:Destroy()
	if self.Destroyed then
		return
	end

	self:Release(true)
	table.clear(self.Overrides)
	self.Destroyed = true
end

return Media