return {
	getSetupStep = function(flag: boolean, flag2: boolean, flag3: boolean, flag4: boolean): string
		if flag2 then
			return "controls"
		end

		if not flag then
			return "waiting"
		end

		return if flag3 and flag4 then "story" else "partySize"
	end
}