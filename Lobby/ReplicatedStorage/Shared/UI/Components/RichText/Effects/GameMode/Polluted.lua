local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Polluted = {}
Polluted.DesiredType = "Word"
Polluted.Particle = "Polluted"

function Polluted:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(207, 227, 79)),
		ColorSequenceKeypoint.new(0.318, Color3.fromRGB(227, 212, 32)),
		ColorSequenceKeypoint.new(0.629, Color3.fromRGB(60, 130, 2)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(78, 195, 1))
	})
end

function Polluted:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = 90, Parent = parent })

	Create("UIStroke", {
		Color = Color3.fromRGB(0, 0, 0),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

return Polluted