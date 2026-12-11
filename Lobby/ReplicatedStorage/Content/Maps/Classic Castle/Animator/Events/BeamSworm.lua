local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local BeamSworm = { map = nil, maid = nil }

local v = { Color3.fromRGB(37, 255, 200), Color3.fromRGB(107, 255, 53), Color3.fromRGB(251, 255, 0) }

local random = Random.new()

local renderSteppedConnection = nil

function BeamSworm.rewind(p)
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if p.map:FindFirstChild("BeamSworm") then
		p.map.BeamSworm:Destroy()
	end
end

function BeamSworm.start(p)
	local boundingBox = p.map:GetBoundingBox()
	local beamSworm = Instance.new("Model")
	beamSworm.Name = "BeamSworm"

	local center = Instance.new("Part")
	center.Anchored = true
	center.CanCollide = false
	center.Size = Vector3.new(1, 1, 1)
	center.Position = Vector3.new(boundingBox.X, 15, boundingBox.Z)
	center.Name = "Center"
	center.Parent = beamSworm

	beamSworm.Parent = p.map
	local total = 0

	for i = 1, 60 do
		local clone = p.map.Misc.Trails.CorruptionTrail:Clone()
		clone.Anchored = true
		clone.CanCollide = false
		clone.Size = Vector3.new(1, 1, 1)
		clone.CFrame = center.CFrame * CFrame.Angles(0, math.rad(i * 36), 0) * CFrame.new(0, i * 4 + 30, -250)

		clone.Parent = beamSworm

		clone.Trail.Color = ColorSequence.new(v[random:NextInteger(1, #v)])
	end

	local cframe = center.CFrame

	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		total += dt * 90 * GameState.TimeScale
		beamSworm:PivotTo(cframe * CFrame.Angles(0, math.rad(total), 0))

		for _, part in pairs(beamSworm:GetChildren()) do
			if part:IsA("BasePart") then
				part.CFrame *= CFrame.new(0, 0, (math.sin((tick()))))
			end
		end
	end)
end

return BeamSworm