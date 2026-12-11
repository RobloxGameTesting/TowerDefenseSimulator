local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons2 = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Seasons = require(ReplicatedStorage.Shared.Data.Seasons)
local ItemPickupType = Enum2.ItemPickupType

local function getNPCIcon(value: string)
	local v = string.sub(value, #value - 6) == " Legacy"

	if v then
		value = string.sub(value, 1, #value - 7)
	end

	if value and value ~= "" then
		return (v and Icons.LegacyEnemies or Icons.Enemies)[value] or "rbxassetid://15913919212"
	end

	return ""
end

local ClientItemPickupData = {
	[ItemPickupType.StarBattery] = {
		ModelName = "StarBattery",
		SoundName = "Shell",
		Icon = 136854065383009,
		AlwaysShow = true,
		OnSpawn = function(p)
			p.model.Trail.Enabled = false
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end
	},
	[ItemPickupType.PhilipsRazor] = {
		ModelName = "PhilipsRazor",
		Icon = Seasons.Seasons["Philips x TDS"].currency.icon,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Shell] = {
		ModelName = "Shell",
		Icon = Seasons.Seasons["End of Summer"].currency.icon,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Pumpkin] = {
		ModelName = "Pumpkin",
		SoundName = "Shell",
		Icon = Seasons.Seasons["Lunar Overture"].currency.icon,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.CandyCorn] = {
		ModelName = "CandyCorn",
		SoundName = "Shell",
		Icon = Seasons.Seasons["Hexscape Event"].currency.icon,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Bell] = {
		ModelName = "Bell",
		SoundName = "Shell",
		Icon = Seasons.Seasons["Operation I.C.E"].currency.icon,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Duck] = {
		ModelName = "Duck",
		SoundName = "Shell",
		Icon = Seasons.Seasons["Ducky Revenge"].currency.icon,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.BeachBall] = {
		ModelName = "BeachBall",
		SoundName = "Shell",
		Icon = Seasons.Seasons["Surf & Turf"].currency.icon,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.CandyCane] = {
		ModelName = "CandyCane",
		Icon = Seasons.Seasons["Violent Night"].currency.icon,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Gumdrop] = {
		ModelName = "Gumdrop",
		SoundName = "Shell",
		Icon = 109967561334777,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Cookie] = {
		ModelName = "Cookie",
		SoundName = "Cookie",
		Icon = Seasons.Seasons["Krampus' Revenge"].currency.icon,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Battery] = {
		ModelName = "Battery",
		Icon = Icons2.Battery,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.StarCannonBattery] = {
		ModelName = "StarCannonBattery",
		SoundName = "Cookie",
		Icon = Icons2.Battery,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false

			for _, emitter in p.model.CollectAttachment:GetChildren() do
				if emitter:IsA("ParticleEmitter") then
					emitter:Emit(tonumber(emitter:GetAttribute("EmitCount")) or 1)
				end
			end
		end
	},
	[ItemPickupType.Cash] = {
		ModelName = "Cash",
		SoundName = "Shell",
		Icon = Icons2.Cash,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				for _, emitter in p.model.Center:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter:Emit(tonumber(emitter:GetAttribute("EmitCount")) or 1)
					end
				end

				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Coin] = {
		ModelName = "Coin",
		SoundName = "Shell",
		Icon = Icons2.Coins,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				for _, emitter in p.model.Center:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter:Emit(tonumber(emitter:GetAttribute("EmitCount")) or 1)
					end
				end

				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.XP] = {
		ModelName = "XP",
		SoundName = "Shell",
		Icon = Icons2.Experience,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				for _, emitter in p.model.Center:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter:Emit(tonumber(emitter:GetAttribute("EmitCount")) or 1)
					end
				end

				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Gem] = {
		ModelName = "Gem",
		SoundName = "Shell",
		Icon = Icons2.Gems,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				for _, emitter in p.model.Center:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter:Emit(tonumber(emitter:GetAttribute("EmitCount")) or 1)
					end
				end

				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.EnemyLorebook] = {
		ModelName = "Lorebook",
		SoundName = "Shell",
		Icon = Icons2.LogBook,
		Height = 1,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)

			local imageLabel = p.model.Icon.SurfaceGui.ImageLabel
			local name = p.data.name
			local v = string.sub(name, #name - 6) == " Legacy"

			if v then
				name = string.sub(name, 1, #name - 7)
			end

			imageLabel.Image = name
				and name ~= ""
				and ((v and Icons.LegacyEnemies or Icons.Enemies)[name] or "rbxassetid://15913919212")
				or ""
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.SnowCharm] = {
		ModelName = "SnowCharm",
		SoundName = "BattlepassDrop",
		Icon = 128884225767916,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Bunz] = {
		ModelName = "Bunz",
		SoundName = "Shell",
		Icon = 86790225450686,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	},
	[ItemPickupType.Fragment] = {
		ModelName = "Fragment",
		SoundName = "BattlepassDrop",
		Icon = 104346146511498,
		OnSpawn = function(p)
			p.model.Trail.Enabled = true
			task.delay(1, function()
				for _, emitter in p.model.Center:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter:Emit(tonumber(emitter:GetAttribute("EmitCount")) or 1)
					end
				end

				p.model.Trail.Enabled = false
			end)
		end,
		OnPickup = function(p)
			p.model.Trail.Enabled = false
		end
	}
}

local Models = ReplicatedStorage.Assets.ItemPickups.Models

for _, part in pairs(Models:GetChildren()) do
	if not part:IsA("BasePart") then
		continue
	end

	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
end

return ClientItemPickupData