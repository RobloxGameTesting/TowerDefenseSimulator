local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local SugarRush = {}
SugarRush.DesiredType = "Word"
SugarRush.Particle = "SugarRush"

function SugarRush:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(179, 0, 238)),
		ColorSequenceKeypoint.new(0.197, Color3.fromRGB(0, 107, 238)),
		ColorSequenceKeypoint.new(0.365, Color3.fromRGB(0, 238, 139)),
		ColorSequenceKeypoint.new(0.524, Color3.fromRGB(0, 255, 38)),
		ColorSequenceKeypoint.new(0.711, Color3.fromRGB(255, 255, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 85, 0))
	})
end

function SugarRush:render(): boolean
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
			Offset = Vector2.new(0.25, 0),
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

return SugarRush