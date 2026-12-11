return {
	Reward = "75 Exp",
	Badge = 2124572793,
	Claim = function(p)
		local session = p.Session

		if session then
			local player = session.Player

			local experience = player and player:FindFirstChild("Experience")

			if experience then
				experience.Value += 75
			end
		end
	end
}