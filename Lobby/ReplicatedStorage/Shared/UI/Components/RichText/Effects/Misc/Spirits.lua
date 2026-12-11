local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Spirits = {}
Spirits.DesiredType = "Word"
Spirits.Particle = "Spirits"

function Spirits:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 84, 77)),
		ColorSequenceKeypoint.new(0.0725, Color3.fromRGB(0, 229, 210)),
		ColorSequenceKeypoint.new(0.15, Color3.fromRGB(156, 216, 233)),
		ColorSequenceKeypoint.new(0.532, Color3.fromRGB(0, 255, 217)),
		ColorSequenceKeypoint.new(0.87, Color3.fromRGB(0, 47, 98)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 1, 34))
	})
end

function Spirits:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", {
		Name = "UIGradient",
		Color = self:getColor(),
		Offset = Vector2.new(0, -0.2),
		Rotation = 8,
		Parent = parent
	})

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(0, 81, 65),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

return Spirits