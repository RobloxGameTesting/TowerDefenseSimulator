local Constants = require(script.Parent.Constants)

local function isRewardCurrent(p, p2): boolean
	return not p2 or p2[p.rewardKey] == true
end

local function getGridRowCount(p: number) -- 1 equivalent call inferred from this helper
	return (math.max(1, (math.ceil(p / Constants.ItemGridColumns))))
end

local function getGridHeight(p: number) -- 1 equivalent call inferred from this helper
	local gridRowCount = getGridRowCount(p) -- inferred equivalent call
	return gridRowCount * Constants.ItemTileHeight + (gridRowCount - 1) * Constants.ItemGridPadding
end

local function getRarityGroupHeight(p: number)
	return Constants.RarityGroupHeaderHeight + Constants.RarityGroupContentPadding + getGridHeight(p) -- inferred equivalent call
end

return {
	GetGridHeight = getGridHeight,
	GetRarityGroupHeight = getRarityGroupHeight,
	IsRewardCurrent = isRewardCurrent
}