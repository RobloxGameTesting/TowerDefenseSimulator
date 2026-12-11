local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	DesiredType = "Word",
	Particle = "XmasLights",
	render = function(data): boolean
		if data.container:Get() == data.root then
			local _ = data.labels:Get()[1]
		end

		for _, parent in ipairs(data.labels:Get()) do
			parent.TextColor3 = Color3.fromRGB(37, 111, 0)

			Create("UIStroke", {
				Name = "UIStroke",
				Color = Color3.fromRGB(2, 98, 0),
				Thickness = 4,
				Transparency = 0.84,
				Parent = parent
			})
		end

		return true
	end
}