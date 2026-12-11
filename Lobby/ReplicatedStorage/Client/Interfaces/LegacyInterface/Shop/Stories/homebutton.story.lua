local HomeButton = require(script.Parent.Parent.Components.HomeButton)

return function(parent)
	local homeButton = HomeButton({ Position = UDim2.fromScale(0, 0) })

	homeButton.Parent = parent
	return function()
		homeButton:destroy()
	end
end