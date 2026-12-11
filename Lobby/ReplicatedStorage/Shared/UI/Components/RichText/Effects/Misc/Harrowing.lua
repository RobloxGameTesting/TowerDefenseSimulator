local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Harrowing = {}
Harrowing.DesiredType = "Word"
Harrowing.Particle = "Harrowing"

function Harrowing:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 25, 50)),
		ColorSequenceKeypoint.new(0.355, Color3.fromRGB(90, 62, 62)),
		ColorSequenceKeypoint.new(0.623, Color3.fromRGB(239, 161, 36)),
		ColorSequenceKeypoint.new(0.818, Color3.fromRGB(255, 201, 165)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 201, 165))
	})
end

function Harrowing:render(): boolean
	local _props = self.props
	local v = self.labels:Get()
	local stroke = self.stroke

	for _, parent in ipairs(v) do
		if stroke then
			continue
		end

		parent.TextColor3 = Color3.new(1, 1, 1)

		Create("UIGradient", {
			Color = self:getColor(),
			Offset = Vector2.new(0.3, 0),
			Rotation = -83,
			Parent = parent
		})

		Create("UIStroke", {
			Color = Color3.fromRGB(107, 71, 0),
			Thickness = 4,
			Transparency = 0.5,
			Parent = parent
		})
	end

	self.stroke = true

	if not self.created then
		self.created = true
	end

	return true
end

return Harrowing