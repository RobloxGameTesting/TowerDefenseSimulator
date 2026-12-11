local COWBOY = {}
COWBOY.Reward = "Cowboy Tower"
COWBOY.Badge = 2124474327

function COWBOY.Check(p)
	local data = p.Data

	if data then
		local inventory = data.Inventory

		local troops = inventory and inventory.Troops

		if troops then
			return not troops.Cowboy
		end
	end
end

function COWBOY.Claim(p)
	local data = p.Session.Data

	local inventory = data and data.Inventory

	if inventory then
		local skins = inventory.Skins
		local troops = inventory.Troops

		if skins and troops and not troops.Cowboy then
			troops.Cowboy = { Skin = "Default", Equipped = false }

			skins.Cowboy = {
				{ Name = "Default" }
			}

			p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Skins", skins)
			p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Troops", troops)
		end
	end
end

return COWBOY