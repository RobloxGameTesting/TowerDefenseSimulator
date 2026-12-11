shared()

local module = require("Network")
local channel = module.Channel("Session")

return {
	{
		Title = "Ducky Sniper",
		Image = 9378102786,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Sniper then
				return
			end

			table.insert(skins.Sniper, { Name = "Ducky" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Sniper then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Sniper")
			end

			if data.Inventory.Skins.Sniper.Ducky then
				return false, string.format("You already own the %s skin!", "Ducky")
			end

			return true
		end,
		Value = 225
	},
	{
		Title = "Ducky Soldier",
		Image = 9378103512,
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

			table.insert(skins.Soldier, { Name = "Ducky" })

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

			if data.Inventory.Skins.Soldier.Ducky then
				return false, string.format("You already own the %s skin!", "Ducky")
			end

			return true
		end,
		Value = 500
	},
	{
		Title = "Ducky Hunter",
		Image = 9378099553,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Hunter then
				return
			end

			table.insert(skins.Hunter, { Name = "Ducky" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Hunter then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Hunter")
			end

			if data.Inventory.Skins.Hunter.Ducky then
				return false, string.format("You already own the %s skin!", "Ducky")
			end

			return true
		end,
		Value = 750
	},
	{
		Title = "Ducky Militant",
		Image = 9378136278,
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

			table.insert(skins.Militant, { Name = "Ducky" })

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

			if data.Inventory.Skins.Militant.Ducky then
				return false, string.format("You already own the %s skin!", "Ducky")
			end

			return true
		end,
		Value = 1050
	},
	{
		Title = "Ducky Shotgunner",
		Image = 9378102266,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Shotgunner then
				return
			end

			table.insert(skins.Shotgunner, { Name = "Ducky" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Shotgunner then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Shotgunner")
			end

			if data.Inventory.Skins.Shotgunner.Ducky then
				return false, string.format("You already own the %s skin!", "Ducky")
			end

			return true
		end,
		Value = 1400
	},
	{
		Title = "Ducky Minigunner",
		Image = 9378101436,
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

			table.insert(skins.Minigunner, { Name = "Ducky" })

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

			if data.Inventory.Skins.Minigunner.Ducky then
				return false, string.format("You already own the %s skin!", "Ducky")
			end

			return true
		end,
		Value = 1750
	},
	{
		Title = "Ducky Commander",
		Image = 9378098303,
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

			table.insert(skins.Commander, { Name = "Ducky" })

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

			if data.Inventory.Skins.Commander.Ducky then
				return false, string.format("You already own the %s skin!", "Ducky")
			end

			return true
		end,
		Value = 2000
	},
	{
		Title = "Ducky Farm",
		Image = 9433442088,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Farm then
				return
			end

			table.insert(skins.Farm, { Name = "Ducky" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Farm then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Farm")
			end

			if data.Inventory.Skins.Farm.Ducky then
				return false, string.format("You already own the %s skin!", "Ducky")
			end

			return true
		end,
		Value = 2500
	},
	{
		Title = "Ducky Engineer",
		Image = 9433442546,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Engineer then
				return
			end

			table.insert(skins.Engineer, { Name = "Ducky" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Engineer then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Engineer")
			end

			if data.Inventory.Skins.Engineer.Ducky then
				return false, string.format("You already own the %s skin!", "Ducky")
			end

			return true
		end,
		Value = 3000
	}
}