local EvolutionLock = require(script.Parent.Parent.EvolutionLock)

return {
	hasLevelPreview = function(p, flag: boolean)
		return (p.type == "tower" or p.type == "skin")
			and (not flag or EvolutionLock.canPurchaseWithGamepass(p, p.gamepassId))
	end
}