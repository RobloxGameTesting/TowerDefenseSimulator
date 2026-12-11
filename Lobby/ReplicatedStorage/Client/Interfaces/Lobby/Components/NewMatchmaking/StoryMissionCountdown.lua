return table.freeze({
	formatSecondsLeft = function(p: number)
		local v = math.max(0, (math.floor(p)))
		local v2 = math.floor(v / 86400)

		if v2 > 0 then
			if v2 == 1 then
				return "1 day"
			end

			return `{v2} days`
		else
			local v3 = math.floor(v / 3600)
			local v4 = math.floor(v % 3600 / 60)
			local v5 = v % 60

			return string.format("%02d:%02d:%02d", v3, v4, v5)
		end
	end
})