local NavbarButton = require(script.Parent.Parent.Components.NavbarButton)

return function(parent)
	local navbarButton = NavbarButton({
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromScale(0, 0),
		StrokeColor = Color3.fromRGB(117, 117, 117)
	})

	navbarButton.Parent = parent

	return function()
		navbarButton:destroy()
	end
end