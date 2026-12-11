return {
	resolvePrice = function(p, p2: string, p3: string, p4)
		local skins = p.Skins

		local v = skins and (skins[`{p2}/{p3}`] or skins[p2] or skins[p3])

		if v then
			return v
		end

		local rarities = p.Rarities

		if rarities then
			return rarities[p4]
		end

		return nil
	end
}