local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Biologist = {}
Biologist.DesiredType = "Word"
Biologist.Particle = "Biologist"

function Biologist:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 45, 35)),
		ColorSequenceKeypoint.new(0.157, Color3.fromRGB(41, 141, 19)),
		ColorSequenceKeypoint.new(0.441, Color3.fromRGB(89, 255, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(208, 255, 0))
	})
end

function Biologist:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in self.labels:Get() do
			v.TextColor3 = Color3.new(1, 1, 1)
		end

		Create("UIGradient", {
			Name = "UIGradient",
			Color = self:getColor(),
			Rotation = -27,
			Parent = parent
		})

		Create("UIStroke", {
			Name = "UIStroke",
			Color = Color3.fromRGB(0, 106, 127),
			Thickness = 4,
			Parent = parent
		})

		self.created = true
	end

	local adornee = self.adornee

	if not adornee then
		return
	end

	for i = 1, 10 do
		for _, beam in adornee[tostring(i)]:GetChildren() do
			if not beam:IsA("Beam") then
				continue
			end

			beam.Attachment0 = adornee[tostring(i)]
			beam.Attachment1 = adornee[tostring(i + 1)]
		end
	end

	for _, beam in adornee.Beam1:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee.Beam1
		beam.Attachment1 = adornee.Beam2
	end

	return true
end

return Biologist