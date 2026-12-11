local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include

local filterDescendantsInstances = {}
local Map = workspace:FindFirstChild("Map")

if Map then
	table.insert(filterDescendantsInstances, Map)
end

local Ground = workspace:FindFirstChild("Ground")

if Ground then
	table.insert(filterDescendantsInstances, Ground)
end

raycastParams.FilterDescendantsInstances = filterDescendantsInstances

local deathwalker = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Mob"):WaitForChild("Deathwalker")

local function tweenBeam(instance, tweenInfo, width: number) -- 7 equivalent calls inferred from this helper
	return TweenService:Create(instance, tweenInfo, { Width0 = width, Width1 = width })
end

local function setBeamWidth(p, width: number) -- 4 equivalent calls inferred from this helper
	p.Width0 = width
	p.Width1 = width
end

local function enableParticles(folder, enabled: boolean)
	for _, emitter in pairs(folder:GetDescendants()) do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = enabled
		end
	end
end

local function createBeam(position: Vector3)
	local clone = ReplicatedStorage.Assets.Effects.Particles.KorbloxDeathBeam:Clone()
	clone:PivotTo(CFrame.new(position))
	clone.Parent = workspace

	local position2 = clone.BeamStart.Position
	local beam1End = clone.Beam1End
	local beam2End = clone.Beam2End
	local position3 = beam1End.Position
	local centerBeam = beam1End.Attachment.CenterBeam

	for _, attachment in pairs(clone:GetDescendants()) do
		if attachment:IsA("Attachment") then
			enableParticles(attachment, false)
		end
	end

	beam1End.Position = position2
	beam2End.Position = position2
	setBeamWidth(centerBeam, 2) -- inferred equivalent call
	local v = 0.2
	TweenService:Create(beam1End, TweenInfo.new(TimescaleUtilities.GetScaledTime(v), Enum.EasingStyle.Linear), {
		Position = position3
	}):Play()

	setBeamWidth(beam2End.BeamAttachment.WhiteBeam, 12) -- inferred equivalent call
	setBeamWidth(beam2End.BeamAttachment.BlackBeam, 10) -- inferred equivalent call
	setBeamWidth(beam2End.BeamAttachment.ColorBeam, 20) -- inferred equivalent call

	Shaker:Shake({ 15, 15, 0, 1.5 }, 0, 4)

	TimescaleUtilities.Wait(v)

	local v2 = 0.1
	TweenService:Create(centerBeam, TweenInfo.new(v2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Width0 = 0.5,
		Width1 = 0.5
	}):Play()
	tweenBeam(centerBeam, TweenInfo.new(TimescaleUtilities.GetScaledTime(v2)), 0.5):Play() -- inferred equivalent call

	TimescaleUtilities.Wait(v2)

	local v3 = 0.1
	tweenBeam(centerBeam, TweenInfo.new(TimescaleUtilities.GetScaledTime(v3)), 2):Play() -- inferred equivalent call

	TimescaleUtilities.Wait(v3)

	local v4 = 0.1
	tweenBeam(centerBeam, TweenInfo.new(TimescaleUtilities.GetScaledTime(v4)), 12):Play() -- inferred equivalent call

	TimescaleUtilities.Wait(v4)

	local v5 = 0.15

	beam2End.PointLight.Brightness = 12
	beam2End.PointLight.Range = 9

	beam2End.Aura1.ParticleEmitter.Enabled = true
	beam2End.Aura1.ParticleEmitter.Enabled = true

	TweenService:Create(beam2End, TweenInfo.new(TimescaleUtilities.GetScaledTime(v5)), {
		Position = position3
	}):Play()

	TimescaleUtilities.Wait(v5)

	for _, attachment in pairs(clone:GetDescendants()) do
		if attachment:IsA("Attachment") then
			enableParticles(attachment, true)
		end
	end

	TimescaleUtilities.Wait(3)

	local v6 = 2.5
	tweenBeam(centerBeam, TweenInfo.new(TimescaleUtilities.GetScaledTime(v6)), 0):Play() -- inferred equivalent call

	tweenBeam(beam2End.BeamAttachment.WhiteBeam, TweenInfo.new(TimescaleUtilities.GetScaledTime(v6)), 0):Play() -- inferred equivalent call

	tweenBeam(beam2End.BeamAttachment.ColorBeam, TweenInfo.new(TimescaleUtilities.GetScaledTime(v6)), 0):Play() -- inferred equivalent call

	tweenBeam(beam2End.BeamAttachment.BlackBeam, TweenInfo.new(TimescaleUtilities.GetScaledTime(v6)), 0):Play() -- inferred equivalent call

	TweenService:Create(beam2End.PointLight, TweenInfo.new(v6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Brightness = 0,
		Range = 9
	}):Play()

	for _, attachment in pairs(clone:GetDescendants()) do
		if attachment:IsA("Attachment") then
			enableParticles(attachment, false)
		end
	end

	TimescaleUtilities.Wait(5)

	return clone
end

