local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local The32 = {}
The32.DesiredType = "Word"
The32.Particle = "The32"

function The32:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(0.277, Color3.fromRGB(13, 9, 0)),
		ColorSequenceKeypoint.new(0.491, Color3.fromRGB(43, 0, 79)),
		ColorSequenceKeypoint.new(0.804, Color3.fromRGB(112, 0, 142)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 0, 255))
	})
end

function The32:render()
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
			Offset = Vector2.new(0, 0.05),
			Rotation = 90,
			Parent = parent
		})

		Create("UIStroke", { Thickness = 2, Transparency = 0.5, Parent = parent })
	end

	self.stroke = true
end

return The32