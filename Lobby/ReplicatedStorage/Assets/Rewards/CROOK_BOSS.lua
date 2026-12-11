local CROOKBOSS = {}
CROOKBOSS.Reward = "Crook Boss Tower"
CROOKBOSS.Badge = 2124475816

function CROOKBOSS.Check(p)
	local data = p.Data

	if data then
		local inventory = data.Inventory

		local troops = inventory and inventory.Troops

		if troops then
			return not troops["Crook Boss"]
		end
	end
end

function CROOKBOSS.Claim(p)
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

			p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Skins", skins)
			p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Troops", troops)
		end
	end
end

return CROOKBOSS