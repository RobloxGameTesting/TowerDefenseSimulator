local frozen = table.freeze({
	["halloween2026-night-1"] = table.freeze({
		cutscene = "Halloween2026Night1Cutscene1",
		event = "Halloween2026",
		night = 1
	})
})

return table.freeze({
	["Definitions"] = frozen,
	get = function(value)
		if type(value) == "string" then
			return frozen[value]
		end

		return nil
	end,
	findForNight = function(p: string, p2: number)
		for k, v in frozen do
			if v.event == p and v.night == p2 then
				return k
			end
		end

		return nil
	end,
	isSeen = function(p, p2: string): boolean
		return type(p) == "table" and p[p2] == true
	end,
	check = function(p, data): (boolean, nil | string)
		if not data.nightActive then
			return false, "This night is not available yet."
		end

		if not data.hasNightsData then
			return false, "Nights data not found. Please rejoin."
		end

		if p.night > (data.unlockedNight or 1) then
			return false, "You have not unlocked this night yet."
		end

		return true, nil
	end
})