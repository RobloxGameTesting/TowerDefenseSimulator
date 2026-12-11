local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local MeltingIceCream = {}
MeltingIceCream.DesiredType = "Word"
MeltingIceCream.Particle = "MeltingIceCream"

function MeltingIceCream:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(212, 255, 196)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(107, 255, 119))
	})
end

function MeltingIceCream:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].Beam.Attachment0 = adornee["1"]
	adornee["1"].Beam.Attachment1 = adornee["2"]
end

function MeltingIceCream:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = 90, Parent = parent })

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(109, 59, 42),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	task.defer(function()
		self:onCreate()
	end)

	return true
end

return MeltingIceCream