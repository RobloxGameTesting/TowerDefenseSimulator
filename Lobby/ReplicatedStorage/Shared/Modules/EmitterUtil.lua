local function getEmitters(effect)
	if typeof(effect) == "table" then
		return effect
	end

	local result = {}

	if effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail") then
		table.insert(result, effect)
	end

	local descendants = effect:GetDescendants()

	if #descendants > 0 then
		for _, emitter in pairs(descendants) do
			if emitter:IsA("ParticleEmitter") then
				table.insert(result, emitter)
			end
		end
	end

	return result
end

local v = {}
local EmitterUtil = {}

function EmitterUtil.scaleEmitter(_, p, p2: number, flag: boolean?)
	local emitters = getEmitters(p)

	local v2 = {
		ParticleEmitter = { Size = "Size", Speed = "Speed", Acceleration = "Acceleration" },
		Beam = {
			Width0 = "Width0",
			Width1 = "Width1",
			CurveSize0 = "CurveSize0",
			CurveSize1 = "CurveSize1"
		},
		Trail = {}
	}

	local v3 = {
		NumberSequence = function(sequence, p3: number)
			local numberSequenceKeypoints = {}

			for k, keypoint in sequence.Keypoints do
				numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(
					keypoint.Time,
					keypoint.Value * p3,
					keypoint.Envelope * p3
				)
			end

			return NumberSequence.new(numberSequenceKeypoints)
		end,
		NumberRange = function(range: NumberRange, p3: number)
			return NumberRange.new(range.Min * p3, range.Max * p3)
		end,
		number = function(p3: number, p4: number)
			return p3 * p4
		end,
		Vector3 = function(vector3: Vector3, p3: number)
			return (Vector3.new(vector3.X * p3, vector3.Y * p3, vector3.Z * p3))
		end
	}

	for _, emitter in pairs(emitters) do
		local v4 = v2[emitter.ClassName]

		if flag and not v[emitter] then
			v[emitter] = {}

			for k, _ in pairs(v4) do
				v[emitter][k] = emitter[k]
			end
		end

		for k, _ in pairs(v4) do
			local v5 = emitter[k]

			local v6 = v3[typeof(v5)]

			if flag then
				v5 = v[emitter][k]
			end

			local v7 = v6(v5, p2)

			if v7 then
				emitter[k] = v7
			end
		end
	end
end

function EmitterUtil.retimeEmitter(_, p, p2)
	local emitters = getEmitters(p)

	local v2 = { "Lifetime", "Rate", "Acceleration" }
	local v3 = {
		ParticleEmitter = {
			Lifetime = "Lifetime",
			Speed = "Speed",
			Drag = "Drag",
			Acceleration = "Acceleration",
			Rate = "Rate",
			FlipbookFramerate = "FlipbookFramerate",
			RotSpeed = "RotSpeed"
		},
		Beam = { Lifetime = "TextureSpeed" },
		Trail = { Lifetime = "Lifetime" }
	}

	local v4 = {
		NumberRange = function(range: NumberRange, p3: number, p4: string)
			if table.find(v2, p4) then
				p3 = 1 / p3
			end

			return NumberRange.new(range.Min * p3, range.Max * p3)
		end,
		number = function(p3: number, p4: number)
			return p3 * p4
		end,
		Vector3 = function(vector3: Vector3, p3: number)
			return (Vector3.new(vector3.X * p3, vector3.Y * p3, vector3.Z * p3))
		end
	}

	for _, emitter in pairs(emitters) do
		local v5 = v3[emitter.ClassName]

		for _, v6 in pairs(v5) do
			local v7 = emitter[v6]

			if not v4[typeof(v7)] then
				warn(typeof(v7), "missing in re-time, please report this to the Developers.")
			end

			local v8 = v4[typeof(v7)](v7, p2, v6)

			if emitter[v6] then
				emitter[v6] = v8
			else
				warn(v6, "missing in re-time, please report this to the Devlopers.")
			end
		end

		local emitDelay = emitter:GetAttribute("EmitDelay")

		if emitDelay then
			emitter:SetAttribute("EmitDelay", emitDelay * (1 / p2))
		end
	end
end

function EmitterUtil.toggleEmitter(p, enabled: boolean)
	local emitters = getEmitters(p)

	for _, emitter in pairs(emitters) do
		emitter.Enabled = enabled
	end
end

