local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local CircuitHacker = {}
CircuitHacker.DesiredType = "Word"
CircuitHacker.Particle = "CircuitHacker"

function CircuitHacker:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 176, 48)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(208, 139, 0))
	})
end

function CircuitHacker:render()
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
			Color = Color3.fromRGB(0, 125, 77),
			Thickness = 5,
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

return CircuitHacker