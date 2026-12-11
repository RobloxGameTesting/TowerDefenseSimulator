local RunService = game:GetService("RunService")
local parentModule = require(script.Parent)

return function(parent)
	local frame = Instance.new("Frame")
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.new(1, 0, 0, 40)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.Parent = parent

	local v = parentModule({
		textScale = 1,
		textSettings = { Font = "GothamBold" },
		use2DParticles = true,
		animate = true,
		text = string.format("<%s>%s</%s> LOL", "polluted", "Bear", "polluted"),
		Parent = frame
	})

	local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		v:Step(dt)
	end)

	return function()
		renderSteppedConnection:Disconnect()
		v:Destroy()
		frame:Destroy()
	end
end