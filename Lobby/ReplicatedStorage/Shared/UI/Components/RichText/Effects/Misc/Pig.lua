local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Pig = {}
Pig.DesiredType = "Word"

function Pig:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 211, 219)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(193, 119, 124))
	})
end

function Pig:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", { Color = self:getColor(), Parent = parent })

	Create("UIStroke", {
		Color = Color3.fromRGB(0, 0, 0),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

return Pig