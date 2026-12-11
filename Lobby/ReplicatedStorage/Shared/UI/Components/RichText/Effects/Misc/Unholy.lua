local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Unholy = {}
Unholy.DesiredType = "Word"
Unholy.Particle = "UnholyFire"

function Unholy:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(179, 185, 111)),
		ColorSequenceKeypoint.new(0.107, Color3.fromRGB(211, 230, 0)),
		ColorSequenceKeypoint.new(0.366, Color3.fromRGB(195, 255, 0)),
		ColorSequenceKeypoint.new(0.81, Color3.fromRGB(0, 255, 38)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 88, 108))
	})
end

function Unholy:render(): boolean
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
		Offset = Vector2.new(0, -0.12),
		Rotation = 88,
		Parent = parent
	})

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(0, 75, 107),
		Thickness = 3,
		Parent = parent
	})

	return true
end

function Unholy.cleanUp(p)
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

return Unholy