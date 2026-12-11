local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Fallen = {}
Fallen.DesiredType = "Word"
Fallen.Particle = "Fallen"

function Fallen:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(243, 211, 255)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(143, 153, 215)),
		ColorSequenceKeypoint.new(0.8, Color3.fromRGB(33, 30, 113)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 7, 62))
	})
end

function Fallen:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = 90, Parent = parent })

	Create("UIStroke", {
		Color = Color3.fromRGB(0, 0, 0),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

return Fallen