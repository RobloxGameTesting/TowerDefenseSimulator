--!native
local sqrt = math.sqrt
local sin = math.sin
local cos = math.cos
local atan2 = math.atan2
local floor = math.floor
local abs = math.abs
local min = math.min
local max = math.max

local function clamp(p: number, p2: number, p3: number) -- 4 equivalent calls inferred from this helper
	return (min(max(p, p2), p3))
end

local function step(p: number, p2: number): number -- 2 equivalent calls inferred from this helper
	return if p2 < p then 0 else 1
end

local function smoothMin(p: number, p2: number, p3: number)
	local v = p - p2
	return (p + p2 - sqrt(v * v + p3 * p3 * p3)) * 0.5
end

local v = {}
local v2 = {}
local v3 = 0
local v4 = 0
local v5 = 1
local v6 = 0
local v7 = 0
local bottom = 0
local top = 0
local v8 = 0
local v9 = 0
local v10 = 1

for i = -5, 5 do
	v[i] = cos(i * (157 / 150))
	v2[i] = sin(i * (157 / 150))
end

local function setFrame(p: number)
	v3 = p - step(4, p) * 4 - step(36, p) * 32 -- inferred equivalent call

	local v11 = v3
	local v12 = clamp(v11 * 2 / 32 - 1, 0, 10) -- inferred equivalent call
	v4 = (800 / (v11 + 0.7) / 32 - (1 - v12 * v12) * 32) * 1.2 + 2.4
	local v13 = min(25 / (v11 - 25) + 1.5, 0)
	local v14 = cos(v13)
	local v15 = sin(v13)
	v5 = v14
	v6 = v15
	local v16 = (v11 - 13) / 1.4
	v7 = -(v16 * v16) + 60
	local v17 = v11 - 16
	bottom = clamp(v17 * v17 * v17 * 50, 0, 5000) -- inferred equivalent call
	local v18 = v11 - 11
	top = min(v18 * v18 * v18 * 50, 5000)
	v8 = max(v4, -3)
end

local function strikeDist(p: number, p2: number, p3: number)
	if not (v9 < 36) then
		return (sqrt)(p * p + p3 * p3) + 8 / v3 - v10
	end

	local v11 = abs((sqrt)(p * p + p2 * p2 + p3 * p3) + v4)

	local v12 = v5 * p + v6 * p3
	local v13 = -v6 * p + v5 * p3

	local v14 = floor(atan2(v13, v12) / (157 / 150))
	local v15 = v[v14]
	local v16 = v2[v14]
	local v17 = v[v14 + 1]
	local v18 = v2[v14 + 1]
	local v19 = v15 * v12 + v16 * v13 - v7
	local v20 = -v16 * v12 + v15 * v13
	local v21 = v17 * v12 + v18 * v13 - v7
	local v22 = -v18 * v12 + v17 * v13

	local v23 = min(sqrt(v19 * v19 + p2 * p2 + v20 * v20) + v8, sqrt(v21 * v21 + p2 * p2 + v22 * v22) + v8)
	local v24 = clamp(p2, bottom, top) - p2 -- inferred equivalent call

	local v25 = min(sqrt(v19 * v19 + v24 * v24 + v20 * v20) - 0.2, sqrt(v21 * v21 + v24 * v24 + v22 * v22) - 0.2)
	local v26 = v23 - v25
	local v27 = (v23 + v25 - sqrt(v26 * v26 + 1)) * 0.5
	local v28 = v11 - v27
	return (v11 + v27 - sqrt(v28 * v28 + 125)) * 0.5
end

local function marchAlong(p: number, p2: number, p3: number, p4: number, p5: number, p6: number, p7: number)
	local total = 0

	for _ = 1, 200 do
		local v11 = strikeDist(p + p4 * total, p2 + p5 * total, p3 + p6 * total)

		if v11 <= 0.001 then
			return total
		end

		total += v11

		if p7 <= total then
			return nil
		end
	end

	return nil
end

local function unrotate(p: number, p2: number) -- 1 equivalent call inferred from this helper
	return v5 * p - v6 * p2, v6 * p + v5 * p2
end

return {
	START_TIME = 4,
	EXPANSION_TIME = 32,
	END_TIME = 36,
	solve = function(p: number, p2: number)
		v9 = p
		v10 = p2
		setFrame(p)
		local v11 = clamp(p / 36 - 1, 0, 1) -- inferred equivalent call
		local alpha = 1 - v11 * v11
		local v12 = 1 - abs((sin(v3 * 3.14 / 32)))
		local v13 = {
			visible = p >= 4 and alpha > 0,
			alpha = alpha,
			fill = Color3.new(min(v12 * 0.62, 1), min(v12 * 0.93, 1), (min(v12 * 0.93, 1))),
			rim = Color3.new(min((v12 + 1) * 0.62, 1), min((v12 + 1) * 0.93, 1), (min((v12 + 1) * 0.93, 1))),
			spheres = {},
			beams = {}
		}

		if not v13.visible then
			return v13
		end

		if p >= 36 then
			local column = max(v10, 0.0001) - 8 / v3

			if column > 0 then
				v13.column = column
			end

			return v13
		else
			local v14 = max(-v4, 0) + 60
			local v15 = marchAlong(0, v14, 0, 0, -1, 0, v14)

			if v15 then
				v13.outerRadius = v14 - v15
			end

			if strikeDist(0, 0, 0) > 0.001 then
				v13.innerRadius = marchAlong(0, 0, 0, 0, 1, 0, v14)
			end

			for i = -3, 2 do
				local v16 = i * (157 / 150)
				local v17, v18 = unrotate(cos(v16) * v7, sin(v16) * v7) -- inferred equivalent call
				local v19 = sqrt(v17 * v17 + v18 * v18)
				local v20 = not (v19 > 0.001) and 1 or v17 / v19
				local v21 = not (v19 > 0.001) and 0 or v18 / v19
				local v22 = -v8 > 0 and marchAlong(v17 + v20 * 12, 0, v18 + v21 * 12, -v20, 0, -v21, 12)

				if v22 then
					table.insert(v13.spheres, {
						x = v17,
						z = v18,
						radius = 12 - v22
					})
				end

				if not (bottom < top) then
					continue
				end

				local midpoint = (bottom + top) / 2

				local v23 = marchAlong(v17 + v20 * 6, midpoint, v18 + v21 * 6, -v20, 0, -v21, 6)

				if v23 then
					table.insert(v13.beams, {
						x = v17,
						z = v18,
						radius = 6 - v23,
						bottom = bottom,
						top = top
					})
				end
			end

			return v13
		end
	end
}