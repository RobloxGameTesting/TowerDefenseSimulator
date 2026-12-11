local Timer = require(script.Parent.Parent.Components.Timer)

return function(parent)
	local timer = Timer({
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromOffset(332, 45)
	})

	timer.Parent = parent
	return function()
		timer:destroy()
	end
end