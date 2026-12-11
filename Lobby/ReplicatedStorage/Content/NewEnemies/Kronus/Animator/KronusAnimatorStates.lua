local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local TweenService2 = game:GetService("TweenService")

local v = { Vector3.new(1, 25, 1), Vector3.new(25, 1, 1), Vector3.new(1, 1, 25) }

local CurrentCamera = workspace.CurrentCamera
local KronusAnimatorStates = {}

local TimeSphere = ReplicatedStorage.Assets.Effects.Misc.TimeSphere
local random = Random.new()

local function tweenScale(clone, p: number, tweenInfo)
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = clone:GetScale()
	numberValue.Changed:Connect(function(p2)
		clone:ScaleTo(p2)
	end)

	local tween = TweenService2:Create(numberValue, tweenInfo, { Value = p })

	tween.Completed:Once(function()
		numberValue:Destroy()
	end)

	tween:Play()
	return tween
end

local function timeSphereEffect(hourGlass)
	local currentCamera = workspace.CurrentCamera
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.Saturation = 0
	colorCorrectionEffect.Parent = Lighting

	local function animateIn()
		task.delay(0.05, function()
			local v2 = 0
			local v3 = 1

			local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
				v2 = math.lerp(v2, v3, dt * 4)

				currentCamera.CFrame *= CFrame.new(
					random:NextNumber(-50, 50) * v2 * dt,
					random:NextNumber(-50, 50) * v2 * dt,
					random:NextNumber(-50, 50) * v2 * dt
				)
			end)

			task.delay(0.5, function()
				v3 = 0
				task.wait(2)
				renderSteppedConnection:Disconnect()
			end)

			TweenService2:Create(
				colorCorrectionEffect,
				TweenInfo.new(0.08, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Contrast = 2, Saturation = -1 }
			):Play()

			task.wait(0.08)

			TweenService2:Create(
				colorCorrectionEffect,
				TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Contrast = 0, TintColor = Color3.fromRGB(209, 255, 208), Saturation = -1 }
			):Play()
		end)

		for k, vertexColor in v do
			local clone = TimeSphere:Clone()
			local ball = clone.Ball
			local mesh = ball.Mesh

			ball.CFrame = hourGlass.CFrame * CFrame.Angles(
				random:NextNumber() * 6.283185307179586,
				random:NextNumber() * 6.283185307179586,
				random:NextNumber() * 6.283185307179586
			)

			ball.Transparency = -99999
			mesh.VertexColor = vertexColor
			clone.Parent = workspace.Terrain

			tweenScale(
				clone,
				100 - 1 * (k - 1) * 1,
				TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.In)
			)

			TweenService2:Create(ball, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {
				Transparency = -1
			}):Play()

			TweenService2:Create(ball, TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Orientation = ball.Orientation + Vector3.new(0, 300 + random:NextInteger(100, 150), 0)
			}):Play()

			task.delay(0.8, function()
				TweenService2:Create(ball, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {
					Transparency = 1
				}):Play()
				task.wait(1)
				clone:Destroy()
			end)

			task.wait(0.05)
		end
	end

	local function animateOut()
		task.delay(0.5, function()
			local v2 = 0
			local v3 = 1

			local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
				v2 = math.lerp(v2, v3, dt * 4)

				currentCamera.CFrame *= CFrame.new(
					random:NextNumber(-50, 50) * v2 * dt,
					random:NextNumber(-50, 50) * v2 * dt,
					random:NextNumber(-50, 50) * v2 * dt
				)
			end)

			task.delay(0.5, function()
				v3 = 0
				task.wait(2)
				renderSteppedConnection:Disconnect()
			end)

			task.wait(0.15)

			TweenService2:Create(
				colorCorrectionEffect,
				TweenInfo.new(0.08, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Contrast = 2, Saturation = -1, TintColor = Color3.fromRGB(255, 255, 255) }
			):Play()

			task.wait(0.2)

			TweenService2:Create(colorCorrectionEffect, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {
				Saturation = 0,
				Contrast = 0
			}):Play()

			task.delay(1, function()
				colorCorrectionEffect:Destroy()
			end)
		end)

		for k, vertexColor in v do
			local clone = TimeSphere:Clone()
			local ball = clone.Ball
			local mesh = ball.Mesh

			clone:ScaleTo(100 - 1 * (k - 1) * 1)
			ball.CFrame = hourGlass.CFrame * CFrame.Angles(
				random:NextNumber() * 6.283185307179586,
				random:NextNumber() * 6.283185307179586,
				random:NextNumber() * 6.283185307179586
			)

			mesh.VertexColor = vertexColor
			ball.Transparency = 1
			clone.Parent = workspace.Terrain

			task.delay(0.4, function()
				tweenScale(clone, 0.01, TweenInfo.new(0.6, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out))
			end)

			TweenService2:Create(ball, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
				Transparency = -9999
			}):Play()

			task.delay(0.02, function()
				TweenService2:Create(ball, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
					Orientation = ball.Orientation + Vector3.new(0, 400 + random:NextInteger(100, 150), 0)
				}):Play()
			end)

			task.delay(0.4, function()
				TweenService2:Create(ball, TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
					Transparency = 1
				}):Play()

				task.wait(0.6)
				clone:Destroy()
			end)

			task.wait(0.05)
		end
	end

	animateIn()
	return animateOut
end

KronusAnimatorStates.Walk = {
	name = "Walk",
	onEnter = function(_) end,
	onLeave = function(_) end
}

