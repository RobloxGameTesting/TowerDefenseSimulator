local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Conserver = {}
Conserver.DesiredType = "Word"
Conserver.Particle = "Conserver"

function Conserver:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(42, 0, 24)),
		ColorSequenceKeypoint.new(0.0623, Color3.fromRGB(114, 0, 48)),
		ColorSequenceKeypoint.new(0.135, Color3.fromRGB(233, 0, 85)),
		ColorSequenceKeypoint.new(0.23, Color3.fromRGB(81, 0, 40)),
		ColorSequenceKeypoint.new(0.356, Color3.fromRGB(255, 0, 81)),
		ColorSequenceKeypoint.new(0.426, Color3.fromRGB(97, 0, 44)),
		ColorSequenceKeypoint.new(0.498, Color3.fromRGB(174, 0, 96)),
		ColorSequenceKeypoint.new(0.555, Color3.fromRGB(65, 0, 30)),
		ColorSequenceKeypoint.new(0.652, Color3.fromRGB(176, 0, 97)),
		ColorSequenceKeypoint.new(0.713, Color3.fromRGB(214, 0, 70)),
		ColorSequenceKeypoint.new(0.761, Color3.fromRGB(82, 0, 41)),
		ColorSequenceKeypoint.new(0.851, Color3.fromRGB(181, 0, 63)),
		ColorSequenceKeypoint.new(0.92, Color3.fromRGB(99, 0, 44)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(238, 0, 135))
	})
end

function Conserver:onCreate()
	local adornee = self.adornee

	if adornee then
		local halfSize = adornee.Size / 2

		local beamStart = adornee.BeamStart
		local beamEnd = adornee.BeamEnd

		for _, beam in ipairs(adornee:GetChildren()) do
			if not beam:IsA("Beam") then
				continue
			end

			beam.Attachment0 = beamStart
			beam.Attachment1 = beamEnd
		end

		beamStart.CFrame = CFrame.new(-halfSize.X - 1, 0.15, 0)
		beamEnd.CFrame = CFrame.new(halfSize.X + 1, 0.15, 0)
	end
end

function Conserver:render(): boolean
	local _props = self.props
	local v = self.labels:Get()
	local stroke = self.stroke

	for _, parent in ipairs(v) do
		if stroke then
			continue
		end

		parent.TextColor3 = Color3.new(1, 1, 1)

		Create("UIGradient", {
			Color = self:getColor(),
			Offset = Vector2.new(0, -0.2),
			Rotation = 90,
			Parent = parent
		})

		Create("UIStroke", { Thickness = 4, Transparency = 0.5, Parent = parent })
	end

	self.stroke = true

	if not self.created then
		task.defer(function()
			self:onCreate()
		end)

		self.created = true
	end

	return true
end

return Conserver