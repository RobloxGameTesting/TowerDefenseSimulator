local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)

local v = {}
local v2 = {}
local v3 = {}
local v4 = {}
local random = Random.new()

local function getRockMultiplier(part) -- 2 equivalent calls inferred from this helper
	local rockMultiplier = math.max(0.2, 1 - part.Size.Magnitude / 60)

	if part:GetAttribute("Multiplier") then
		rockMultiplier *= part:GetAttribute("Multiplier")
	end

	return rockMultiplier
end

local function init()
	TagObserver("FLOATING_ROCK", function(part)
		if not part:IsA("BasePart") then
			return
		end

		v[part] = part
		v2[part] = random:NextUnitVector()
		v3[part] = part.CFrame.Position
		v4[part] = getRockMultiplier(part) -- inferred equivalent call
		local multiplierChangedConnection

		if SharedGameConstants.IS_PROD then
			multiplierChangedConnection = nil
		else
			multiplierChangedConnection = part:GetAttributeChangedSignal("Multiplier"):Connect(function()
				v4[part] = getRockMultiplier(part) -- inferred equivalent call
			end)
		end

		return function()
			if multiplierChangedConnection and multiplierChangedConnection.Connected then
				multiplierChangedConnection:Disconnect()
			end

			v[part] = nil
			v2[part] = nil
			v3[part] = nil
		end
	end)

	RunService.Stepped:Connect(function(_, _: number)
		local v5 = tick() * 2
		local v6 = {}
		local v7 = {}

		for k in v do
			local v8 = v2[k]

			local v9 = v3[k]
			local rotation = k.CFrame.Rotation
			local v10 = v4[k]

			local v11 = v10 * 0.001
			local v12 = math.clamp(v10 ^ 2, 0.4, 0.8) * 0.1 * 10

			local v13 = v9 + Vector3.new(0, math.sin(v8.Y * 100 + v5) * 0.5 * v12, 0)
			local v14 = rotation * CFrame.Angles(v8.X * v11, v8.Y * v11, v8.Z * v11)

			table.insert(v6, CFrame.new(v13) * v14)
			table.insert(v7, k)
		end

		workspace:BulkMoveTo(v7, v6, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

task.spawn(init)

return nil