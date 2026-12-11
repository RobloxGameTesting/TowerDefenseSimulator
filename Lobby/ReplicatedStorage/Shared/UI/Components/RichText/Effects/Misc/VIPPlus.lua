local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	DesiredType = "Letter",
	Particle = "VIPPlus",
	render = function(state)
		local props = state.props
		local stroke = state.stroke
		local gradient = state.gradient
		local v = state.labels:Get()

		local v2 = state.container:Get().AbsoluteSize.Y / 4
		local speed = props.speed or 1

		local root = state.root
		local basePart = root and root:FindFirstAncestorWhichIsA("BasePart")

		for i, parent in ipairs(v) do
			local basePosition = parent:GetAttribute("BasePosition")
			local v3 = math.sin(tick() * speed * 4 + i) * v2

			parent.Position = basePosition + UDim2.fromOffset(0, v3)
			parent.Rotation = math.cos(tick() * speed * 4 + i) * 10 - 5

			if not stroke then
				parent.TextColor3 = Color3.new(1, 1, 1)

				Create("UIStroke", { Thickness = 4, Transparency = 0.5, Parent = parent })
			end

			if not gradient then
				Create("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 210, 32)),
						ColorSequenceKeypoint.new(0.453, Color3.fromRGB(255, 229, 32)),
						ColorSequenceKeypoint.new(0.488, Color3.fromRGB(255, 166, 25)),
						ColorSequenceKeypoint.new(0.721, Color3.fromRGB(255, 33, 140)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 138, 20))
					}),
					Rotation = 90,
					Parent = parent
				})
			end
		end

		if basePart then
			local flair = basePart:FindFirstChild("Flair")
			local crownAttachment = basePart:FindFirstChild("CrownAttachment")

			if crownAttachment then
				crownAttachment.CFrame = flair and CFrame.new(0, 1, 0) or CFrame.new(0, 0.65, 0)
			end
		end

		state.stroke = true
		state.gradient = true
	end
}