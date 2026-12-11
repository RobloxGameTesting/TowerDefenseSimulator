local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Mirror = {}
Mirror.DesiredType = "Word"

function Mirror:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(228, 239, 233)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(147, 165, 207))
	})
end

function Mirror:render(): boolean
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

return Mirror