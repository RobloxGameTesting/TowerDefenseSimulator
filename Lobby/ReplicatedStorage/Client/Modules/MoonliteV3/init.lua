local Codec = require(script.Codec)
local Compatibility = require(script.Compatibility)
local Compiler = require(script.Compiler)
local Conditions = require(script.Conditions)
local Container = require(script.Container)
local Document = require(script.Document)
local Effects = require(script.Effects)
local Player = require(script.Player)
local Precision = require(script.Precision)
local Reader = require(script.Reader)
require(script.Types)

local v = {
	Version = 3,
	Document = Document,
	Codec = Codec,
	Container = Container,
	Conditions = Conditions,
	Precision = Precision,
	EmitVFX = Effects.EmitVFX
}

local function check(items)
	for _, item in items do
		assert(item.Severity ~= "Error", `{item.Code}: {item.Message}`)
	end
end

function v.Read(p, p2)
	return Reader.Read(p, p2)
end

function v.Describe(p, p2)
	return Reader.Describe(p, p2)
end

function v.Compile(p)
	local _, v2 = Document.Validate(p)
	check(v2)
	local compile = Compiler.Compile(p)
	check(compile.Diagnostics)
	return compile
end

function v.Import(p, p2)
	local v2, v3 = Reader.Read(p, p2)
	check(v3)
	return v.Compile(v2), v3
end

function v.NewPlayer(p, p2)
	return Player.New(p, p2)
end

v.CreatePlayer = Compatibility.CreatePlayer
v.NewTrack = Compatibility.NewTrack
v.GetTracks = Compatibility.GetTracks

function v.Inspect(data)
	return {
		Name = data.Name,
		Profile = data.Profile,
		FrameRate = data.FrameRate,
		Frames = data.Frames,
		LoopRegionStart = data.LoopRegionStart,
		LoopRegionEnd = data.LoopRegionEnd,
		PlaybackStartFrame = data.PlaybackStartFrame,
		PlaybackEndFrame = data.PlaybackEndFrame,
		Duration = data.Frames / data.FrameRate,
		Tracks = data.Tracks,
		Targets = data.Targets,
		Cues = data.Cues,
		Media = data.Media,
		KeyCount = data.KeyCount,
		Diagnostics = data.Diagnostics
	}
end

return table.freeze(v)