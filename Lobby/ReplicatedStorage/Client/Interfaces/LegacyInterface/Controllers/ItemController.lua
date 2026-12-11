local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local CrateData = require(ReplicatedStorage.Shared.Modules.CrateData)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local LazyLoader = require(ReplicatedStorage.Shared.UI.LazyLoader)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Towers = Icons.Towers

local folder = Content("Nametag")
local folder2 = Content("Flair")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local content2 = Content("Consumables")
local content3 = Content("Sticker")
local Emotes = Assets:WaitForChild("Emotes")
local Totems = Assets:WaitForChild("Totems")

local value = workspace:WaitForChild("Type").Value

local colors = {
	[Enum2.SkinRarity.Common] = Color3.fromRGB(255, 255, 255),
	[Enum2.SkinRarity.Uncommon] = Color3.fromRGB(85, 255, 127),
	[Enum2.SkinRarity.Rare] = Color3.fromRGB(0, 170, 255),
	[Enum2.SkinRarity.Legendary] = Color3.fromRGB(170, 85, 255),
	[Enum2.SkinRarity.Golden] = Color3.fromRGB(255, 223, 0),
	[Enum2.SkinRarity.Ultimate] = Color3.fromRGB(255, 67, 174),
	[Enum2.SkinRarity.Exclusive] = Color3.fromRGB(255, 0, 0),
	[Enum2.SkinRarity.Event] = Color3.fromRGB(255, 0, 0)
}

local colors2 = {
	[Enum2.ConsumableRarity.Common] = Color3.fromRGB(255, 255, 255),
	[Enum2.ConsumableRarity.Uncommon] = Color3.fromRGB(85, 255, 127),
	[Enum2.ConsumableRarity.Rare] = Color3.fromRGB(0, 170, 255),
	[Enum2.ConsumableRarity.Epic] = Color3.fromRGB(170, 85, 255),
	[Enum2.ConsumableRarity.Legendary] = Color3.fromRGB(255, 223, 0),
	[Enum2.ConsumableRarity.Exclusive] = Color3.fromRGB(255, 0, 0)
}

local v = {
	Uncategorized = { Sort = 0, Color = Color3.fromRGB(255, 255, 255) },
	Starter = { Sort = 1, Color = Color3.fromRGB(255, 255, 255) },
	Intermediate = { Sort = 2, Color = Color3.fromRGB(255, 255, 255) },
	Advanced = { Sort = 3, Color = Color3.fromRGB(255, 255, 255) },
	Hardcore = { Sort = 4, Color = Color3.fromRGB(153, 77, 228) },
	Evolved = { Sort = 5, Color = Color3.fromRGB(0, 208, 212) },
	Exclusive = { Sort = 6, Color = Color3.fromRGB(225, 20, 20) },
	Consumables = { Sort = 1, Color = Color3.fromRGB(0, 170, 255) },
	Robux = { Sort = 2, Color = Color3.fromRGB(85, 255, 127) },
	Uncommon = { Sort = 1, Color = colors2[Enum2.ConsumableRarity.Uncommon] },
	Rare = { Sort = 2, Color = colors2[Enum2.ConsumableRarity.Rare] },
	Epic = { Sort = 3, Color = colors2[Enum2.ConsumableRarity.Epic] },
	Legendary = { Sort = 4, Color = colors2[Enum2.ConsumableRarity.Legendary] }
}

local v2 = { categories = {}, remoteCrates = {}, changed = Signal.new() }

v2.__index = v2

function v2:init(callback)
	self:_getInfo()

	callback()
end

