local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Blood = {}
Blood.DesiredType = "Word"
Blood.Particle = "BloodMoon"

function Blood:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(185, 83, 84)),
		ColorSequenceKeypoint.new(0.0796, Color3.fromRGB(171, 55, 61)),
		ColorSequenceKeypoint.new(0.199, Color3.fromRGB(144, 1, 17)),
		ColorSequenceKeypoint.new(0.896, Color3.fromRGB(9, 5, 68)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 3, 33))
	})
end

function Blood:render(): boolean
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
		Rotation = 82,
		Parent = parent
	})

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(0, 125, 77),
		Thickness = 3,
		Parent = parent
	})

	return true
end

function Blood.cleanUp(p)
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

return Blood