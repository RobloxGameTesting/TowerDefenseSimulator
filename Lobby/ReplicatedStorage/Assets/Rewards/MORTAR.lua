local MORTAR = {}
MORTAR.Reward = "Mortar Tower"
MORTAR.Badge = 2124477837

function MORTAR.Check(p)
	local data = p.Data

	if data then
		local inventory = data.Inventory

		local troops = inventory and inventory.Troops

		if troops then
			return not troops.Mortar
		end
	end
end

function MORTAR.Claim(p)
	local data = p.Session.Data

	local inventory = data and data.Inventory

	if inventory then
		local skins = inventory.Skins
		local troops = inventory.Troops

		if skins and troops and not troops.Mortar then
			troops.Mortar = { Skin = "Default", Equipped = false }

			skins.Mortar = {
				{ Name = "Default" }
			}

			p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Skins", skins)
			p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Troops", troops)
		end
	end
end

return MORTAR