local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Chicken = {}
Chicken.DesiredType = "Word"
Chicken.Particle = "Chicken"

function Chicken:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(231, 216, 139)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(231, 216, 139))
	})
end

function Chicken:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
			v.Font = Enum.Font.BuilderSansBold
		end

		Create("UIGradient", {
			Name = "UIGradient",
			Color = self:getColor(),
			Rotation = 33,
			Parent = parent
		})

		Create("UIStroke", { Color = Color3.fromRGB(234, 200, 28), Thickness = 3, Parent = parent })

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

return Chicken