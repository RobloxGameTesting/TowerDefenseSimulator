return {
	Reward = "x1 Basic Crate",
	Badge = 2124634239,
	Claim = function(p)
		local data = p.Session.Data

		if data then
			local inventory = data.Inventory

			local crates = inventory and inventory.Crates

			if crates then
				if not crates.Basic then
					crates.Basic = 0
				end

				crates.Basic += 1

				p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Crates", crates)
			end
		end
	end
}