function v2:_getInfo()
	local towers = self.categories.towers or {}
	self.categories.towers = towers

	for _, child in pairs(Content("Tower"):GetChildren()) do
		local name = child.Name

		local asset = Asset("Troops", name)
		local asset2 = Asset("Troops", name, nil, "PVP")

		if asset2 == asset then
			asset2 = nil
		end

		if not asset then
			continue
		end

		local v3 = Towers[name] or {}

		local skins = {
			{
				Skin = "Default",
				Icon = v3.Default or asset.Properties.Preview.Icon,
				Rarity = "Common",
				RarityColor = colors[Enum2.SkinRarity.Common]
			}
		}

		local skinData = asset.Properties.SkinData or {}

		for k in pairs(asset.Skins) do
			local v4 = skinData[k] or {}

			if k == "Default" then
				continue
			end

			local rarity = v4.Rarity or 0
			local rarity2 = Enum2.SkinRarity.ToString(rarity) or "Common"

			tbl.insert(skins, {
				Skin = k,
				DisplayName = v4.DisplayName,
				Icon = v3[k] or v4.Icon or skins[1].Icon,
				RarityColor = colors[rarity] or colors[Enum2.SkinRarity.Common],
				Rarity = rarity2,
				Creators = v4.Creators,
				Price = v4.Price
			})
		end

		local category = Enum2.TowerCategory.ToString(asset.Properties.Category) or "Uncategorized"

		towers[name:lower()] = {
			name = name,
			type = "tower",
			category = category,
			stats = asset.Stats,
			pvpStats = asset2 and asset2.Stats,
			skins = skins,
			info = asset.Properties
		}
	end

	local emotes = {}
	self.categories.emotes = emotes

	for _, child in pairs(Emotes:GetChildren()) do
		local info = Asset("NewEmotes", child.Name)

		if info then
			emotes[child.Name:lower()] = {
				name = child.Name,
				type = "emote",
				category = "Uncategorized",
				info = info
			}
		end
	end

	local stickers = {}
	self.categories.stickers = stickers

	for _, child in pairs(content3:GetChildren()) do
		stickers[child.Name:lower()] = {
			name = child.Name,
			type = "sticker",
			category = "Uncategorized",
			info = Asset("Stickers", child.Name)
		}
	end

	local tags = {}
	self.categories.tags = tags

	for _, moduleScript in pairs(folder:GetDescendants()) do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local info = Asset("NewTags", moduleScript.Name)

		if info then
			tags[moduleScript.Name:lower()] = {
				type = "tag",
				name = moduleScript.Name,
				category = "Uncategorized",
				rarity = info.Rarity,
				rarityColor = colors[info.Rarity] or colors[Enum2.SkinRarity.Common],
				info = info
			}
		end
	end

	local flairs = {}
	self.categories.flairs = flairs

	for _, moduleScript in pairs(folder2:GetDescendants()) do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local info = Asset("Flairs", moduleScript.Name)

		if info then
			flairs[moduleScript.Name:lower()] = {
				type = "flair",
				name = moduleScript.Name,
				category = "Uncategorized",
				rarity = info.Rarity,
				rarityColor = colors[info.Rarity] or colors[Enum2.SkinRarity.Common],
				info = info
			}
		end
	end

	local charms = {}
	self.categories.charms = charms

	for _, child in pairs(Totems:GetChildren()) do
		local info = Asset("NewTotems", child.Name)

		if info then
			charms[child.Name:lower()] = {
				type = "charm",
				name = child.Name,
				category = "Uncategorized",
				info = info
			}
		end
	end

	local consumables = {}
	self.categories.consumables = consumables

	for _, child in pairs(content2:GetChildren()) do
		local info = Asset("Consumables", child.Name)

		if not info then
			continue
		end

		local v3 = Enum2.ConsumableRarity.ToString(info.Rarity) or "Uncategorized"

		local category = v3 == "Common" and "Uncategorized" or v3

		consumables[child.Name:lower()] = {
			type = "consumable",
			name = child.Name,
			category = category,
			rarity = info.Rarity,
			rarityColor = colors2[info.Rarity] or colors[Enum2.SkinRarity.Common],
			info = info
		}
	end

	if value ~= "Lobby" then
		return
	end

	local remoteCrates = v2.remoteCrates

	local crates = {}
	self.categories.crates = crates

	local clone = tbl.deepClone(CrateData)

	for _, info in pairs(clone) do
		local name = info.Name

		local remoteCrate = remoteCrates[name]

		if not (not info.Remote or remoteCrate) then
			continue
		end

		local backup = info.Backup

		info.Daily = backup.Daily
		info.DailyOnly = backup.DailyOnly
		info.Price = backup.Price
		info.Weights = backup.Weights

		for k, v3 in backup do
			info[k] = v3
		end

		if remoteCrate then
			info.Contents = remoteCrate.Contents or info.Contents
			info.Daily = remoteCrate.Daily or info.Daily
			local dailyOnly

			if remoteCrate.DailyOnly == nil then
				dailyOnly = info.DailyOnly
			else
				dailyOnly = remoteCrate.DailyOnly
			end

			info.DailyOnly = dailyOnly
			local price

			if remoteCrate.Price ~= false then
				price = remoteCrate.Price or info.Price
			end

			info.Price = price
		end

		local price = info.Price

		if price then
			price.Type = Enum2.CurrencyType.ToString(price.Type) or price.Type
		end

		local category = info.Category

		local content = info.Contents or {}

		local category2 = category == Enum2.CrateCategory.Default and "Uncategorized"
			or Enum2.CrateCategory.ToString(category)

		local contentType = info.Consumables and "consumables" or "skins"

		if contentType == "consumables" then
			content = {
				amount = info.Consumables.Amount,
				rarities = info.Consumables.Rarities,
				items = {}
			}

			if info.Consumables.Items then
				for _, item in info.Consumables.Items do
					local v3 = consumables[item:lower()]

					if v3 then
						tbl.insert(content.items, v3)
					end
				end
			else
				for k in info.Consumables.Rarities do
					for _, consumable in self.categories.consumables do
						if consumable.rarity == k then
							tbl.insert(content.items, consumable)
						end
					end
				end
			end
		end

		crates[name:lower()] = {
			name = name,
			type = "crate",
			category = category2,
			contentType = contentType,
			content = content,
			info = info
		}
	end

	v2.changed:Fire()
