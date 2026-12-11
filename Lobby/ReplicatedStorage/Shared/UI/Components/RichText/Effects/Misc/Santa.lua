local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	DesiredType = "Word",
	Particle = "Santa",
	render = function(data): boolean
		if data.container:Get() == data.root then
			local _ = data.labels:Get()[1]
		end

		for _, parent in ipairs(data.labels:Get()) do
			parent.TextColor3 = Color3.new(1, 1, 1)

			Create("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 4,
				Transparency = 0.5,
				Parent = parent
			})
		end

		return true
	end
}