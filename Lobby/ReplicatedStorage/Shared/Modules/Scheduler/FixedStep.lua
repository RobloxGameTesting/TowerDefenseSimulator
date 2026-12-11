return function(p: number, callback)
	local v = 0
	local v2 = true
	local v3 = p * 1e-9

	local function step(p2: number)
		if not v2 then
			return
		end

		v += p2
		local v4 = 8

		while v2 and v4 > 0 do
			if p <= v + v3 then
				v = math.max(0, v - p)
				v4 -= 1
				callback(p)
			else
				break
			end
		end
	end

	return step, function()
		v2 = false
	end
end