end

function v2:category(value2)
	return assert(self.categories[value2:lower()], "Category not found: " .. value2:lower())
end

function v2.listCategories(p)
	local v3 = {}

	for k in pairs(p.categories) do
		tbl.insert(v3, k)
	end

	return v3
end

function v2:subcategorize(p)
	local category = self:category(p)
	local v3 = {}
	local v4 = {}

	for _, v5 in pairs(category) do
		local v6 = v3[v5.category]

		if v6 then
			tbl.insert(v6.items, v5)
		else
			local v7 = v[v5.category] or { Sort = 999, Color = Color3.new(1, 1, 1) }

			local v8 = {
				items = { v5 },
				name = v5.category,
				color = v7.Color,
				sort = v7.Sort
			}

			v3[v5.category] = v8
			tbl.insert(v4, v8)
		end
	end

	tbl.sort(v4, function(p2, p3): boolean
		return p2.sort < p3.sort
	end)

	return v4
end

function v2.getSkinChance(_, p, p2): number
	assert(p.type == "skin", "Skin expected")
	assert(p2.type == "crate", "Crate expected")

	return 0
end

function v2:tower(value2)
	local lower = value2:lower()
	return assert(self:category("towers")[lower], "tower not found: " .. lower)
end

function v2:emote(value2)
	local lower = value2:lower()
	return assert(self:category("emotes")[lower], "emote not found: " .. lower)
end

function v2:sticker(value2)
	local lower = value2:lower()
	return assert(self:category("stickers")[lower], "sticker not found: " .. lower)
end

function v2:crate(value2)
	local lower = value2:lower()
	return assert(self:category("crates")[lower], "crate not found: " .. lower)
end

function v2:tag(value2)
	local lower = value2:lower()
	return assert(self:category("tags")[lower], "tag not found: " .. lower)
