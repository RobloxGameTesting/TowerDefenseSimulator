local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local FallenKing = ReplicatedStorage.Assets.Effects.Mob.FallenKing
local Effects = {}

function Effects.DeathEffect(p)
	local clone = FallenKing[`Death{p.phase}`]:Clone()

	local y = p.Model:GetExtentsSize().Y

	local v = { value = 0 }
	spr.target(v, 0.48, 0.71, { value = y })

	clone.Cylinder.Transparency = 1
	clone.flip.Transparency = 1

	TweenService:Create(clone.Cylinder, TweenInfo.new(1), { Transparency = 0.25 }):Play()
	TweenService:Create(clone.flip, TweenInfo.new(1), { Transparency = 0.95 }):Play()

	local heartbeatConnection = RunService.Heartbeat:Connect(function()
		clone.Cylinder.Size = Vector3.new(v.value, 900, v.value)
		clone.flip.Size = Vector3.new(v.value + 1, 900, v.value + 1)
	end)

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("Light") then
			TweenService:Create(descendant, TweenInfo.new(1), { Brightness = 14 }):Play()
		end

		if descendant:IsA("ParticleEmitter") then
			descendant.Enabled = true
		end
	end

	clone:PivotTo(p.Model.PrimaryPart.Node.WorldCFrame * CFrame.Angles(0, 0, 1.5707963267948966))
	clone.Parent = workspace.CurrentCamera

	TimescaleUtilities.Delay(5, function()
		heartbeatConnection:Disconnect()

		TweenService:Create(clone.Cylinder, TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Transparency = 1,
			Size = Vector3.new(0, 0, 0)
		}):Play()
		TweenService:Create(clone.flip, TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Transparency = 1,
			Size = Vector3.new(0, 0, 0)
		}):Play()

		for _, descendant in clone:GetDescendants() do
			if descendant:IsA("Light") then
				TweenService:Create(descendant, TweenInfo.new(1), { Brightness = 0 }):Play()
			end

			if descendant:IsA("ParticleEmitter") then
				descendant.Enabled = false
			end
		end
	end)
end

function Effects.splines(p)
	local v = { Color3.fromRGB(37, 237, 255), Color3.fromRGB(255, 47, 227) }

	local v2 = {
		ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.142, Color3.fromRGB(37, 237, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(67, 10, 255))
		}),
		ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.142, Color3.fromRGB(255, 47, 227)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 26, 255))
		})
	}
	local v3 = {}
	local clones = {}
	local connections = {}

	for i = 1, 30 do
		local clone = FallenKing.Trail:Clone()

		local v4 = math.random(1, #v2)
		clone.Trail.Color = v2[v4]
		clone.ParticleEmitter.Color = ColorSequence.new(v[v4])

		clone.Parent = workspace.CurrentCamera
		v3[clone] = i * 30
		table.insert(clones, clone)
	end

	local v4 = workspace.CurrentCamera.CFrame * CFrame.new(0, 100, 0)

	local RunService2 = game:GetService("RunService")
	table.insert(connections, RunService2.RenderStepped:Connect(function(dt)
		local v5 = {}
		local v6 = {}

		for k, v7 in v3 do
			local v8 = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -25) * CFrame.Angles(0, 0.7853981633974483, 0.17453292519943295)

			v4 = v4:Lerp(v8, dt * 2)

			local v9 = math.noise(v7 * 1.23) * 400
			local v10 = math.noise(v7 * 4) * 60
			local v11 = math.noise(v7 / 2) * 200

			local v12 = v4 * CFrame.new(v9, v10, v11)

			v3[k] += dt / 4

			table.insert(v5, k)
			table.insert(v6, v12)
		end

		workspace:BulkMoveTo(v5, v6, Enum.BulkMoveMode.FireCFrameChanged)
	end))

	p.Maid:Mark(function()
		for _, v5 in clones do
			v5:Destroy()
		end

		for _, connection in connections do
			connection:Disconnect()
		end

		table.clear(connections)
		table.clear(clones)
		table.clear(v3)
	end)
end

function Effects.phase2(p)
	local fallenVFX = FallenKing.CameraVFX:Clone()
	fallenVFX.Name = "FallenVFX"
	fallenVFX.Parent = workspace.CurrentCamera
	local sky

	if Lighting:FindFirstChildOfClass("Sky") then
		sky = nil
	else
		sky = Instance.new("Sky")
		sky.Name = "Sky"
		sky.Parent = Lighting
	end

	local fallenAtmosphere = Instance.new("Atmosphere")
	fallenAtmosphere.Name = "FallenAtmosphere"
	fallenAtmosphere.Color = Color3.fromRGB(199, 91, 176)
	fallenAtmosphere.Decay = Color3.fromRGB(154, 20, 107)
	fallenAtmosphere.Density = 0
	fallenAtmosphere.Glare = 0
	fallenAtmosphere.Haze = 0

	fallenAtmosphere.Parent = Lighting

	local heartbeatConnection = RunService.Heartbeat:Connect(function()
		fallenVFX.CFrame = workspace.CurrentCamera.CFrame
	end)

	TweenService:Create(fallenAtmosphere, TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Density = 0.546,
		Glare = 1.3,
		Haze = 2.54
	}):Play()

	TweenService:Create(Lighting, TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		ClockTime = 17.5
	}):Play()

	p.Maid:Mark(function()
		TimescaleUtilities.Delay(6, function()
			fallenAtmosphere:Destroy()
			fallenVFX:Destroy()

			if sky then
				sky:Destroy()
			end

			heartbeatConnection:Disconnect()
		end)
	end)
end

return Effects