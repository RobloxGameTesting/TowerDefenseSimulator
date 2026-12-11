local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local NullAndVoid = {}
NullAndVoid.DesiredType = "Word"
NullAndVoid.Particle = "NullAndVoid"

function NullAndVoid:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(191, 0, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 136, 0))
	})
end

function NullAndVoid:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].Frame.Attachment0 = adornee["1"]
	adornee["1"].Frame.Attachment1 = adornee["2"]

	for _, beam in adornee["3"]:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee["3"]
		beam.Attachment1 = adornee["4"]
	end
end

function NullAndVoid:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", { Name = "UIGradient", Color = self:getColor(), Parent = parent })

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(11, 0, 57),
		Thickness = 3,
		Transparency = 0.2,
		Parent = parent
	})

	task.defer(function()
		self:onCreate()
	end)

	return true
end

function NullAndVoid.cleanUp(p)
	local adornee = p.adornee

	if not adornee then
		return
	end

	for _, attachment in adornee:GetChildren() do
		if attachment:IsA("Attachment") then
			attachment:Destroy()
		end
	end
end

return NullAndVoid