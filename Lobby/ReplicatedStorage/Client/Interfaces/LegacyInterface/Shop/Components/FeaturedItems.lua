local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Elements = require(script.Parent.Elements)
local Fusion = require(Shared.UI.Fusion)
local Hydrate = Fusion.Hydrate
local New = Fusion.New
local value = Fusion.Value
local Children = Fusion.Children
local ForValues = Fusion.ForValues
local Computed = Fusion.Computed
local OnChange = Fusion.OnChange

local featuredItems = Elements.FeaturedItems
local parent = script.Parent.Parent.Parent
SharedComponents = parent.Components
local StoreController2 = require(parent.Controllers.StoreController)
StoreController = StoreController2
local ItemController2 = require(parent.Controllers.ItemController)
ItemController = ItemController2
Components = script.Parent

local FeaturedItem2 = require(Components.FeaturedItem)
FeaturedItem = FeaturedItem2
local Timer2 = require(Components.Timer)
Timer = Timer2
local Comma2 = require(Shared.UI.Comma)
Comma = Comma2

local function resolveItem(p)
	local kind = p.Type
	local value2 = p.Value

	local v = nil

	if kind == "Tower" then
		v = ItemController.tower
	elseif kind == "Crate" then
		v = ItemController.crate
	end

	if not v then
		return
	end

	local v2 = v(ItemController, value2)

	if not v2 then
		return
	end

	local v3 = {}

	if kind == "Tower" or kind == "Crate" then
		v3.Icon = v2.info.Preview.Icon
		v3.Rarity = "Basic"
	end

	return { v3, v2 }
end

return function(data)
	local _ = { Basic = 1000, Rare = 2000, Legendary = 5000 }

	local v = {
		Basic = Color3.fromRGB(255, 255, 255),
		Rare = Color3.fromRGB(0, 255, 0),
		Legendary = Color3.fromRGB(255, 0, 0)
	}

	local clone = featuredItems:Clone()
	local udim = data.IsSmall and UDim2.fromOffset(290, 0) or clone.Size
	local v2 = value(0)

	local isSmall = data.IsSmall

	ItemController:init()

	local new = New("Frame")
	local v3 = {
		["Position"] = nil,
		["Position"] = nil,
		Position = data.Position or clone.Position,
		AnchorPoint = data.AnchorPoint or clone.AnchorPoint,
		BackgroundTransparency = 1
	}
	local size

	if isSmall then
		size = UDim2.fromOffset(290, 0)
	else
		size = Computed(function()
			local v4 = v2:get()
			return UDim2.fromOffset(udim.X.Offset, v4)
		end)
	end

	v3.Size = size

	local hydrate = Hydrate(clone)
	local v4 = {
		["Size"] = nil,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0),
		[OnChange("AbsoluteSize")] = function(p)
			v2:set(p.Y)
		end
	}

	local function fn(list) -- 1 equivalent call inferred from this helper
		if isSmall then
			return { list[1], list[2], list[3], list[4] }
		end

		return list
	end

	v4[Children] = { Hydrate(clone.Holder)({
			[Children] = { ForValues(Computed(function()
					return fn(data.Items:get()) -- inferred equivalent call
				end), function(p)
					local v5, v6 = unpack(resolveItem(p))

					if v5 then
						return FeaturedItem({
							Rarity = v5.Rarity,
							RarityColor = v[v5.Rarity],
							Item = v6,
							Icon = "rbxassetid://" .. v5.Icon,
							IconSize = UDim2.fromScale(0.8, 0.8),
							Clicked = function()
								if data.OpenItem then
									data.OpenItem(p)
								end
							end
						})
					end

					return nil
				end, function(instance)
					instance:Destroy()
				end) }
		}) }
	v3[Children] = hydrate(v4)
	return new(v3)
end