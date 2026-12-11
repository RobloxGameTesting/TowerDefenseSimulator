local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RarityGroup = require(script.Parent.RarityGroup)
local React = require(ReplicatedStorage.Shared.UI.React)
local module = require("../../Utility/SpinWheelChances/SpinWheelRewardData")
local module2 = require("../../Utility/SpinWheelChances/Utils")

local createElement = React.createElement

local function compareRewardEntries(a, b): boolean -- 1 equivalent call inferred from this helper
	if a.rarity ~= b.rarity then
		return a.rarity < b.rarity
	end

	if a.exactBasisPoints == b.exactBasisPoints then
		return a.layoutOrder < b.layoutOrder
	end

	return a.exactBasisPoints > b.exactBasisPoints
end

local function sortEntries(shownRewardKeys)
	local entries = {}

	for k, entry in module.Entries do
		entries[k] = entry
	end

	table.sort(entries, function(a, b)
		if a.rarity ~= b.rarity then
			return a.rarity < b.rarity
		end

		if shownRewardKeys then
			local isRewardCurrent = module2.IsRewardCurrent(a, shownRewardKeys)

			if isRewardCurrent ~= module2.IsRewardCurrent(b, shownRewardKeys) then
				return isRewardCurrent
			end
		end

		return compareRewardEntries(a, b) -- inferred equivalent call
	end)

	return entries
end

local function RewardList(p)
	local shownRewardKeys = p.shownRewardKeys
	local v = sortEntries(shownRewardKeys)
	local v2 = {
		layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 30),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 2),
			PaddingTop = UDim.new(0, 3)
		})
	}

	local layoutOrder = 1
	local v3 = nil
	local rarity = nil
	local entries = {}

	local function flushActiveGroup()
		if not (v3 and rarity) then
			return
		end

		v2[`RarityGroup_{v3}`] = createElement(RarityGroup, {
			displayBasisPoints = entries[1].rarityBasisPoints,
			entries = entries,
			layoutOrder = layoutOrder,
			rarity = rarity,
			shownRewardKeys = shownRewardKeys
		})

		layoutOrder += 1
		v3 = nil
		rarity = nil
		entries = {}
	end

	for _, v4 in v do
		local rarity2 = tostring(v4.rarity)

		if v3 ~= rarity2 then
			flushActiveGroup()

			v3 = rarity2
			rarity = v4.rarity
		end

		table.insert(entries, v4)
	end

	flushActiveGroup()

	return createElement(React.Fragment, {}, v2)
end

return React.memo(RewardList)