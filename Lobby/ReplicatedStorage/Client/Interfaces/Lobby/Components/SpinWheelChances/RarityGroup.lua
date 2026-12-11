local ReplicatedStorage = game:GetService("ReplicatedStorage")

local module = require("../../Utility/SpinWheelChances/Constants")
local RarityGroupHeader = require(script.Parent.RarityGroupHeader)
local React = require(ReplicatedStorage.Shared.UI.React)
local RewardTile = require(script.Parent.RewardTile)
local module2 = require("../../Utility/SpinWheelChances/Utils")

local createElement = React.createElement

local function RarityGroup(props)
	local entries = props.entries
	local displayBasisPoints = props.displayBasisPoints
	local layoutOrder = props.layoutOrder
	local rarity = props.rarity
	local shownRewardKeys = props.shownRewardKeys
	local count = 0

	for _, entry in entries do
		if module2.IsRewardCurrent(entry, shownRewardKeys) then
			count += 1
		end
	end

	local itemDisplayBasisPoints = not (count > 0) and 0 or displayBasisPoints / count

	local children = {
		layout = createElement("UIGridLayout", {
			CellPadding = UDim2.fromOffset(module.ItemGridPadding, module.ItemGridPadding),
			CellSize = UDim2.new(1 / module.ItemGridColumns, -6, 0, module.ItemTileHeight),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}

	for k, entry in entries do
		children[`Reward_{k}`] = createElement(RewardTile, {
			entry = entry,
			itemDisplayBasisPoints = itemDisplayBasisPoints,
			layoutOrder = k,
			shownRewardKeys = shownRewardKeys
		})
	end

	return createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, -6, 0, module2.GetRarityGroupHeight(#entries))
	}, {
		header = createElement(RarityGroupHeader, {
			displayBasisPoints = displayBasisPoints,
			layoutOrder = 1,
			rarity = rarity
		}),
		grid = createElement("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 0, module.RarityGroupHeaderHeight + module.RarityGroupContentPadding),
			Size = UDim2.new(1, 0, 0, module2.GetGridHeight(#entries))
		}, children)
	})
end

return React.memo(RarityGroup)