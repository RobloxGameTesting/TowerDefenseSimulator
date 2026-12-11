local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GreenSlime = {}
GreenSlime.DesiredType = "Word"
GreenSlime.Particle = "GreenSlime"

function GreenSlime:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 84, 0)),
		ColorSequenceKeypoint.new(0.147, Color3.fromRGB(106, 144, 0)),
		ColorSequenceKeypoint.new(0.383, Color3.fromRGB(130, 229, 0)),
		ColorSequenceKeypoint.new(0.679, Color3.fromRGB(242, 255, 0)),
		ColorSequenceKeypoint.new(0.832, Color3.fromRGB(124, 217, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 84, 0))
	})
end

function GreenSlime:render(): boolean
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
		Rotation = 90,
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

return GreenSlime