return {
	{
		name = "Walk",
		onEnter = function(_) end
	},
	{
		name = "Death",
		onEnter = function(object)
			object:animate("Death")

			local humanoidRootPart = object.Model:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart then
				local v = humanoidRootPart.Position - Vector3.new(0, 3.5, 0)

				if humanoidRootPart:FindFirstChild("DeathSound") and humanoidRootPart.DeathSound:IsA("Sound") then
					EasySound.Play({
						id = humanoidRootPart.DeathSound.SoundId,
						volume = humanoidRootPart.DeathSound.Volume,
						playbackSpeed = humanoidRootPart.DeathSound.PlaybackSpeed,
						parent = humanoidRootPart,
						destroyOnEnd = true,
						soundGroupName = "Enemies"
					})
				end

				TimescaleUtilities.Wait(2)

				for _, descendant in pairs(object.Model:GetDescendants()) do
					if descendant:IsA("BasePart") and descendant.Transparency ~= 1 then
						TweenService:Create(
							descendant,
							TweenInfo.new(TimescaleUtilities.GetScaledTime(5), Enum.EasingStyle.Linear),
							{ Transparency = 1 }
						):Play()
					elseif descendant:IsA("ParticleEmitter") then
						descendant.Enabled = false
					end
				end

				createBeam(v):Destroy()
			end
		end
	},
	{
		name = "Swing",
		onEnter = function(object, vector3: Vector3)
			local face = object:face(vector3)
			object:animate("Swing")

			EasySound.Play({
				id = 113103568722739,
				volume = 1.5,
				parent = object.Model.HumanoidRootPart,
				soundGroupName = "Enemies"
			})

			TimescaleUtilities.Delay(1, function()
				local clone = deathwalker.SlashEffect:Clone()
				clone:PivotTo(object.Model:GetPivot() * CFrame.Angles(0, 1.5707963267948966, 0) - Vector3.new(0, -1, 0))

				EmitterManager.manualEmit(clone)
				local trash = workspace:FindFirstChild("Trash")

				if trash then
					clone.Parent = trash
				else
					clone.Parent = workspace
				end

				TimescaleUtilities.CleanUp(clone, 3)
			end)

			TimescaleUtilities.Wait(2.1)

			object.Rotation = CFrame.new() * face.Rotation
		end
	},
	{
		name = "Meteor",
		onEnter = function(object, vector3: Vector3, list)
			local face = object:face(vector3)
			object:animate("MeteorSummon")
			EasySound.Play({
				id = 135131971045465,
				volume = 1.5,
				parent = object.Model.HumanoidRootPart,
				soundGroupName = "Enemies"
			})

			for _, item in ipairs(list) do
				local v = item.openTime - 0.5
				TimescaleUtilities.Delay(v, function()
					local clone = deathwalker.RuneExplosion:Clone()
					clone.Parent = workspace.CurrentCamera
					clone.Position = item.cframe.Position
					EmitterManager.manualEmit(clone)
					Debris:AddItem(clone, 3)

					EasySound.Play({
						id = 122944221169670,
						volume = 0.5,
						parent = clone,
						soundGroupName = "Enemies"
					})
				end)
			end

			TimescaleUtilities.Wait(2.6)

			object.Rotation = CFrame.new() * face.Rotation
		end
	},
	{
		name = "LaserBeam",
		onEnter = function(object, data)
			object:animate("LaserSweep")

			EasySound.Play({
				id = 70476105459425,
				volume = 1.5,
				parent = object.Model.HumanoidRootPart,
				soundGroupName = "Enemies"
			})

			TimescaleUtilities.Wait(0.55)

			local clone = deathwalker.Beam:Clone()
			clone.Parent = workspace
			clone.Start:ScaleTo(0.001)

			local v = { progress = 0.001 }

			spr.target(v, 0.6, 8, { progress = 1 })

			clone:PivotTo(object.Model.HumanoidRootPart.CFrame)

			Shaker:Shake({ 1, 20, 0, 1.5 }, 0.1, 7)

			local v2 = object.Model.HumanoidRootPart.CFrame * CFrame.new(0, 0.25, 0)

			local total = 0

			local heartbeatConnection = nil

			local v3 = false
			local cframe = CFrame.new()
			local create = Create("NumberValue")
			local create2 = Create("NumberValue")
			create2.Value = 1

			TweenService:Create(create, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Value = 1
			}):Play()

			TweenService:Create(clone.EndPart.Light.PointLight, TweenInfo.new(0.1), {
				Brightness = 11
			}):Play()

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				local v4 = dt * GameState.TimeScale

				total += v4 * data.AnglePerSecond * create2.Value

				if total >= data.Angle and not v3 then
					v3 = true

					TweenService:Create(
						create,
						TweenInfo.new(1.06, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Value = 0 }
					):Play()

					TimescaleUtilities.Delay(1, function()
						clone:Destroy()
						heartbeatConnection:Disconnect()
						heartbeatConnection = nil
					end)

					for _, effect in clone.EndPart:GetDescendants() do
						if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
							effect.Enabled = false
						end
					end

					TweenService:Create(
						clone.EndPart.Light.PointLight,
						TweenInfo.new(1.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Brightness = 0 }
					):Play()

					TweenService:Create(
						create2,
						TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Value = 0 }
					):Play()

					spr.target(v, 1, 1, { progress = 0.001 })
				end

				clone.Start:PivotTo(object.Model.Torso.CFrame)
				clone.Start:ScaleTo(v.progress)

				local v5 = v2 * CFrame.Angles(0, math.rad(-total), 0) * CFrame.Angles(-math.rad(data.spreadAngleStart - 0), 0, 0)

				local raycastResult = workspace:Raycast(v5.Position, v5.LookVector * data.BeamRange, raycastParams)
				local v6

				if raycastResult then
					v6 = CFrame.new(raycastResult.Position)
				else
					v6 = v5 * CFrame.new(0, 0, -data.BeamRange)
				end

				cframe = v5:Lerp(v6, create.Value)

				clone.EndPart.CFrame = cframe
			end)
			object.Maid:Mark(heartbeatConnection)
		end
	}
}