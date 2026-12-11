local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Beach = {}
Beach.DesiredType = "Word"
Beach.Particle = "Beach"

function Beach:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(138, 220, 255)),
		ColorSequenceKeypoint.new(0.0692, Color3.fromRGB(194, 212, 255)),
		ColorSequenceKeypoint.new(0.187, Color3.fromRGB(38, 166, 252)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 255, 255))
	})
end

function Beach:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	for _, beam in adornee.WavesSlow0:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee.WavesSlow0
		beam.Attachment1 = adornee.WavesSlow1
	end

	for _, beam in adornee.WavesFast0:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee.WavesFast0
		beam.Attachment1 = adornee.WavesFast1
	end

	for _, beam in adornee.Sand0:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee.Sand0
		beam.Attachment1 = adornee.Sand1
	end

	for _, beam in adornee.Dark0:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee.Dark0
		beam.Attachment1 = adornee.Dark1
	end
end

function Beach:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
		v.Font = Enum.Font.PatrickHand
	end

	Create("UIGradient", {
		Color = self:getColor(),
		Offset = Vector2.new(0.2, 0),
		Rotation = -90,
		Parent = parent
	})

	Create("UIStroke", { Color = Color3.fromRGB(112, 119, 239), Thickness = 2, Transparency = 0.28 })

	task.defer(function()
		self:onCreate()
	end)

	return true
end

function Beach.cleanUp(p)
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

return Beach