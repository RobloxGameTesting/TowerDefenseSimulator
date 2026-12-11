local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Gingerbread = {}
Gingerbread.DesiredType = "Word"
Gingerbread.Particle = "Gingerbread"

function Gingerbread:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(75, 32, 7)),
		ColorSequenceKeypoint.new(0.194, Color3.fromRGB(131, 97, 70)),
		ColorSequenceKeypoint.new(0.209, Color3.fromRGB(200, 238, 201)),
		ColorSequenceKeypoint.new(0.284, Color3.fromRGB(111, 238, 130)),
		ColorSequenceKeypoint.new(0.476, Color3.fromRGB(112, 231, 127)),
		ColorSequenceKeypoint.new(0.493, Color3.fromRGB(89, 170, 91)),
		ColorSequenceKeypoint.new(0.529, Color3.fromRGB(132, 99, 72)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(75, 32, 7))
	})
end

function Gingerbread:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", {
		Color = self:getColor(),
		Offset = Vector2.new(0.5, 0.15),
		Rotation = 90,
		Parent = parent
	})

	Create("UIStroke", {
		Color = Color3.fromRGB(107, 71, 0),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

return Gingerbread