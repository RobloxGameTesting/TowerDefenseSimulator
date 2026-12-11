local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	DesiredType = "Word",
	Particle = "Snowflakes",
	render = function(data): boolean
		if data.container:Get() == data.root then
			local _ = data.labels:Get()[1]
		end

		for _, parent in ipairs(data.labels:Get()) do
			parent.TextColor3 = Color3.new(1, 1, 1)

			Create("UIStroke", {
				Name = "UIStroke",
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 4,
				Transparency = 0.84,
				Parent = parent
			})
		end

		return true
	end
}