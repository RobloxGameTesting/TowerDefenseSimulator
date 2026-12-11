local random = Random.new()

local function rotate(vector2: Vector2, p: number)
	local v = math.sin((math.rad(p)))
	local v2 = math.cos((math.rad(p)))

	local x = vector2.X
	local y = vector2.Y
	return Vector2.new(v2 * x - v * y, v * x + v2 * y)
end

local function normalize(p, p2, p3: number)
	return (p3 - p) / (p2 - p)
end

local function evalSequence(sequence, p: number)
	local typeName = typeof(sequence)
	local v = typeName == "NumberSequence"

	if typeName ~= "ColorSequence" and not v then
		return sequence
	end

	if p == 0 then
		return sequence.Keypoints[1].Value
	elseif p == 1 then
		return sequence.Keypoints[#sequence.Keypoints].Value
	end

	for i = 1, #sequence.Keypoints - 1 do
		local keypoint = sequence.Keypoints[i]
		local keypoint2 = sequence.Keypoints[i + 1]

		if keypoint.Time <= p and p < keypoint2.Time then
			local v2 = (p - keypoint.Time) / (keypoint2.Time - keypoint.Time)

			if v then
				return (keypoint2.Value - keypoint.Value) * v2 + keypoint.Value
			end

			return keypoint.Value:Lerp(keypoint2.Value, v2)
		end
	end
end

local function evalNR(range: NumberRange)
	if typeof(range) == "NumberRange" then
		return random:NextNumber(range.Min, range.Max)
	end

	return range
end

return {
	EvaluateNumberRange = evalNR,
	EvaluateSequence = evalSequence,
	Normalize = normalize,
	Rotate = rotate
}