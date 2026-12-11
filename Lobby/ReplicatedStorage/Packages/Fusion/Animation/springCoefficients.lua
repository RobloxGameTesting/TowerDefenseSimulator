local function springCoefficients(p: number, p2: number, p3: number)
	if p == 0 or p3 == 0 then
		return 1, 0, 0, 1
	end

	if p2 > 1 then
		local v = math.sqrt(p2 ^ 2 - 1)

		local v2 = (-v - p2) * p3
		local v3 = (v - p2) * p3

		local v4 = 1 / (v2 - v3)

		local v5 = math.exp(p * v2)
		local v6 = math.exp(p * v3)

		return (v6 * v2 - v5 * v3) * v4, (v5 - v6) * v4, v2 * v3 * (-v5 + v6) * v4, (v2 * v5 - v3 * v6) * v4
	elseif p2 == 1 then
		local v = p * p3
		local v2 = math.exp(-v)

		return v2 * (v + 1), v2 * p, -v2 * (p * p3 * p3), v2 * (1 - v)
	else
		local v = math.sqrt(1 - p2 ^ 2) * p3

		local v2 = math.exp(-p * p2 * p3)

		local v3 = math.sin(p * v)
		local v4 = v * math.cos(p * v)
		local v5 = p2 * p3 * v3

		local v6 = 1 / v

		return v2 * (v4 + v5) * v6, v2 * v3 * v6, -v2 * (v * v + p2 * p2 * p3 * p3) * v3 * v6, v2 * (v4 - v5) * v6
	end
end

return springCoefficients