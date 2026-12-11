shared()

local module = require("Network")
local channel = module.Channel("Session")

return {
	{
		Title = "Pumpkin Crate",
		Image = 5902698900,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Pumpkin then
						crates.Pumpkin = 0
					end

					crates.Pumpkin += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 100
	},
	{
		Title = "Pumpkin Crate",
		Image = 5902698900,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Pumpkin then
						crates.Pumpkin = 0
					end

					crates.Pumpkin += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 150
	},
	{
		Title = "Coffin Emote",
		Image = 5900548032,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local emotes = inventory and inventory.Emotes

				if emotes then
					emotes.Coffin = { Equipped = false }

					channel:FireClient(p.Player, "Update", "Inventory.Emotes", emotes)

					return true
				end
			end
		end,
		Value = 225
	},
	{
		Title = "Spooky Crate",
		Image = 5797457085,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Spooky then
						crates.Spooky = 0
					end

					crates.Spooky += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 260
	},
	{
		Title = "Pumpkin Crate",
		Image = 5902698900,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Pumpkin then
						crates.Pumpkin = 0
					end

					crates.Pumpkin += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 300
	},
	{
		Title = "Spooky Crate",
		Image = 5797457085,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Spooky then
						crates.Spooky = 0
					end

					crates.Spooky += 1

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 350
	},
	{
		Title = "Demon Swing",
		Image = 5900547542,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local emotes = inventory and inventory.Emotes

				if emotes then
					emotes["Demon Swing"] = { Equipped = false }

					channel:FireClient(p.Player, "Update", "Inventory.Emotes", emotes)

					return true
				end
			end
		end,
		Value = 450
	},
	{
		Title = "2 Pumpkin Crates",
		Image = 5902698900,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Pumpkin then
						crates.Pumpkin = 0
					end

					crates.Pumpkin += 2

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 500
	},
	{
		Title = "2 Spooky Crates",
		Image = 5797457085,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Spooky then
						crates.Spooky = 0
					end

					crates.Spooky += 2

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 550
	},
	{
		Title = "Couldron",
		Image = 5900547842,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local emotes = inventory and inventory.Emotes

				if emotes then
					emotes.Couldron = { Equipped = false }

					channel:FireClient(p.Player, "Update", "Inventory.Emotes", emotes)

					return true
				end
			end
		end,
		Value = 650
	},
	{
		Title = "2 Spooky Crates",
		Image = 5797457085,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Spooky then
						crates.Spooky = 0
					end

					crates.Spooky += 2

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 700
	},
	{
		Title = "3 Spooky Crates",
		Image = 5797457085,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Spooky then
						crates.Spooky = 0
					end

					crates.Spooky += 3

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 850
	},
	{
		Title = "4 Spooky Crates",
		Image = 5797457085,
		Function = function(p)
			local data = p.Data

			if data then
				local inventory = data.Inventory

				local crates = inventory and inventory.Crates

				if crates then
					if not crates.Spooky then
						crates.Spooky = 0
					end

					crates.Spooky += 4

					channel:FireClient(p.Player, "Update", "Inventory.Crates", crates)

					return true
				end
			end
		end,
		Value = 1100
	}
}