KronusAnimatorStates.SweepingIce = {
	name = "SweepingIce",
	onEnter = function(object, vector3: Vector3)
		local face = object:face(vector3, 0.5)
		object.Rotation = CFrame.new() * face.Rotation

		object:playAnimation("SweepingIce")

		EasySound.Play({
			id = 75818865677869,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})

		TimescaleUtilities.Delay(0.9, function()
			local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.Slash:Clone()
			clone.CFrame = face
			clone.Parent = CurrentCamera
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 2)
		end)

		TimescaleUtilities.Delay(1, function()
			local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.IceSpikes:Clone()
			local position = object.Model.PrimaryPart.Node.WorldCFrame.Position
			clone:PivotTo((CFrame.lookAt(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))))
			clone.Parent = CurrentCamera

			EasySound.Play({
				id = 140082119813309,
				parent = clone.PrimaryPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			EasySound.Play(
				{
					id = 126908890778057,
					parent = clone.PrimaryPart,
					destroyOnEnd = true,
					soundGroupName = "Enemies"
				},
				2
			)

			for i = 1, #clone:GetChildren() do
				local v2 = clone[i]

				for _, child in ipairs(v2:GetChildren()) do
					local cframe = child.CFrame
					local size = child.Size

					child.Transparency = 0.35
					child.Size *= 0.5
					child.CFrame *= CFrame.new(0, -size.Y, size.Z / 2)
					local v3 = child
					TimescaleUtilities.Delay(i * 0.1, function()
						TweenService:Create(v3, TweenInfo.new(i * 0.05 + 0.35, Enum.EasingStyle.Quint), {
							CFrame = cframe,
							Size = size
						}):Play()

						object:Wait(2)

						TweenService:Create(
							v3,
							TweenInfo.new(i * 0.5 + 4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							{
								Size = v3.Size * 0,
								CFrame = v3.CFrame * CFrame.new(0, 0, size.Z * 100 / 100 / 2) - Vector3.new(0, size.Y * 100 / 100, 0)
							}
						):Play()
					end)
				end
			end
		end)
	end
}

KronusAnimatorStates.TimeScale = {
	name = "TimeScale",
	onEnter = function(object)
		object.TimeScaled = false
		object:playAnimation("TimeScale")

		local v2 = EasySound.Create({
			id = 129796947416917,
			destroyOnEnd = true,
			looped = true,
			timeScaled = false,
			volume = 0.4,
			soundGroupName = "Enemies"
		})

		local v3 = EasySound.Create({
			id = 107297843118561,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			timeScaled = false,
			soundGroupName = "Enemies"
		})

		EasySound.Play({
			id = 123804808949838,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			timeScaled = false,
			soundGroupName = "Enemies"
		})

		object:Delay(1, function()
			local animateOut = timeSphereEffect(object.Model.HourGlass)
			v2:Play()

			repeat
				task.wait()
				local timeScaleEndsAt = object.Replicator:Get("TimeScaleEndsAt")
			until timeScaleEndsAt and timeScaleEndsAt <= workspace:GetServerTimeNow() or not object.Model.Parent

			object.TimeScaled = true

			animateOut()
			v3:Play()

			TweenService2:Create(v2, TweenInfo.new(1, Enum.EasingStyle.Exponential), { Volume = 0 }):Play()

			task.delay(1, function()
				v2:Destroy()
			end)
		end)
	end,
	onLeave = function(_) end
}

KronusAnimatorStates.IceStorm = {
	name = "IceStorm",
	onEnter = function(object)
		object:playAnimation("IceStorm")

		EasySound.Play({
			id = 103021026949087,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})
	end
}

KronusAnimatorStates.Summon = {
	name = "Summon",
	onEnter = function(object)
		local summonTime = object.Stats.Moveset.Summon.SummonTime
		local v2 = object:playAnimation("SummonIntro")

		v2:GetMarkerReachedSignal("Pause"):Connect(function()
			v2:AdjustSpeed(0)
		end)

		EasySound.Play({
			id = 75818865677869,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})

		local clone = ReplicatedStorage.Assets.Effects.Particles.VoidStorm:Clone()
		clone.Position = object.Model.PrimaryPart.Position
		clone.Parent = CurrentCamera

		local v3 = EasySound.Play({
			id = 129001330597344,
			parent = clone,
			looped = true,
			volume = 0
		})

		local total = 0
		local volume = 0
		local v4 = object.Model.PrimaryPart.CFrame
		local flag = true
		local renderSteppedConnection = nil

		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
			local v5 = flag and 1 or 0

			if not (object.Model and object.Model.Parent) then
				renderSteppedConnection:Disconnect()
				return
			end

			local cframe = object.Model.PrimaryPart.CFrame
			local v6

			if flag then
				v6 = cframe * CFrame.Angles(0, -1.5707963267948966, 1.5707963267948966)
				v4 = v6
			else
				v6 = v4
			end

			volume = math.lerp(volume, v5, dt * GameState.TimeScale * 5)
			total += math.rad(volume * 180) * dt * GameState.TimeScale

			v3.Volume = volume
			clone.CFrame = v6 * CFrame.Angles(total, 0, 0)
		end)

		object:Wait(summonTime)

		v2:Stop()
		object:playAnimation("SummonOutro")

		flag = false

		for _, emitter in ipairs(clone:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = false
			end
		end

		task.delay(2, function()
			renderSteppedConnection:Disconnect()
			clone:Destroy()
		end)
	end
}

return KronusAnimatorStates