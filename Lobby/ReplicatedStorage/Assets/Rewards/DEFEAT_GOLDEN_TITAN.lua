return {
	Reward = "150 Exp",
	Badge = 2124572795,
	Claim = function(p)
		local session = p.Session

		if session then
			local player = session.Player

			local experience = player and player:FindFirstChild("Experience")

			if experience then
				experience.Value += 150
			end
		end
	end
}