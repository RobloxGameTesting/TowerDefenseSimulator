return {
	Reward = "x1 Premium Crate",
	Badge = 2124597827,
	Claim = function(p)
		local data = p.Session.Data

		if data then
			local inventory = data.Inventory

			local crates = inventory and inventory.Crates

			if crates then
				if not crates.Premium then
					crates.Premium = 0
				end

				crates.Premium += 1

				p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Crates", crates)
			end
		end
	end
}