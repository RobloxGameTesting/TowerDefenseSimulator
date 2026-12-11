local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	DesiredType = "Word",
	Particle = "Binary",
	render = function(data): boolean
		local parent = data.container:Get()

		if parent == data.root then
			parent = data.labels:Get()[1]
		end

		for _, v in ipairs(data.labels:Get()) do
			v.TextColor3 = Color3.new()
		end

		Create("UIStroke", {
			Name = "UIStroke",
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 4,
			Parent = parent,
			[Children] = { Create("UIGradient", {
					Name = "UIGradient",
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 38, 109)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 115, 232))
					}),
					Rotation = -90
				}) }
		})

		return true
	end
}