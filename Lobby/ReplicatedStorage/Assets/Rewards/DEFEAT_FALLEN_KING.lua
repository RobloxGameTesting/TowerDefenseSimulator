return {
	Reward = "250 Exp",
	Badge = 2124572796,
	Claim = function(p)
		local session = p.Session

		if session then
			local player = session.Player

			local experience = player and player:FindFirstChild("Experience")

			if experience then
				experience.Value += 250
			end
		end
	end
}