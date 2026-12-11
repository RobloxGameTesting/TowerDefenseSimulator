local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local CandyCorn = {}
CandyCorn.DesiredType = "Word"
CandyCorn.Particle = "CandyCorn"

function CandyCorn:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 60, 0)),
		ColorSequenceKeypoint.new(0.301, Color3.fromRGB(238, 95, 0)),
		ColorSequenceKeypoint.new(0.31, Color3.fromRGB(239, 214, 27)),
		ColorSequenceKeypoint.new(0.588, Color3.fromRGB(239, 197, 31)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 201, 165))
	})
end

function CandyCorn:onCreate()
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

function CandyCorn:render(): boolean
	local v = self.labels:Get()
	local stroke = self.stroke

	for _, parent in ipairs(v) do
		if stroke then
			continue
		end

		parent.TextColor3 = Color3.new(1, 1, 1)

		Create("UIGradient", {
			Color = self:getColor(),
			Offset = Vector2.new(0, 0.025),
			Rotation = -90,
			Parent = parent
		})

		Create("UIStroke", {
			Color = Color3.fromRGB(107, 71, 0),
			Thickness = 4,
			Transparency = 0.5,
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

	return true
end

return CandyCorn