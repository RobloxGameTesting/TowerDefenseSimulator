local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Verdant = {}
Verdant.DesiredType = "Word"
Verdant.Particle = "Verdant"

function Verdant:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 113, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(171, 255, 14))
	})
end

function Verdant:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if self.created then
		return true
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Color = self:getColor(), Parent = parent, Rotation = -90 })

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(130, 130, 0),
		Thickness = 3,
		Parent = parent
	})

	self.created = true

	return true
end

return Verdant