return {
	new = function(p, p2, p3, p4)
		if not (p and p2 and p3 and p4) then
			error("[Bezier] - Need 4 numbers to construct a Bezier curve")

			return
		end

		local v = 3 * p3
		local v2 = 3 * p
		p4 = 3 * p4
		local v3 = 3 * p2
		local v4 = 6 * (p3 - 2 * p)
		local v5 = 1 - p4 + v3
		local v6 = 1 - v + v2
		local v7 = v - 2 * v2
		local v8 = p4 - 2 * v3
		local v9 = 3 * v6

		return function(p5, value, value2, value3)
			local v10 = (value2 or 1) * p5 / (value3 or 1) + (value or 0)
			local v11 = v10

			for _ = 1, 4 do
				local v12 = v11 * (v4 + v9 * v11) + v2

				if v12 == 0 then
					break
				end

				v11 -= (((v6 * v11 + v7) * v11 + v2) * v11 - v10) / v12
			end

			return ((v5 * v11 + v8) * v11 + v3) * v11
		end
	end
}