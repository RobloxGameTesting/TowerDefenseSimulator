return {
	Reward = "1000 Coins",
	Badge = 2124572809,
	Claim = function(p)
		local session = p.Session

		if session then
			local player = session.Player

			local coins = player and player:FindFirstChild("Coins")

			if coins then
				coins.Value += 1000
			end
		end
	end
}