local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Molten = {}
Molten.DesiredType = "Word"
Molten.Particle = "Molten"

function Molten:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 234, 0)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(242, 156, 2)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 19, 19))
	})
end

function Molten:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = 90, Parent = parent })

	Create("UIStroke", {
		Color = Color3.fromRGB(85, 31, 9),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

return Molten