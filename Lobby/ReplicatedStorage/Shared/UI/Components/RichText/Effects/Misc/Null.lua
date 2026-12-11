local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Null = {}
Null.DesiredType = "Word"
Null.Particle = "NullDimension"

function Null:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(1, 0, 26)),
		ColorSequenceKeypoint.new(0.393, Color3.fromRGB(99, 0, 220)),
		ColorSequenceKeypoint.new(0.572, Color3.fromRGB(213, 144, 218)),
		ColorSequenceKeypoint.new(0.853, Color3.fromRGB(94, 0, 211)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 0, 50))
	})
end

function Null:render(): boolean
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
		Rotation = 11,
		Parent = parent
	})

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(0, 81, 65),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

function Null.cleanUp(p)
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

return Null