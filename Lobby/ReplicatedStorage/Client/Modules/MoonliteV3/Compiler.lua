local Document = require(script.Parent.Document)
local Easing = require(script.Parent.Easing)
local Interpolation = require(script.Parent.Interpolation)
require(script.Parent.Types)

local Compiler = {}

local function finite(value): boolean -- 8 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function copy(items)
	if type(items) ~= "table" then
		return items
	end

	local result = {}

	for k, item in items do
		result[k] = copy(item)
	end

	return result
end

local function freeze(list)
	if type(list) ~= "table" or table.isfrozen(list) then
		return
	end

	for _, item in list do
		freeze(item)
	end

	table.freeze(list)
end

local function addError(list, code: string, message: string, p, frame: number?) -- 6 equivalent calls inferred from this helper
	local targetId

	if p then
		targetId = p.TargetId
	end

	local trackId

	if p then
		trackId = p.Id
	end

	table.insert(list, {
		Severity = "Error",
		Code = code,
		Message = message,
		TargetId = targetId,
		TrackId = trackId,
		Frame = frame
	})
end

local function locate(clone, value: number, p: number?)
	local v = #clone

	if p and p >= 1 and p <= v and clone[p].Frame <= value then
		if p == v or value < clone[p + 1].Frame then
			return p
		end

		if p + 1 == v or value < clone[p + 2].Frame then
			return p + 1
		end
	end

	local v2 = 1

	while v2 <= v do
		local v3 = math.floor((v2 + v) / 2)

		if clone[v3].Frame <= value then
			v2 = v3 + 1
		else
			v = v3 - 1
		end
	end

	return v
end

