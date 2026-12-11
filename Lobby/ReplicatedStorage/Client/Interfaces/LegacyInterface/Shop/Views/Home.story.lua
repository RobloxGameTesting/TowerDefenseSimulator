local Home = require(script.Parent.Home)

return function(parent)
	local home = Home({})

	home.Parent = parent
	return function()
		home:destroy()
	end
end