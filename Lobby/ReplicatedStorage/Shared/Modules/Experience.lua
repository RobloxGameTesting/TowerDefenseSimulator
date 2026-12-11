return function(p)
	local v = 10 + 35 * (1 + p / 10)

	if p > 40 then
		v = 245 + 15 * (1 + p / 10)
	elseif p > 10 then
		v = -80 + 80 * (1 + p / 10)
	end

	return (math.floor(v + 0.5))
end