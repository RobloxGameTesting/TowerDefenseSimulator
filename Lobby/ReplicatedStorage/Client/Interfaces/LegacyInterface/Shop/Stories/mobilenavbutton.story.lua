Components = script.Parent.Parent.Components
local MobileNavButton2 = require(Components.MobileNavButton)
MobileNavButton = MobileNavButton2

return function(parent)
	local v = MobileNavButton({
		Position = UDim2.fromScale(0, 0),
		AnchorPoint = Vector2.new(0, 0),
		Text = "Home"
	})

	v.Parent = parent
	return function()
		v:destroy()
	end
end