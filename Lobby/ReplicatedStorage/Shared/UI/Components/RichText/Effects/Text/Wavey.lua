local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	DesiredType = "Letter",
	render = function(state)
		local props = state.props
		local stroke = state.stroke
		local v = state.labels:Get()

		local v2 = state.container:Get().AbsoluteSize.Y / 4
		local speed = props.speed or 1

		for i, parent in ipairs(v) do
			local basePosition = parent:GetAttribute("BasePosition")
			local v3 = math.sin(tick() * speed * 4 + i) * v2

			parent.Position = basePosition + UDim2.fromOffset(0, v3)
			parent.Rotation = math.cos(tick() * speed * 4 + i) * 10 - 5

			if stroke then
				continue
			end

			parent.TextColor3 = Color3.new(1, 1, 1)

			Create("UIStroke", { Thickness = 4, Transparency = 0.5, Parent = parent })
		end

		state.stroke = true
	end
}