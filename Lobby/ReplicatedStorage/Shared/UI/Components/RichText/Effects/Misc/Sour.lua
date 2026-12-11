local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Sour = {}
Sour.DesiredType = "Word"

function Sour:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(37, 163, 130)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 208, 65))
	})
end

function Sour:render(): boolean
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

return Sour