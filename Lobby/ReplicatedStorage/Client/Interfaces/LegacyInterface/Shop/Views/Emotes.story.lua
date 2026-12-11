local Emotes = require(script.Parent.Emotes)

return function(parent)
	local emotes = Emotes({})

	emotes.Parent = parent
	return function()
		emotes:destroy()
	end
end