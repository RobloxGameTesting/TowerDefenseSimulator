local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Follower = {}
Follower.DesiredType = "Word"
Follower.Particle = "Follower"

function Follower:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 248, 250)),
		ColorSequenceKeypoint.new(0.696, Color3.fromRGB(38, 165, 242)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(29, 161, 242))
	})
end

function Follower:render(): boolean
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

return Follower