end

function v2:flair(value2)
	local lower = value2:lower()
	return assert(self:category("fairs")[lower], "flair not found: " .. lower)
end

function v2:totem(value2)
	local lower = value2:lower()
	return assert(self:category("totems")[lower], "totem not found: " .. lower)
end

function v2:consumable(value2)
	local lower = value2:lower()
	return assert(self:category("consumables")[lower], "consumable not found: " .. lower)
end

function v2:skin(value2, value3)
	local tower = self:tower(value2:lower())
	assert(tower, "tower not found: " .. value2)
	local info = nil

	for _, skin in pairs(tower.skins) do
		if skin.Skin:lower() == value3:lower() then
			info = skin
			break
		end
	end

	if not info then
		error("skin not found: " .. value3 .. " for tower: " .. value2)
	end

	return {
		name = value3,
		displayName = info.DisplayName,
		type = "skin",
		tower = tower,
		info = info,
		category = "Uncategorized"
	}
end

function v2:skins(value2)
	local lower = value2:lower()
	local v3 = {}

	for _, tower in pairs(self:category("towers")) do
		for _, skin in pairs(tower.skins) do
			if skin.Skin:lower() == lower then
				tbl.insert(v3, {
					name = lower,
					type = "skin",
					tower = tower,
					info = skin,
					category = "Uncategorized"
				})
			end
		end
	end

	return v3
end

function v2:crates()
	return self:category("crates")
end

function v2:setRemoteCrates(remoteCrates)
	if tbl.deepCompare(self.remoteCrates, remoteCrates) then
		return
	end

	v2.remoteCrates = remoteCrates
	self:_getInfo()
end

function v2:getCratesFromTower(p)
	assert(p.type == "tower", "item is not a tower")

	local crates = {}

	for _, v3 in pairs(self:category("crates")) do
		local contents = v3.info.Contents

		for _, content in pairs(contents) do
			if tbl.find(content, p.name) then
				tbl.insert(crates, v3)
				break
			end
		end
	end

	return crates
end

function v2:getCrateFromSkin(data)
	assert(data.type == "skin", "item is not a skin")

	for _, crate in pairs(self:category("crates")) do
		if crate.contentType ~= "skins" then
			continue
		end

		local content = crate.info.Contents[data.name]

		if content and tbl.find(content, data.tower.name) then
			return crate
		end
	end
end

local v3 = {}

function v2:getPurchaseType(p)
	local info = p.info

	if not (info and info.Price) then
		return
	end

	local kind = info.Price.Type
	local v4 = Enum2.CurrencyType.ToString(kind) or kind

	local v5 = info.Price.Value

	if v4 == "Robux" and info.Price.Id then
		local v6 = v3[p] or MarketplaceService:GetProductInfo(info.Price.Id, Enum.InfoType.Product)
		v3[p] = v6

		v5 = v6.PriceInRobux
	end

	return v4, v5, info.Price.Id
end

function v2:isRobuxPurchase(p)
	local purchaseType, v4, v5 = self:getPurchaseType(p)
	return purchaseType == "Robux", v4, v5
end

function v2.getPrice(_, p)
	local info = p.info

	if info and info.Price then
		return info.Price.Value
	end
end

function v2.getPurchaseData(_, p)
	local info = p.info

	if not info then
		return
	end

	local gamepass = info.Price and info.Gamepass
	return info.Price, gamepass
end

function v2.getGamepassData(_, p)
	local info = p.info

	if info then
		return info.Gamepass
	end
end

function v2.getRank(_, p)
	local info = p.info
	return if info and info.Rank then info.Rank else 0
end

function v2.getDescription(_, p)
	local info = p.info

	if info then
		return info.Description or ""
	end
end

function v2.getStats(_, p)
	return assert(p.stats, "getStats: passed item has no stats")
end

function v2.getSkins(_, p)
	return assert(p.skins, "getSkins: passed item has no skins")
end

return LazyLoader(v2)