local function sampleNumberSequence(sequence, p: number)
	local keypoints = sequence.Keypoints

	for i = 1, #keypoints - 1 do
		local keypoint = keypoints[i]
		local keypoint2 = keypoints[i + 1]

		if keypoint.Time <= p and p <= keypoint2.Time then
			local v2 = (p - keypoint.Time) / (keypoint2.Time - keypoint.Time)
			return keypoint.Value + (keypoint2.Value - keypoint.Value) * v2
		end
	end

	return keypoints[#keypoints].Value
end

local function sampleColorSequence(sequence, p: number)
	local keypoints = sequence.Keypoints

	for i = 1, #keypoints - 1 do
		local keypoint = keypoints[i]
		local keypoint2 = keypoints[i + 1]

		if keypoint.Time <= p and p <= keypoint2.Time then
			local v2 = (p - keypoint.Time) / (keypoint2.Time - keypoint.Time)
			return keypoint.Value:Lerp(keypoint2.Value, v2)
		end
	end

	return keypoints[#keypoints].Value
end

function EmitterUtil.averageNumberSequence(sequence, sequence2, p: number)
	local timeSet = {}
	local v2 = {}

	for _, keypoint in sequence.Keypoints do
		if timeSet[keypoint.Time] then
			continue
		end

		timeSet[keypoint.Time] = true
		table.insert(v2, keypoint.Time)
	end

	for _, keypoint in sequence2.Keypoints do
		if timeSet[keypoint.Time] then
			continue
		end

		timeSet[keypoint.Time] = true
		table.insert(v2, keypoint.Time)
	end

	table.sort(v2)

	if #v2 > 20 then
		v2 = {}

		v2[1] = 0
		v2[2] = 1 / 19
		v2[3] = 2 / 19
		v2[4] = 3 / 19
		v2[5] = 4 / 19
		v2[6] = 5 / 19
		v2[7] = 6 / 19
		v2[8] = 7 / 19
		v2[9] = 8 / 19
		v2[10] = 9 / 19
		v2[11] = 10 / 19
		v2[12] = 11 / 19
		v2[13] = 12 / 19
		v2[14] = 13 / 19
		v2[15] = 14 / 19
		v2[16] = 15 / 19
		v2[17] = 16 / 19
		v2[18] = 17 / 19
		v2[19] = 18 / 19
		v2[20] = 1
	end

	if v2[1] ~= 0 then
		table.insert(v2, 1, 0)
	end

	if v2[#v2] ~= 1 then
		table.insert(v2, 1)
	end

	if #v2 > 20 then
		while #v2 > 20 do
			table.remove(v2, (math.ceil(#v2 / 2)))
		end
	end

	local numberSequenceKeypoints = {}

	for _, v3 in v2 do
		local v4 = sampleNumberSequence(sequence, v3)
		local v5 = sampleNumberSequence(sequence2, v3)
		numberSequenceKeypoints[#numberSequenceKeypoints + 1] = NumberSequenceKeypoint.new(v3, v4 + (v5 - v4) * p, 0)
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

function EmitterUtil.averageColorSequence(sequence, sequence2, p: number)
	local timeSet = {}
	local v2 = {}

	for _, keypoint in sequence.Keypoints do
		if timeSet[keypoint.Time] then
			continue
		end

		timeSet[keypoint.Time] = true
		table.insert(v2, keypoint.Time)
	end

	for _, keypoint in sequence2.Keypoints do
		if timeSet[keypoint.Time] then
			continue
		end

		timeSet[keypoint.Time] = true
		table.insert(v2, keypoint.Time)
	end

	table.sort(v2)

	if #v2 > 20 then
		v2 = {}

		v2[1] = 0
		v2[2] = 1 / 19
		v2[3] = 2 / 19
		v2[4] = 3 / 19
		v2[5] = 4 / 19
		v2[6] = 5 / 19
		v2[7] = 6 / 19
		v2[8] = 7 / 19
		v2[9] = 8 / 19
		v2[10] = 9 / 19
		v2[11] = 10 / 19
		v2[12] = 11 / 19
		v2[13] = 12 / 19
		v2[14] = 13 / 19
		v2[15] = 14 / 19
		v2[16] = 15 / 19
		v2[17] = 16 / 19
		v2[18] = 17 / 19
		v2[19] = 18 / 19
		v2[20] = 1
	end

	if v2[1] ~= 0 then
		table.insert(v2, 1, 0)
	end

	if v2[#v2] ~= 1 then
		table.insert(v2, 1)
	end

	if #v2 > 20 then
		while #v2 > 20 do
			table.remove(v2, (math.ceil(#v2 / 2)))
		end
	end

	local colorSequenceKeypoints = {}

	for _, v3 in v2 do
		local v4 = sampleColorSequence(sequence, v3)
		local v5 = sampleColorSequence(sequence2, v3)
		colorSequenceKeypoints[#colorSequenceKeypoints + 1] = ColorSequenceKeypoint.new(v3, v4:Lerp(v5, p))
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

return EmitterUtil