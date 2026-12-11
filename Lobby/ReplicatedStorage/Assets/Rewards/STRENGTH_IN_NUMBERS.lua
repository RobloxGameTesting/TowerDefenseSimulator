return {
	Reward = "100 Exp",
	Badge = 2124572813,
	Claim = function(p)
		local session = p.Session

		if session then
			local player = session.Player

			local experience = player and player:FindFirstChild("Experience")

			if experience then
				experience.Value += 100
			end
		end
	end
}