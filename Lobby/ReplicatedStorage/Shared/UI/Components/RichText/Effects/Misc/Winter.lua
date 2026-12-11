local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Winter = {}
Winter.DesiredType = "Word"
Winter.Particle = "WinterLights"

function Winter:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 83, 255)),
		ColorSequenceKeypoint.new(0.311, Color3.fromRGB(106, 73, 173)),
		ColorSequenceKeypoint.new(0.613, Color3.fromRGB(99, 120, 255)),
		ColorSequenceKeypoint.new(0.746, Color3.fromRGB(63, 85, 184)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(119, 137, 255))
	})
end

function Winter:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", {
		Name = "UIGradient",
		Color = self:getColor(),
		Rotation = -90,
		Parent = parent
	})

	Create("UIStroke", { Name = "UIStroke", Thickness = 4, Transparency = 0.5, Parent = parent })

	task.defer(function()
		self:onCreate()
	end)

	return true
end

function Winter:onCreate()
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
end

function Winter.cleanUp(p)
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

return Winter