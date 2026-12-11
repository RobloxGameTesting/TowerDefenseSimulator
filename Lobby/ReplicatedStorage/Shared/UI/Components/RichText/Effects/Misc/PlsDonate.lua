local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local PlsDonate = {}
PlsDonate.DesiredType = "Word"
PlsDonate.Particle = "PlsDonate"

function PlsDonate:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 209, 92)),
		ColorSequenceKeypoint.new(0.204, Color3.fromRGB(255, 149, 0)),
		ColorSequenceKeypoint.new(0.216, Color3.fromRGB(255, 238, 142)),
		ColorSequenceKeypoint.new(0.453, Color3.fromRGB(255, 174, 39)),
		ColorSequenceKeypoint.new(0.614, Color3.fromRGB(255, 163, 22)),
		ColorSequenceKeypoint.new(0.619, Color3.fromRGB(255, 221, 153)),
		ColorSequenceKeypoint.new(0.761, Color3.fromRGB(255, 153, 6)),
		ColorSequenceKeypoint.new(0.939, Color3.fromRGB(255, 151, 3)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 157, 0))
	})
end

function PlsDonate:render(): boolean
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
			Color = Color3.fromRGB(212, 209, 201),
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

return PlsDonate