local Items = require(script.Items)

return {
	createSectionSpecs = require(script.SectionSpecs),
	buildShopRows = require(script.Builder.ShopRows),
	hasAvailableTowerProducts = Items.hasAvailableTowerProducts
}