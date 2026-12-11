Components = script.Parent.Parent.Components
local DailySkins2 = require(Components.DailySkins)
DailySkins = DailySkins2

return function(parent)
	local v = DailySkins({})

	v.Parent = parent
	return function()
		v:destroy()
	end
end