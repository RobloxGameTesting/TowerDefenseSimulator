return {
	Reward = "400 Exp",
	Badge = 2124652180,
	Claim = function(p)
		local session = p.Session

		if session then
			local player = session.Player

			local experience = player and player:FindFirstChild("Experience")

			if experience then
				experience.Value += 400
			end
		end
	end
}