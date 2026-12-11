local SpatialAudio = {}

function SpatialAudio.linear(p: number, p2: number, value: number?, value2: number?)
	return {
		[p] = value2 or 1,
		[p2] = value or 0
	}
end

function SpatialAudio.realistic(value: number?, value2: number?)
	local v = value or 10
	local v2 = value2 or 1
	local result = {}

	for i = v, v * 20, math.max(1, v / 4) do
		result[i] = math.max(0, (math.min(1, v2 * (v / i) ^ 2)))
	end

	return result
end

function SpatialAudio.smooth(p: number, p2: number, value: number?)
	local v = p2 - p
	local v2 = value or 2
	local result = {}

	for i = 0, 20 do
		result[p + v * i / 20] = 1 / (1 + (i / 20 * v2) ^ 2)
	end

	return result
end

function SpatialAudio.zones(items)
	local volumesByDistance = {}

	for _, item in items do
		volumesByDistance[item.distance] = item.volume
	end

	return volumesByDistance
end

function SpatialAudio.directional(value: number?, value2: number?, value3: number?)
	local v = value or 1
	local v2 = value2 or 0.7
	local v3 = value3 or 0.3

	return {
		[0] = v,
		[45] = (v + v2) / 2,
		[90] = v2,
		[135] = (v2 + v3) / 2,
		[180] = v3
	}
end

function SpatialAudio.cone(value: number?, value2: number?, value3: number?)
	local v = (value or 60) / 2
	local result = {}
	local v2 = value2 or 1
	local v3 = value3 or 0.2

	for i = 0, 180, 15 do
		if i <= v then
			result[i] = v2
		else
			local v4 = (i - v) / (180 - v)
			result[i] = v2 + (v3 - v2) * v4
		end
	end

	return result
end

function SpatialAudio.omnidirectional(value: number?)
	local v = value or 1
	return { [0] = v, [180] = v }
end

function SpatialAudio.ambient(value: number?, value2: number?)
	return {
		distanceAttenuation = SpatialAudio.linear(0, value or 100, value2 or 0, 1),
		angleAttenuation = SpatialAudio.omnidirectional(1)
	}
end

function SpatialAudio.speaker(value: number?, value2: number?)
	return {
		distanceAttenuation = SpatialAudio.smooth(10, value or 200, 1.5),
		angleAttenuation = SpatialAudio.cone(value2 or 90, 1, 0.1)
	}
end

function SpatialAudio.voice(value: number?, value2: number?)
	local v = value or 7
	local v2 = value2 or 80

	local distanceAttenuation = {}

	for i = v, v2, 2 do
		distanceAttenuation[i] = (1 - (i - v) / (v2 - v)) ^ 2
	end

	distanceAttenuation[v2] = 0

	return {
		distanceAttenuation = distanceAttenuation,
		angleAttenuation = SpatialAudio.omnidirectional(1)
	}
end

function SpatialAudio.music(value: number?, value2: number?)
	return {
		distanceAttenuation = {
			[0] = 1,
			[value2 or 50] = 1,
			[value or 150] = 0
		},
		angleAttenuation = SpatialAudio.omnidirectional(1)
	}
end

return SpatialAudio