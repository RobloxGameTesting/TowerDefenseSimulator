local TURRET = {}
TURRET.Reward = "Turret Tower"
TURRET.Badge = 2124477836

function TURRET.Check(p)
	local data = p.Data

	if data then
		local inventory = data.Inventory

		local troops = inventory and inventory.Troops

		if troops then
			return not troops.Turret
		end
	end
end

function TURRET.Claim(p)
	local data = p.Session.Data

	local inventory = data and data.Inventory

	if inventory then
		local skins = inventory.Skins
		local troops = inventory.Troops

		if skins and troops and not troops.Turret then
			troops.Turret = { Skin = "Default", Equipped = false }

			skins.Turret = {
				{ Name = "Default" }
			}

			p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Skins", skins)
			p.Channel:FireClient(p.Session.Player, "Update", "Inventory.Troops", troops)
		end
	end
end

return TURRET