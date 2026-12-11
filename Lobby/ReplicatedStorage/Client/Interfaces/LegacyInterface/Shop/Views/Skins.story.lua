local Skins = require(script.Parent.Skins)

return function(parent)
	local skins = Skins({})

	skins.Parent = parent
	return function()
		skins:destroy()
	end
end