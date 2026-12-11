local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	DesiredType = "Word",
	Particle = "Cloudy",
	render = function(data): boolean
		local parent = data.container:Get()

		if parent == data.root then
			parent = data.labels:Get()[1]
		end

		for _, v in ipairs(data.labels:Get()) do
			v.TextColor3 = Color3.fromRGB(255, 255, 255)
		end

		Create("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 4,
			Transparency = 0.5,
			Parent = parent
		})

		return true
	end
}