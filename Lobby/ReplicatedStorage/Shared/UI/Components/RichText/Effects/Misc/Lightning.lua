local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Lightning = {}
Lightning.DesiredType = "Word"
Lightning.Particle = "Lightning"

function Lightning:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 236, 126)),
		ColorSequenceKeypoint.new(0.218, Color3.fromRGB(195, 191, 113)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 239, 212)),
		ColorSequenceKeypoint.new(0.8, Color3.fromRGB(255, 246, 126)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 215, 114))
	})
end

function Lightning:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = 60, Parent = parent })

	Create("UIStroke", {
		Color = Color3.fromRGB(0, 0, 0),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

return Lightning