local band = bit32.band
local bxor = bit32.bxor
local rshift = bit32.rshift

local function u32(p: number) -- 1 equivalent call inferred from this helper
	return (band(p, 4294967295))
end

local function mul32(p: number, p2: number) -- 3 equivalent calls inferred from this helper
	return u32(p * p2 % 4294967296) -- inferred equivalent call
end

local function mix(p: number, p2: number)
	local v = band(p + 2654435769 + mul32(p2, 3144134277), 4294967295) -- inferred equivalent call
	local v2 = mul32(bxor(v, (rshift(v, 16))), 2246822507) -- inferred equivalent call

	local v3 = mul32(bxor(v2, (rshift(v2, 13))), 3266489909) -- inferred equivalent call

	return (bxor(v3, (rshift(v3, 16))))
end

return {
	makeRotator = function(list, p: number, p2: number)
		assert(#list >= 2, "Need at least two options.")
		local count = #list

		local v = mix(p, 0) % count
		local v2 = mix(p, 1) % (count - 1) + 1

		local function bucketAt(p3: number) -- 2 equivalent calls inferred from this helper
			return (math.floor(p3 / p2))
		end

		local function indexAt(p3: number) -- 1 equivalent call inferred from this helper
			return (v + v2 * (bucketAt(p3) % 2147483647)) % count -- inferred equivalent call
		end

		return function(p3: number?)
			local v3 = p3 or os.time()

			local item = list[indexAt(v3) + 1] -- inferred equivalent call
			local v4 = bucketAt(v3) -- inferred equivalent call
			return item, v4, (v4 + 1) * p2
		end
	end
}