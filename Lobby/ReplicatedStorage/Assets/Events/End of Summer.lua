shared()

local module = require("Network")
local channel = module.Channel("Session")

return {
	{
		Title = "Beach Scout",
		Image = 10488006471,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Scout then
				return
			end

			table.insert(skins.Scout, { Name = "Beach" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Scout then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Scout")
			end

			if data.Inventory.Skins.Scout.Beach then
				return false, string.format("You already own the %s skin!", "Beach")
			end

			return true
		end,
		Value = 225
	},
	{
		Title = "Beach Militant",
		Image = 10488004920,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Militant then
				return
			end

			table.insert(skins.Militant, { Name = "Beach" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Militant then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Militant")
			end

			if data.Inventory.Skins.Militant.Beach then
				return false, string.format("You already own the %s skin!", "Beach")
			end

			return true
		end,
		Value = 500
	},
	{
		Title = "BBQ Pyromancer",
		Image = 10488003451,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Pyromancer then
				return
			end

			table.insert(skins.Pyromancer, { Name = "Barbecue" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Pyromancer then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Pyromancer")
			end

			if data.Inventory.Skins.Pyromancer.Barbecue then
				return false, string.format("You already own the %s skin!", "Barbecue")
			end

			return true
		end,
		Value = 750
	},
	{
		Title = "Beach Minigunner",
		Image = 10488005975,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Minigunner then
				return
			end

			table.insert(skins.Minigunner, { Name = "Beach" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Minigunner then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Minigunner")
			end

			if data.Inventory.Skins.Minigunner.Beach then
				return false, string.format("You already own the %s skin!", "Beach")
			end

			return true
		end,
		Value = 1050
	},
	{
		Title = "Lifeguard Commander",
		Image = 10488007217,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Commander then
				return
			end

			table.insert(skins.Commander, { Name = "Lifeguard" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Commander then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Commander")
			end

			if data.Inventory.Skins.Commander.Lifeguard then
				return false, string.format("You already own the %s skin!", "Lifeguard")
			end

			return true
		end,
		Value = 1400
	}
}