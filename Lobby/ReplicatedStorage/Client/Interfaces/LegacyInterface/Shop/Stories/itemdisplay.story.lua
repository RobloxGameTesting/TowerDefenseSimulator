Components = script.Parent.Parent.Components
local FeaturedItems2 = require(Components.FeaturedItems)
FeaturedItems = FeaturedItems2

return function(parent)
	local v = FeaturedItems({})

	v.Parent = parent
	return function()
		v:destroy()
	end
end