local function compileTrack(track, profile, list)
	local result = {}

	for k, v in track do
		if k ~= "Keys" then
			result[k] = copy(v)
		end
	end

	local kind = track.Kind
	local keys = {}

	for _, key in track.Keys do
		if finite(key.Frame) then -- inferred equivalent call
			table.insert(keys, (copy(key)))
		else
			local targetId

			if track then
				targetId = track.TargetId
			end

			local trackId

			if track then
				trackId = track.Id
			end

			table.insert(list, {
				Severity = "Error",
				Code = "InvalidKeyFrame",
				Message = "Key frame must be finite",
				TargetId = targetId,
				TrackId = trackId,
				Frame = nil
			})
		end
	end

	table.sort(keys, function(a, b): boolean
		return a.Frame < b.Frame
	end)

	for i = 2, #keys do
		if keys[i].Frame == keys[i - 1].Frame then
			addError(list, "DuplicateKeyFrame", "Keys cannot share a frame on one track", track, keys[i].Frame) -- inferred equivalent call
		end
	end

	local default = track.Default

	if track.Kind == "Motor" and profile == "Moonlite2" then
		if typeof(default) == "CFrame" then
			for _, v in keys do
				if typeof(v.Value) == "CFrame" then
					v.Value = v.Value:Inverse() * default
				else
					addError(list, "InvalidMotorValue", "Motor keys must contain CFrames", track, v.Frame) -- inferred equivalent call
				end
			end
		else
			local targetId

			if track then
				targetId = track.TargetId
			end

			local trackId

			if track then
				trackId = track.Id
			end

			table.insert(list, {
				Severity = "Error",
				Code = "MissingMotorDefault",
				Message = "Motor keys require a saved C1 default",
				TargetId = targetId,
				TrackId = trackId,
				Frame = nil
			})
		end

		result.Property = "Transform"
		result.Default = CFrame.identity
		result.HasDefault = true
	elseif track.Kind == "Bone" and profile == "Moonlite2" then
		result.Default = CFrame.identity
		result.HasDefault = true
	end

	result.Keys = keys
	local clone = table.clone(keys)

	if kind ~= "Action" and result.HasDefault and (#clone == 0 or clone[1].Frame > 0) then
		table.insert(clone, 1, { Frame = 0, Value = result.Default })
	end

	local v = {}
	local v2 = {}

	for k, v3 in clone do
		local v4, message = Easing.Get(v3.Ease)

		if message then
			addError(list, "UnsupportedEasing", message, track, v3.Frame) -- inferred equivalent call
		end

		if v4 then
			v[k] = v4
		end

		if track.Kind == "Motor" and profile == "Moon34000" then
			if typeof(v3.Value) == "CFrame" and typeof(default) == "CFrame" then
				v2[k] = function(p, p2, p3)
					return Interpolation.MotorC1(p, p2, p3, default)
				end
			else
				addError( -- inferred equivalent call
					list,
					"InvalidMotorValue",
					"Motor keys and saved default must contain CFrames",
					track,
					v3.Frame
				)
			end
		else
			local v5, message2 = Interpolation.Get(v3.Value, profile)

			if message2 then
				addError(list, "UnsupportedValue", message2, track, v3.Frame) -- inferred equivalent call
			end

			if v5 then
				v2[k] = v5
			end
		end

		local v5 = clone[k + 1]

		if not (v5 and kind ~= "Action" and v3.Value ~= nil and v5.Value ~= nil) then
			continue
		end

		if typeof(v3.Value) == typeof(v5.Value) then
			continue
		end

		addError(list, "MixedValueTypes", "A segment cannot interpolate different value types", track, v3.Frame) -- inferred equivalent call
	end

	function result.Sample(value: number, p: number?)
		if not finite(value) then -- inferred equivalent call
			return nil, 0
		end

		local v3 = locate(clone, value, p)

		if v3 == 0 then
			return result.Default, 0
		end

		local v4 = clone[v3]
		local v5 = clone[v3 + 1]

		if not v5 or kind == "Action" then
			return v4.Value, v3
		end

		local v6 = v5.Frame - v4.Frame

		if v6 <= 0 or profile == "Moonlite2" and v6 == 1 then
			return v4.Value, v3
		end

		local v7 = v[v3]
		local v8 = v2[v3]

		if not (v7 and v8) then
			return v4.Value, v3
		end

		local v9 = v7((value - v4.Frame) / v6)

		if v4.Value ~= nil and v5.Value ~= nil then
			return v8(v4.Value, v5.Value, v9), v3
		end

		local v10

		if profile == "Moon34000" then
			v10 = v9 == 1
		else
			v10 = v9 >= 1
		end

		local v11 = if v10 then v5.Value else v4.Value
		return v11, v3
	end

	return result
end

local function compilePlaybackRegion(result, list)
	result.PlaybackStartFrame = 0
	result.PlaybackEndFrame = result.Frames

	if result.LoopRegionStart == nil and result.LoopRegionEnd == nil then
		return
	end

	local loopRegionStart = result.LoopRegionStart
	local loopRegionEnd = result.LoopRegionEnd

	if
		finite(loopRegionStart) -- inferred equivalent call
		and finite(loopRegionEnd) -- inferred equivalent call
		and not (loopRegionStart < 0 or loopRegionEnd < loopRegionStart or result.Frames < loopRegionEnd)
	then
		if result.Profile == "Moonlite2" then
			table.insert(list, {
				Severity = "Warning",
				Code = "LoopRegionIgnored",
				Message = "Moonlite2 preserves whole-clip playback; use Moon34000 for an authored region."
			})

			return
		end

		local maxValue = 0

		for _, track in result.Tracks do
			for _, key in track.Keys do
				maxValue = math.max(maxValue, (math.clamp(key.Frame, 0, result.Frames)))
			end
		end

		for _, cue in result.Cues do
			maxValue = math.max(maxValue, cue.Frame)
		end

		for _, v in result.Media do
			maxValue = math.max(maxValue, v.EndFrame)
		end

		result.PlaybackStartFrame = loopRegionStart
		result.PlaybackEndFrame = math.max(loopRegionStart, (math.min(loopRegionEnd, maxValue)))

		if result.PlaybackEndFrame == loopRegionStart then
			table.insert(list, {
				Severity = "Warning",
				Code = "EmptyPlaybackRegion",
				Message = "The authored region has no playable frames; playback completes at its start."
			})
		end

		return
	end

	table.insert(list, {
		Severity = "Error",
		Code = "InvalidLoopRegion",
		Message = "Loop-region bounds must lie inside the timeline",
		TargetId = nil,
		TrackId = nil,
		Frame = nil
	})
end

function Compiler.Compile(p)
	local diagnostics = {}

	if p.SchemaVersion ~= 3 then
		table.insert(diagnostics, {
			Severity = "Error",
			Code = "UnsupportedSchema",
			Message = "Expected document schema 3",
			TargetId = nil,
			TrackId = nil,
			Frame = nil
		})
	end

	if p.Profile ~= "Moon34000" and p.Profile ~= "Moonlite2" then
		table.insert(diagnostics, {
			Severity = "Error",
			Code = "UnsupportedProfile",
			Message = "Expected Moon34000 or Moonlite2 profile",
			TargetId = nil,
			TrackId = nil,
			Frame = nil
		})
	end

	if not finite(p.FrameRate) or p.FrameRate <= 0 then -- inferred equivalent call
		table.insert(diagnostics, {
			Severity = "Error",
			Code = "InvalidFrameRate",
			Message = "FrameRate must be positive and finite",
			TargetId = nil,
			TrackId = nil,
			Frame = nil
		})
	end

	if not finite(p.Frames) or p.Frames < 0 then -- inferred equivalent call
		table.insert(diagnostics, {
			Severity = "Error",
			Code = "InvalidDuration",
			Message = "Frames must be nonnegative and finite",
			TargetId = nil,
			TrackId = nil,
			Frame = nil
		})
	end

	local result = {}

	for k, v in p do
		if k ~= "Tracks" and k ~= "Cues" then
			result[k] = copy(v)
		end
	end

	local idSet = {}
	local idSet2 = {}

	for _, target in p.Targets do
		if idSet[target.Id] then
			table.insert(diagnostics, {
				Severity = "Error",
				Code = "DuplicateTarget",
				Message = `Duplicate target {target.Id}`,
				TargetId = nil,
				TrackId = nil,
				Frame = nil
			})
		end

		idSet[target.Id] = true
	end

	result.Tracks = {}
	result.KeyCount = 0

	for _, track in p.Tracks do
		if idSet2[track.Id] then
			local v = {
				Severity = "Error",
				Code = "DuplicateTrack",
				Message = `Duplicate track {track.Id}`,
				TargetId = 0,
				TrackId = 0,
				Frame = nil
			}
			local targetId

			if track then
				targetId = track.TargetId
			end

			v.TargetId = targetId
			local trackId

			if track then
				trackId = track.Id
			end

			v.TrackId = trackId
			table.insert(diagnostics, v)
		end

		idSet2[track.Id] = true

		if not idSet[track.TargetId] then
			local v = {
				Severity = "Error",
				Code = "UnknownTarget",
				Message = `Unknown target {track.TargetId}`,
				TargetId = 0,
				TrackId = 0,
				Frame = nil
			}
			local targetId

			if track then
				targetId = track.TargetId
			end

			v.TargetId = targetId
			local trackId

			if track then
				trackId = track.Id
			end

			v.TrackId = trackId
			table.insert(diagnostics, v)
		end

		local v = compileTrack(track, p.Profile, diagnostics)
		table.insert(result.Tracks, v)
		result.KeyCount += #v.Keys
	end

	local playbackCues, v = Document.GetPlaybackCues(p)
	result.Cues = playbackCues

	for _, v2 in v do
		table.insert(diagnostics, v2)
	end

	local idSet3 = {}

	for _, cue in result.Cues do
		if idSet3[cue.Id] then
			table.insert(diagnostics, {
				Severity = "Error",
				Code = "DuplicateCue",
				Message = `Duplicate cue {cue.Id}`,
				TargetId = nil,
				TrackId = nil,
				Frame = nil
			})
		end

		idSet3[cue.Id] = true

		if not (not finite(cue.Frame) or cue.Frame < 0 or cue.Frame > p.Frames) then -- inferred equivalent call
			continue
		end

		table.insert(diagnostics, {
			Severity = "Error",
			Code = "InvalidCueFrame",
			Message = `Cue {cue.Id} lies outside the timeline`,
			TargetId = nil,
			TrackId = nil,
			Frame = nil
		})
	end

	table.sort(result.Cues, function(a, b): boolean
		if a.Frame ~= b.Frame then
			return a.Frame < b.Frame
		end

		if a.Order == b.Order then
			return a.Id < b.Id
		end

		return a.Order < b.Order
	end)

	compilePlaybackRegion(result, diagnostics)
	local stream = result.Metadata and result.Metadata.Stream

	if type(stream) == "table" and type(stream.PlaybackEndFrame) == "number" then
		local playbackEndFrame = stream.PlaybackEndFrame

		if
			finite(playbackEndFrame) -- inferred equivalent call
			and result.PlaybackStartFrame <= playbackEndFrame
			and playbackEndFrame <= result.Frames
		then
			result.PlaybackEndFrame = playbackEndFrame
		else
			table.insert(diagnostics, {
				Severity = "Error",
				Code = "InvalidStreamPlaybackEnd",
				Message = "Stream playback end is outside the timeline",
				TargetId = nil,
				TrackId = nil,
				Frame = nil
			})
		end
	end

	result.Diagnostics = diagnostics
	freeze(result)
	return result
end

return Compiler