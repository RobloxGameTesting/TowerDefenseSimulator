local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children
local Lunar = {}
Lunar.DesiredType = "Word"
Lunar.Particle = "Lunar"

function Lunar:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 190, 78)),
		ColorSequenceKeypoint.new(0.246, Color3.fromRGB(255, 197, 52)),
		ColorSequenceKeypoint.new(0.464, Color3.fromRGB(255, 210, 0)),
		ColorSequenceKeypoint.new(0.941, Color3.fromRGB(255, 10, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(85, 0, 0))
	})
end

function Lunar:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	local halfSize = adornee.Size / 2
	local _1 = adornee:FindFirstChild("1")
	local _2 = adornee:FindFirstChild("2")

	for _, beam in _1:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = _1
		beam.Attachment1 = _2
	end

	_1.CFrame = CFrame.new(halfSize.X + 0.5, 0, 0)
	_2.CFrame = CFrame.new(-halfSize.X - 0.5, 0, 0)
end

function Lunar:render()
	local v = self.labels:Get()
	local stroke = self.stroke

	for _, parent in ipairs(v) do
		if stroke then
			continue
		end

		parent.TextColor3 = Color3.new(1, 1, 1)

		Create("UIGradient", { Color = self:getColor(), Rotation = 90, Parent = parent })

		Create("UIStroke", {
			Name = "UIStroke",
			Color = Color3.fromRGB(102, 0, 0),
			Thickness = 3,
			Parent = parent
		})
	end

	if not self.created then
		task.defer(function()
			self:onCreate()
		end)
	end

	self.frame = true
	self.stroke = true
	self.created = true
end

return Lunar