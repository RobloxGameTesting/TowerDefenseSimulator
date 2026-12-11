local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Solar = {}
Solar.DesiredType = "Word"
Solar.Particle = "SolarEclipse"

function Solar:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(5, 0, 17)),
		ColorSequenceKeypoint.new(0.149, Color3.fromRGB(30, 0, 15)),
		ColorSequenceKeypoint.new(0.256, Color3.fromRGB(57, 0, 13)),
		ColorSequenceKeypoint.new(0.315, Color3.fromRGB(112, 0, 9)),
		ColorSequenceKeypoint.new(0.346, Color3.fromRGB(165, 0, 5)),
		ColorSequenceKeypoint.new(0.384, Color3.fromRGB(238, 0, 0)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(238, 84, 6)),
		ColorSequenceKeypoint.new(0.42, Color3.fromRGB(238, 210, 0)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(0.58, Color3.fromRGB(238, 207, 0)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(238, 50, 8)),
		ColorSequenceKeypoint.new(0.62, Color3.fromRGB(238, 0, 0)),
		ColorSequenceKeypoint.new(0.647, Color3.fromRGB(164, 0, 5)),
		ColorSequenceKeypoint.new(0.678, Color3.fromRGB(111, 0, 9)),
		ColorSequenceKeypoint.new(0.761, Color3.fromRGB(55, 0, 13)),
		ColorSequenceKeypoint.new(0.853, Color3.fromRGB(26, 0, 15)),
		ColorSequenceKeypoint.new(0.946, Color3.fromRGB(8, 0, 17)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 0, 17))
	})
end

function Solar:render(): boolean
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
		Color = Color3.fromRGB(0, 81, 65),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

function Solar.cleanUp(p)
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

return Solar