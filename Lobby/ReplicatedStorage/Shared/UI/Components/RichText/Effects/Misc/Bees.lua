local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Bees = {}
Bees.DesiredType = "Word"
Bees.Particle = "Bees"

function Bees:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 147, 0)),
		ColorSequenceKeypoint.new(0.252159, Color3.fromRGB(238, 198, 36)),
		ColorSequenceKeypoint.new(0.454231, Color3.fromRGB(232, 238, 169)),
		ColorSequenceKeypoint.new(0.711572, Color3.fromRGB(238, 191, 35)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(238, 96, 24))
	})
end

function Bees:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
			v.FontFace = Font.new(
				"rbxasset://fonts/families/Creepster.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			)
		end

		Create("UIGradient", { Name = "UIGradient", Color = self:getColor(), Parent = parent })

		Create("UIStroke", {
			Color = Color3.fromRGB(179, 105, 82),
			Thickness = 5,
			Transparency = 0.1,
			Parent = parent
		})

		self.created = true
	end

	local adornee = self.adornee

	if not adornee then
		return
	end

	for _, beam in adornee["1"]:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee["1"]
		beam.Attachment1 = adornee["2"]
	end

	return true
end

return Bees