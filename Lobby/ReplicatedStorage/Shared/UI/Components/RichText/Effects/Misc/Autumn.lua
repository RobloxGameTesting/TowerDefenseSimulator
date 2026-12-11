local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Autumn = {}
Autumn.DesiredType = "Word"
Autumn.Particle = "Autumn"

function Autumn:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 166, 41)),
		ColorSequenceKeypoint.new(0.083, Color3.fromRGB(243, 139, 11)),
		ColorSequenceKeypoint.new(0.175, Color3.fromRGB(244, 87, 28)),
		ColorSequenceKeypoint.new(0.388, Color3.fromRGB(255, 201, 165)),
		ColorSequenceKeypoint.new(0.663, Color3.fromRGB(255, 109, 12)),
		ColorSequenceKeypoint.new(0.856, Color3.fromRGB(245, 135, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(238, 166, 41))
	})
end

function Autumn:onCreate()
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

function Autumn:render(): boolean
	local _props = self.props
	local v = self.labels:Get()
	local stroke = self.stroke

	for _, parent in ipairs(v) do
		if stroke then
			continue
		end

		parent.TextColor3 = Color3.new(1, 1, 1)

		Create("UIGradient", { Color = self:getColor(), Rotation = -33, Parent = parent })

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

return Autumn