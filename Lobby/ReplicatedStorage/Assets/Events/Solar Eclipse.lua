shared()

local module = require("Network")
local channel = module.Channel("Session")

return {
	{
		Title = "Eclipse Scout",
		Image = 7972183361,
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

			table.insert(skins.Scout, { Name = "Eclipse" })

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

			if data.Inventory.Skins.Scout.Eclipse then
				return false, string.format("You already own the %s skin!", "Eclipse")
			end

			return true
		end,
		Value = 150
	},
	{
		Title = "Torchlight Emote",
		Image = 7990102631,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local emotes = inventory and inventory.Emotes

				if emotes then
					emotes.Torchlight = { Equipped = false }

					channel:FireClient(p.Player, "Update", "Inventory.Emotes", emotes)

					return true
				end
			end
		end,
		Value = 225
	},
	{
		Title = "Premium Crate",
		Image = 5798487154,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Premium then
						crates.Premium = 0
					end

					crates.Premium += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 300
	},
	{
		Title = "Vampire Slayer Hunter",
		Image = 7972185166,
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

			table.insert(skins.Hunter, { Name = "Vampire Slayer" })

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

			if data.Inventory.Skins.Hunter["Vampire Slayer"] then
				return false, string.format("You already own the %s skin!", "Vampire Slayer")
			end

			return true
		end,
		Value = 350
	},
	{
		Title = "Candy Throw Emote",
		Image = 7990102059,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local emotes = inventory and inventory.Emotes

				if emotes then
					emotes["Candy Throw"] = { Equipped = false }

					channel:FireClient(p.Player, "Update", "Inventory.Emotes", emotes)

					return true
				end
			end
		end,
		Value = 450
	},
	{
		Title = "Eclipse Mortar",
		Image = 7972187295,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Mortar then
				return
			end

			table.insert(skins.Mortar, { Name = "Eclipse" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Mortar then
				return
					false,
					string.format("You do not own the %s tower yet! Unlock this tower before redeeming.", "Mortar")
			end

			if data.Inventory.Skins.Mortar.Eclipse then
				return false, string.format("You already own the %s skin!", "Eclipse")
			end

			return true
		end,
		Value = 500
	},
	{
		Title = "Deluxe Crate",
		Image = 5853271555,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Deluxe then
						crates.Deluxe = 0
					end

					crates.Deluxe += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 550
	},
	{
		Title = "Crusader Minigunner",
		Image = 7972187960,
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

			table.insert(skins.Minigunner, { Name = "Crusader" })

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

			if data.Inventory.Skins.Minigunner.Crusader then
				return false, string.format("You already own the %s skin!", "Crusader")
			end

			return true
		end,
		Value = 600
	},
	{
		Title = "Eclipse Ranger",
		Image = 7972189067,
		Function = function(p)
			local data = p.Data

			local inventory = data and data.Inventory

			if not inventory then
				return
			end

			local skins = inventory.Skins

			if not skins.Ranger then
				return
			end

			table.insert(skins.Ranger, { Name = "Eclipse" })

			channel:FireClient(p.Player, "Update", "Inventory.Skins", skins)

			return true
		end,
		Claim = function(p)
			local data = p.Data

			if not data then
				return false
			end

			if not data.Inventory.Troops.Ranger then
				return false, string.format("You do not own the %s tower yet! Unlock this tower redeeming.", "Ranger")
			end

			if data.Inventory.Skins.Ranger.Eclipse then
				return false, string.format("You already own the %s skin!", "Eclipse")
			end

			return true
		end,
		Value = 650
	},
	{
		Title = "Axe Throw Emote",
		Image = 7990100957,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local emotes = inventory and inventory.Emotes

				if emotes then
					emotes["Axe Throw"] = { Equipped = false }

					channel:FireClient(p.Player, "Update", "Inventory.Emotes", emotes)

					return true
				end
			end
		end,
		Value = 700
	},
	{
		Title = "Eclipse Accelerator",
		Image = 7972189846,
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

			table.insert(skins.Accelerator, { Name = "Eclipse" })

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

			if data.Inventory.Skins.Accelerator.Eclipse then
				return false, string.format("You already own the %s skin!", "Eclipse")
			end

			return true
		end,
		Value = 850
	},
	{
		Title = "Eclipse Commander",
		Image = 7972188533,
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

			table.insert(skins.Commander, { Name = "Eclipse" })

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

			if data.Inventory.Skins.Commander.Eclipse then
				return false, string.format("You already own the %s skin!", "Eclipse")
			end

			return true
		end,
		Value = 900
	}
}