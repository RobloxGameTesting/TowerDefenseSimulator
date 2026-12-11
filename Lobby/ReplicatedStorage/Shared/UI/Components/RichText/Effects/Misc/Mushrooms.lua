local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Mushrooms = {}
Mushrooms.DesiredType = "Word"
Mushrooms.Particle = "Mushrooms"

function Mushrooms:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(231, 159, 159)),
		ColorSequenceKeypoint.new(0.226252, Color3.fromRGB(231, 125, 125)),
		ColorSequenceKeypoint.new(0.255613, Color3.fromRGB(231, 192, 192)),
		ColorSequenceKeypoint.new(0.390328, Color3.fromRGB(231, 100, 100)),
		ColorSequenceKeypoint.new(0.597582, Color3.fromRGB(231, 68, 68)),
		ColorSequenceKeypoint.new(0.61658, Color3.fromRGB(231, 147, 147)),
		ColorSequenceKeypoint.new(0.780656, Color3.fromRGB(231, 40, 40)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(231, 7, 7))
	})
end

function Mushrooms:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
			v.FontFace = Font.new(
				"rbxasset://fonts/families/FredokaOne.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			)
		end

		Create("UIGradient", {
			Name = "UIGradient",
			Color = self:getColor(),
			Rotation = 33,
			Parent = parent
		})

		Create("UIStroke", { Color = Color3.fromRGB(152, 13, 13), Thickness = 5, Parent = parent })

		self.created = true
	end

	if self.adornee then
		return true
	end
end

return Mushrooms