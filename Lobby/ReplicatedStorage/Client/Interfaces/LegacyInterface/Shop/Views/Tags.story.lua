local Tags = require(script.Parent.Tags)

return function(parent)
	local tags = Tags({})

	tags.Parent = parent
	return function()
		tags:destroy()
	end
end