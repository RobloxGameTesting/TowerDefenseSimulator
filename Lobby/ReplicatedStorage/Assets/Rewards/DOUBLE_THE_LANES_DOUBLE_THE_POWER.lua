return {
	Reward = "x1 Basic Crate",
	Badge = 2124572828,
	Claim = function(p)
		local data = p.Session.Data

		local inventory = data and data.Inventory

		if inventory then
			local skins = inventory.Skins
			local troops = inventory.Troops

			if skins and troops and not troops["Crook Boss"] then
				troops["Crook Boss"] = { Skin = "Default", Equipped = false }

				skins["Crook Boss"] = {
					{ Name = "Default" }
				}
			end
		end
	end
}