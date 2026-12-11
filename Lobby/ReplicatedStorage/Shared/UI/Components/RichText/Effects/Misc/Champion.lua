local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Champion = {}
Champion.DesiredType = "Letter"
Champion.Particle = "Champion"
Champion.Ignore2DParticles = true

function Champion:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 201, 86)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 172, 56)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 201, 165)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(244, 87, 28)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 92, 42))
	})
end

function Champion:onCreate()
	local adornee = self.adornee

	if adornee then
		local halfSize = adornee.Size / 2

		local beamStart = adornee.BeamStart
		local beamEnd = adornee.BeamEnd

		local leftCrown = adornee.LeftCrown
		local rightCrown = adornee.RightCrown

		for _, beam in ipairs(adornee:GetChildren()) do
			if not beam:IsA("Beam") then
				continue
			end

			beam.Attachment0 = beamStart
			beam.Attachment1 = beamEnd
		end

		leftCrown.CFrame = CFrame.new(-halfSize.X - 0.5, 0, 0)
		rightCrown.CFrame = CFrame.new(halfSize.X + 0.5, 0, 0)

		beamStart.CFrame = CFrame.new(-halfSize.X - 1, 0.15, 0)
		beamEnd.CFrame = CFrame.new(halfSize.X + 1, 0.15, 0)
	end
end

function Champion:render()
	local props = self.props
	local v = self.labels:Get()
	local stroke = self.stroke

	local v2 = self.container:Get().AbsoluteSize.Y / 4
	local speed = props.speed or 1

	for i, parent in ipairs(v) do
		local basePosition = parent:GetAttribute("BasePosition")
		local v3 = math.sin(tick() * speed * 4 + i) * v2

		parent.Position = basePosition + UDim2.fromOffset(0, v3)
		parent.Rotation = math.cos(tick() * speed * 4 + i) * 10 - 5

		if stroke then
			continue
		end

		parent.TextColor3 = Color3.new(1, 1, 1)

		Create("UIGradient", { Color = self:getColor(), Rotation = 90, Parent = parent })

		Create("UIStroke", {
			Thickness = 4,
			Transparency = 0,
			Color = Color3.fromRGB(130, 128, 64),
			Parent = parent
		})
	end

	self.stroke = true

	if not self.created then
		task.defer(function()
			self:onCreate()
		end)

		self.created = true
	end
end

return Champion