shared()

local module = require("Network")
local channel = module.Channel("Session")

return {
	{
		Title = "Basic Crate",
		Image = 5177997959,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Basic then
						crates.Basic = 0
					end

					crates.Basic += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 150
	},
	{
		Title = "Frost Crate",
		Image = 6778699919,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Frost then
						crates.Frost = 0
					end

					crates.Frost += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 225
	},
	{
		Title = "Frozen Emote",
		Image = 6778801201,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local emotes = inventory and inventory.Emotes

				if emotes then
					emotes.Frozen = { Equipped = false }

					channel:FireClient(p.Player, "Update", "Inventory.Emotes", emotes)

					return true
				end
			end
		end,
		Value = 300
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
		Value = 350
	},
	{
		Title = "Frost Crate",
		Image = 6778699919,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Frost then
						crates.Frost = 0
					end

					crates.Frost += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 450
	},
	{
		Title = "Raw Dinner Emote",
		Image = 6779086328,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local emotes = inventory and inventory.Emotes

				if emotes then
					emotes["Raw Dinner"] = { Equipped = false }

					channel:FireClient(p.Player, "Update", "Inventory.Emotes", emotes)

					return true
				end
			end
		end,
		Value = 500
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
		Value = 550
	},
	{
		Title = "Frost Crate",
		Image = 6778699919,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Frost then
						crates.Frost = 0
					end

					crates.Frost += 2

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 600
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
		Value = 650
	},
	{
		Title = "Frost Crates",
		Image = 6778699919,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Frost then
						crates.Frost = 0
					end

					crates.Frost += 2

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 700
	},
	{
		Title = "Recliner Emote",
		Image = 6779256928,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local emotes = inventory and inventory.Emotes

				if emotes then
					emotes.Recliner = { Equipped = false }

					channel:FireClient(p.Player, "Update", "Inventory.Emotes", emotes)

					return true
				end
			end
		end,
		Value = 850
	}
}