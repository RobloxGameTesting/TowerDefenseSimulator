local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Carrots = {}
Carrots.DesiredType = "Word"
Carrots.Particle = "Carrots"

function Carrots:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 100, 20)),
		ColorSequenceKeypoint.new(0.466321, Color3.fromRGB(238, 224, 71)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(63, 238, 14))
	})
end

function Carrots:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
			v.FontFace = Font.new("rbxasset://fonts/families/Guru.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		end

		Create("UIGradient", {
			Name = "UIGradient",
			Color = self:getColor(),
			Rotation = 33,
			Parent = parent
		})

		Create("UIStroke", {
			Color = Color3.fromRGB(179, 128, 10),
			Thickness = 5,
			Transparency = 0.1,
			Parent = parent
		})

		self.created = true
	end

	if self.adornee then
		return true
	end
end

return Carrots