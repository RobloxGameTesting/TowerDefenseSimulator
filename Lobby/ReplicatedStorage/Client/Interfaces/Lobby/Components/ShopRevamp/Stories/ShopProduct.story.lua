local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ShopProduct = require(script.Parent.Parent.Components.ShopProduct)

local createElement = React.createElement

local function Story(p)
	local evolved = p.controls.evolved
	local featuredHero = p.controls.featuredHero
	local v = p.controls.gamepassAvailable and not evolved
	local mapLocked = p.controls.mapLocked
	local v2 = evolved and "EvolvedOperator" or v and (mapLocked and "Saboteur" or "Pursuit") or "Accelerator"
	local unlockRequirement = mapLocked and "Polluted Wasteland II" or nil
	local v3 = { currency = Enum2.CurrencyType.Coins, value = 7500 }

	local v4 = {
		type = "tower",
		tower = v2,
		evolvesFrom = evolved and "Scout" or nil,
		evolutionLevel = evolved and 20 or nil,
		locked = p.controls.locked,
		lockedMessage = not mapLocked and (v and "REACH LEVEL 100 TO UNLOCK TOWER!" or "REACH LEVEL 50 TO UNLOCK TOWER!") or nil,
		unlockRequirement = unlockRequirement
	}

	local v5 = {
		BackgroundColor3 = Color3.fromRGB(20, 20, 20),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1)
	}

	local v6 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		ItemType = "tower",
		Position = UDim2.fromScale(0.5, 0.5),
		Rarity = Enum2.TowerCategory.Advanced,
		Size = 0,
		componentType = 0,
		cost = 0,
		costs = 0,
		gamepassId = 0,
		gamepassPrice = 0,
		item = 0,
		locked = 0,
		lockedMessage = 0,
		onUnlockRequirementClick = 0,
		price = "7,500",
		productName = 0,
		purchase = 0,
		subText = 0,
		unlockRequirement = 0
	}
	local size

	if featuredHero then
		size = UDim2.fromOffset(480, 250)
	else
		size = UDim2.fromOffset(240, 356)
	end

	v6.Size = size
	v6.componentType = featuredHero and "FeaturedHero" or nil
	local cost

	if not (evolved or p.controls.locked) then
		cost = v3
	end

	v6.cost = cost
	local costs

	if evolved then
		costs = {
			{ currency = Enum2.CurrencyType.Gems, value = 2500 },
			{ currency = Enum2.CurrencyType.Coins, value = 25000 }
		}
	else
		costs = not p.controls.locked and { v3 } or nil
	end

	v6.costs = costs

	v6.gamepassId = v and (mapLocked and 1804464267 or 9735384) or nil

	v6.gamepassPrice = v and (mapLocked and 499 or 1500) or nil
	v6.item = v4
	v6.locked = p.controls.locked
	v6.lockedMessage = mapLocked and "Beat \"Polluted Wasteland II\" to buy this tower." or v4.lockedMessage
	v6.onUnlockRequirementClick = mapLocked and function() end or nil

	v6.productName = v2
	function v6.purchase() end
	v6.subText = evolved and "Evolved" or "Advanced"
	v6.unlockRequirement = unlockRequirement
	return createElement("Frame", v5, { Product = createElement(ShopProduct, v6) })
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		evolved = false,
		featuredHero = false,
		gamepassAvailable = true,
		locked = false,
		mapLocked = false
	},
	story = Story
}