local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	DesiredType = "Word",
	Particle = "Coal",
	render = function(data): boolean
		if data.container:Get() == data.root then
			local _ = data.labels:Get()[1]
		end

		for _, parent in ipairs(data.labels:Get()) do
			parent.TextColor3 = Color3.new(1, 1, 1)

			Create("UIGradient", {
				Name = "UIGradient",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(186, 186, 186)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
				}),
				Rotation = 90,
				Parent = parent
			})

			Create("UIStroke", {
				Name = "UIStroke",
				Thickness = 4,
				Transparency = 0.5,
				Parent = parent
			})
		end

		return true
	end
}