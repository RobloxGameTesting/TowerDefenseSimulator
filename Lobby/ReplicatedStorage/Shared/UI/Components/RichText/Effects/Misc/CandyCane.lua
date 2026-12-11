local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	DesiredType = "Letter",
	render = function(data): boolean
		if data.container:Get() == data.root then
			local _ = data.labels:Get()[1]
		end

		for i, v in ipairs(data.labels:Get()) do
			v.TextColor3 = i % 2 == 0 and Color3.new(1, 0, 0) or Color3.new(1, 1, 1)
		end

		Create("UIStroke", {
			Name = "UIStroke",
			Color = Color3.fromRGB(85, 0, 0),
			Thickness = 4,
			Transparency = 0.5
		})

		return true
	end
}