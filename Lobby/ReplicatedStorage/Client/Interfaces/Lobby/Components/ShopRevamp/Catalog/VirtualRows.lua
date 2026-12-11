local LayoutUtils = require(script.Parent.LayoutUtils)
require(script.Parent.Types)

return {
	append = function(list, p: string, udim: UDim2, vector2: Vector2, element, sectionTitle: string?, scrollTarget: string?)
		local item = list[#list]
		local offset = not item and 0 or item.offset + item.height
		local pixelHeight = LayoutUtils.resolvePixelHeight(udim, vector2)

		table.insert(list, {
			key = p,
			height = pixelHeight,
			offset = offset,
			sectionTitle = sectionTitle,
			scrollTarget = scrollTarget,
			element = element
		})

		return pixelHeight
	end
}