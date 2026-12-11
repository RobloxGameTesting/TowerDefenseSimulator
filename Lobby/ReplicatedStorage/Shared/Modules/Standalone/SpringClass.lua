local tick = tick
local setmetatable = setmetatable
local cos = math.cos
local sin = math.sin
return {
	new = function(p, value, value2)
		local v = 0 * p

		local v2 = tick()
		local v3 = p
		local v4 = v
		local v5 = p
		local v6 = value or 1
		local v7 = value2 or 1

		local function getpv(now)
			local v8 = v7 * (now - v2)
			local v9 = v6 * v6
			local v10, v11, v12

			if v9 < 1 then
				v10 = (1 - v9) ^ 0.5
				local v13 = 2.718281828459045 ^ (-v6 * v8) / v10
				v11 = v13 * cos(v10 * v8)
				v12 = v13 * sin(v10 * v8)
			elseif v9 == 1 then
				v10 = 1
				v11 = 2.718281828459045 ^ (-v6 * v8) / v10
				v12 = v11 * v8
			else
				v10 = (v9 - 1) ^ 0.5
				local v13 = 2.718281828459045 ^ ((-v6 + v10) * v8) / (2 * v10)
				local v14 = 2.718281828459045 ^ ((-v6 - v10) * v8) / (2 * v10)
				v11 = v13 + v14
				v12 = v13 - v14
			end

			local v13 = v10 * v11 + v6 * v12
			local v14 = 1 - (v10 * v11 + v6 * v12)
			local v15 = v12 / v7

			local v16 = -v7 * v12
			local v17 = v7 * v12
			local v18 = v10 * v11 - v6 * v12

			return v13 * v3 + v14 * v5 + v15 * v4, v16 * v3 + v17 * v5 + v18 * v4
		end

		local v8 = {
			init = function(p2, p3, p4)
				v2 = tick()
				v3 = p2 or v
				v4 = p3 or v
				v5 = p4 or p2 or v
			end
		}
		local v9 = {
			__index = function(_, p2)
				local now = tick()

				if p2 == "p" then
					local v9, _ = getpv(now)
					return v9
				elseif p2 == "v" then
					local _, v9 = getpv(now)
					return v9
				elseif p2 == "t" then
					return v5
				elseif p2 == "d" then
					return v6
				elseif p2 == "s" then
					return v7
				end

				if p2 ~= "a" then
					return
				end

				local v9, v10 = getpv(now)
				return v7 * v7 * (v5 - v9) - 2 * v7 * v6 * v10
			end,
			__newindex = function(_, p2, value3)
				local now = tick()
				v3, v4 = getpv(now)
				v2 = now

				if p2 == "p" then
					v3 = value3 or v
				elseif p2 == "v" then
					v4 = value3 or v
				elseif p2 == "t" then
					v5 = value3 or v
				elseif p2 == "d" then
					v6 = value3 or 1
				elseif p2 == "s" then
					v7 = value3 or 1
				end
			end
		}

		v8.init()
		return (setmetatable(v8, v9))
	end
}