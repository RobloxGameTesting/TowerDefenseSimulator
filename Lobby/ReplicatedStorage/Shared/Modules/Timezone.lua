local v = { UTC = 1, EST = -4, CST = -5, PST = -7 }

return function(p: string)
	return function(p2)
		local v2 = v[p]

		if v2 then
			local v3 = v2 * 3600
			return DateTime.fromUnixTimestamp(p2.UnixTimestamp - v3)
		end

		warn("bad timezone:", p)
		return p2
	end
end