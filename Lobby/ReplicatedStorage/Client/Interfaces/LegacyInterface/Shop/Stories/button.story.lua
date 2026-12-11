Components = script.Parent.Parent.Components
local Button2 = require(Components.Button)
Button = Button2

return function(parent)
	local v = Button({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.25),
		Size = UDim2.fromScale(1, 0.506)
	})

	v.Parent = parent
	return function()
		v:destroy()
	end
end