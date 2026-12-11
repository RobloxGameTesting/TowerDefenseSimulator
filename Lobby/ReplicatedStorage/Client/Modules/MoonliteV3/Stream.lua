local Container = require(script.Parent.Container)
local Document = require(script.Parent.Document)
require(script.Parent.Types)

local v = { Version = 1 }
local v2 = {
	{ "camera", "Camera" },
	{ "rig", "Rig transforms" },
	{ "effects", "Effects" },
	{ "sound", "Audio" },
	{ "scene", "Scene properties" }
}

local function finiteInteger(value): boolean -- 5 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and value % 1 == 0 and value > 0
end

function v.Index(p: number, value: number, max: number)
	local v3 = finiteInteger(value) and finiteInteger(max) -- inferred equivalent call
	assert(v3, "Invalid stream window layout")
	return (math.clamp(math.floor(math.max(p, 0) / value) + 1, 1, max))
end

local function lowerBound(list, p: number)
	local v3 = #list + 1
	local v4 = 1

	while v4 < v3 do
		local v5 = math.floor((v4 + v3) / 2)

		if list[v5].Frame < p then
			v4 = v5 + 1
		else
			v3 = v5
		end
	end

	return v4
end

local function windowKeys(keys, p: number, p2: number)
	local v3 = lowerBound(keys, p)
	local v4 = lowerBound(keys, p2)
	local v5 = math.max(1, v3 - 1)
	local v6 = math.min(#keys, v4)
	local v7 = table.create((math.max(0, v6 - v5 + 1)))

	if v5 <= v6 then
		table.move(keys, v5, v6, 1, v7)
	end

	return v7
end

local function playbackEnd(data)
	local loopRegionStart = data.LoopRegionStart
	local loopRegionEnd = data.LoopRegionEnd

	if loopRegionStart == nil or loopRegionEnd == nil or data.Profile ~= "Moon34000" then
		return data.Frames
	end

	local maxValue = 0

	for _, track in data.Tracks do
		for _, key in track.Keys do
			maxValue = math.max(maxValue, (math.clamp(key.Frame, 0, data.Frames)))
		end
	end

	for _, cue in data.Cues do
		maxValue = math.max(maxValue, cue.Frame)
	end

	for _, v3 in data.Media do
		maxValue = math.max(maxValue, v3.EndFrame)
	end

	return (math.max(loopRegionStart, (math.min(loopRegionEnd, maxValue))))
end

local function timelineSummary(data)
	local itemTypesById = {}

	for _, target in data.Targets do
		itemTypesById[target.Id] = target.ItemType
	end

	local v3 = {}
	local v4 = {}

	for _, v5 in v2 do
		local id = v5[1]
		v3[id] = {
			Id = id,
			Label = v5[2],
			Tracks = 0,
			Keys = 0,
			Frames = {}
		}
		v4[id] = {}
	end

	local total = 0

	for _, track in data.Tracks do
		local v5 = itemTypesById[track.TargetId]
		local v6

		if v5 == "Camera" then
			v6 = "camera"
		elseif track.Kind == "Motor" or track.Kind == "Bone" then
			v6 = "rig"
		elseif v5 == "ParticleEmitter" or v5 == "Beam" or v5 == "Trail" then
			v6 = "effects"
		else
			v6 = if v5 == "Sound" then "sound" else "scene"
		end

		local v7 = v3[v6]
		v7.Tracks += 1
		v7.Keys += #track.Keys
		total += #track.Keys

		for _, key in track.Keys do
			v4[v6][key.Frame] = true
		end
	end

	local result = {}

	for _, v5 in v2 do
		local v6 = v3[v5[1]]

		if not (v6.Tracks > 0) then
			continue
		end

		local v7 = {}

		for k in v4[v6.Id] do
			table.insert(v7, k)
		end

		table.sort(v7)
		local v8 = math.min(#v7, 96)

		for i = 1, v8 do
			local v9 = v8 == 1 and 1 or math.round((i - 1) * (#v7 - 1) / (v8 - 1)) + 1
			table.insert(v6.Frames, v7[v9])
		end

		table.insert(result, v6)
	end

	return total, result
end

function v.Split(data, windowFrames: number)
	assert(finiteInteger(windowFrames), "Window size must be a positive integer frame count") -- inferred equivalent call
	local _, v3 = Document.Validate(data)

	for _, v4 in v3 do
		assert(v4.Severity ~= "Error", `{v4.Code}: {v4.Message}`)
	end

	local count = math.max(1, (math.ceil(data.Frames / windowFrames)))
	local playbackEndFrame = playbackEnd(data)
	local keyCount, timelineLanes = timelineSummary(data)

	local clone = table.clone(data)
	clone.Metadata = table.clone(data.Metadata)
	clone.Tracks = table.create(#data.Tracks)
	clone.Metadata.Stream = {
		Version = v.Version,
		WindowFrames = windowFrames,
		Count = count,
		PlaybackEndFrame = playbackEndFrame,
		KeyCount = keyCount,
		TimelineLanes = timelineLanes
	}

	for k, track in data.Tracks do
		local clone2 = table.clone(track)

		if clone2.Kind ~= "Action" then
			clone2.Keys = {}
		end

		clone.Tracks[k] = clone2
	end

	local clone2 = Document.Clone(clone)
	clone2.Cues = {}
	clone2.Media = {}
	clone2.Metadata = {}

	for _, track in clone2.Tracks do
		track.Keys = {}
	end

	local clones = table.create(count)

	for i = 1, count do
		local v4 = (i - 1) * windowFrames
		local v5

		if i == count then
			v5 = data.Frames + 1
		else
			v5 = i * windowFrames
		end

		local clone3 = Document.Clone(clone2)

		for k, track in clone3.Tracks do
			track.Keys = track.Kind == "Action" and {} or windowKeys(data.Tracks[k].Keys, v4, v5)
		end

		clones[i] = clone3
	end

	return clone, clones
end

function v.Layout(p)
	local stream = p.Metadata and p.Metadata.Stream

	if
		type(stream) == "table"
		and stream.Version == v.Version
		and finiteInteger(stream.WindowFrames) -- inferred equivalent call
		and finiteInteger(stream.Count) -- inferred equivalent call
		and stream.Count == math.max(1, (math.ceil(p.Frames / stream.WindowFrames)))
	then
		return stream.WindowFrames, stream.Count
	end

	return nil
end

function v.AssertWindow(data, data2)
	local v3 = data2.Name == data.Name
		and data2.Profile == data.Profile
		and data2.FrameRate == data.FrameRate
		and data2.Frames == data.Frames
		and #data2.Tracks == #data.Tracks
	assert(v3, "Stream window does not match its manifest")

	for k, track in data.Tracks do
		assert(data2.Tracks[k].Id == track.Id, "Stream track order changed")
	end
end

function v.SceneFromPacket(p)
	local v3 = type(p) == "table" and type(p.Header) == "string"
	assert(v3, "Invalid stream packet")
	local v4 = type(p.Values) == "table" and #p.Values > 0
	assert(v4, "Stream packet has no data")
	local scene = Instance.new("StringValue")
	scene.Name = "Scene"
	scene.Value = p.Header
	local metadata = Container.GetMetadata(scene)
	assert(#p.Values == metadata.ChunkCount, "Stream packet is incomplete")
	local moonliteV3Data = Instance.new("Folder")
	moonliteV3Data.Name = "_MoonliteV3Data"
	moonliteV3Data.Parent = scene

	for k, value in p.Values do
		assert(type(value) == "string", "Invalid stream packet value")
		local stringValue = Instance.new("StringValue")
		stringValue.Name = tostring(k)
		stringValue.Value = value
		stringValue.Parent = moonliteV3Data
	end

	assert(Container.IsReady(scene), "Stream packet failed transport validation")
	return scene
end

return table.freeze(v)