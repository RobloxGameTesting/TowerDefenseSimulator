require(script.Parent.Types)

local Evaluator = {}
Evaluator.__index = Evaluator

function Evaluator.New(clip)
	return (setmetatable({
		Clip = clip,
		_cursors = table.create(#clip.Tracks, 0),
		_authoredCursors = table.create(#clip.Tracks, 0)
	}, Evaluator))
end

function Evaluator:Reset()
	table.clear(self._cursors)
	table.clear(self._authoredCursors)
end

local function hasKeyAtFrame(keys, p: number, p2: number?)
	if #keys == 0 or p < keys[1].Frame then
		return false, 0
	end

	if p2 and p2 > 0 and p2 <= #keys then
		local item = keys[p2]

		if item.Frame == p then
			return true, p2
		end

		local item2 = keys[p2 + 1]

		if item.Frame < p and (not item2 or p <= item2.Frame) then
			if item2 and item2.Frame == p then
				return true, p2 + 1
			end

			return false, p2
		end
	end

	if keys[#keys].Frame < p then
		return false, #keys
	end

	local v = #keys
	local v2 = 1

	while v2 <= v do
		local v3 = math.floor((v2 + v) / 2)
		local frame = keys[v3].Frame

		if frame == p then
			return true, v3
		end

		if frame < p then
			v2 = v3 + 1
		else
			v = v3 - 1
		end
	end

	return false, v
end

function Evaluator:Evaluate(value: number, p: number?)
	local v = value == value and math.abs(value) < 1e999
	assert(v, "Frame must be finite")
	local v2 = math.clamp(value, 0, self.Clip.Frames)
	local v3 = not p and 1 or self.Clip.FrameRate / p
	local v4 = math.floor(v2 / v3) * v3
	local result = table.create(#self.Clip.Tracks)

	for k, track in self.Clip.Tracks do
		local v5

		if v3 > 1 and v4 ~= v2 then
			local keyAtFrame, v6 = hasKeyAtFrame(track.Keys, v2, self._authoredCursors[k])
			self._authoredCursors[k] = v6
			v5 = if keyAtFrame then v2 else v4
		else
			v5 = v2
		end

		local sample, v6 = track.Sample(v5, self._cursors[k])
		self._cursors[k] = v6
		result[k] = { Track = track, Value = sample }
	end

	return result
end

local function firstAfter(cues, p: number)
	local v = #cues
	local v2 = 1

	while v2 <= v do
		local v3 = math.floor((v2 + v) / 2)

		if cues[v3].Frame <= p then
			v2 = v3 + 1
		else
			v = v3 - 1
		end
	end

	return v2
end

function Evaluator.RangeCues(p, p2: number, p3: number)
	if p3 <= p2 then
		return {}
	end

	local cues = p.Clip.Cues

	local v = firstAfter(cues, p2)
	local result = {}

	while v <= #cues and cues[v].Frame <= p3 do
		table.insert(result, cues[v])
		v += 1
	end

	return result
end

return Evaluator