return {
	Reward = "x1 Deluxe Crate",
	Badge = 2124629158,
	Claim = function(p)
		local data = p.Session.Data

		if data then
			local inventory = data.Inventory

			local crates = inventory and inventory.Crates

			if crates then
				if not crates.Deluxe then
					crates.Deluxe = 0
				end

				crates.Deluxe += 1

				p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Crates", crates)
			end
		end
	end
}