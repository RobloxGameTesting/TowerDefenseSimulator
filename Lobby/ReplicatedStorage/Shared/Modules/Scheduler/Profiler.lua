local profiles = {}
local Profiler = {}
Profiler.profiles = profiles

function Profiler.getProfile(p: string, p2: string)
	return profiles[p2] and profiles[p2][p]
end

function Profiler.updateProfile(p: string, p2: string, p3: number)
	local v = profiles[p2]

	if not v then
		v = {}
		profiles[p2] = v
	end

	local v2 = v[p]

	if not v2 then
		v2 = {
			average = 0,
			deltas = {},
			count = 0,
			index = 1,
			sum = 0
		}

		v[p] = v2
	end

	local index = v2.index
	local delta = v2.deltas[index]

	if delta then
		v2.sum -= delta
	else
		v2.count += 1
	end

	v2.deltas[index] = p3
	v2.sum += p3
	v2.index = index % 10 + 1
	v2.average = v2.sum / v2.count
	return v2
end

function Profiler.removeProfile(p: string, p2: string)
	local v = profiles[p2]

	if not v then
		return
	end

	v[p] = nil
end

return Profiler