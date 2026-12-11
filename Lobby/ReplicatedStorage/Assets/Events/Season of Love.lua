shared()

local module = require("Network")
local channel = module.Channel("Session")

return {
	{
		Title = "Valentines Scout",
		Image = 8808640218,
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

			table.insert(skins.Scout, { Name = "Valentines" })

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

			if data.Inventory.Skins.Scout.Valentines then
				return false, string.format("You already own the %s skin!", "Valentines")
			end

			return true
		end,
		Value = 100
	},
	{
		Title = "Valentines Soldier",
		Image = 8808640816,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Soldier then
				return
			end

			table.insert(skins.Soldier, { Name = "Valentines" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Soldier then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Soldier")
			end

			if data.Inventory.Skins.Soldier.Valentines then
				return false, string.format("You already own the %s skin!", "Valentines")
			end

			return true
		end,
		Value = 200
	},
	{
		Title = "Chocolatier Militant",
		Image = 8808641341,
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

			table.insert(skins.Militant, { Name = "Chocolatier" })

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

			if data.Inventory.Skins.Militant.Chocolatier then
				return false, string.format("You already own the %s skin!", "Chocolatier")
			end

			return true
		end,
		Value = 300
	},
	{
		Title = "Cupid Crook Boss",
		Image = 8808641872,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins["Crook Boss"] then
				return
			end

			table.insert(skins["Crook Boss"], { Name = "Cupid" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops["Crook Boss"] then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Crook Boss")
			end

			if data.Inventory.Skins["Crook Boss"].Cupid then
				return false, string.format("You already own the %s skin!", "Cupid")
			end

			return true
		end,
		Value = 350
	},
	{
		Title = "Valentines Cowboy",
		Image = 8808769324,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Cowboy then
				return
			end

			table.insert(skins.Cowboy, { Name = "Valentines" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Cowboy then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Cowboy")
			end

			if data.Inventory.Skins.Cowboy.Valentines then
				return false, string.format("You already own the %s skin!", "Valentines")
			end

			return true
		end,
		Value = 475
	},
	{
		Title = "Cupid Accelerator",
		Image = 8808642288,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Accelerator then
				return
			end

			table.insert(skins.Accelerator, { Name = "Cupid" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Accelerator then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Accelerator")
			end

			if data.Inventory.Skins.Accelerator.Cupid then
				return false, string.format("You already own the %s skin!", "Cupid")
			end

			return true
		end,
		Value = 600
	}
}