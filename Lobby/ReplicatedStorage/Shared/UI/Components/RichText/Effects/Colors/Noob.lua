local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	DesiredType = "Word",
	render = function(data): boolean
		local parent = data.container:Get()

		if parent == data.root then
			parent = data.labels:Get()[1]
		end

		for _, v in ipairs(data.labels:Get()) do
			v.TextColor3 = Color3.fromRGB(245, 205, 48)
		end

		Create("UIStroke", {
			Color = Color3.fromRGB(13, 105, 172),
			Thickness = 4,
			Transparency = 0.5,
			Parent = parent
		})

		return true
	end
}