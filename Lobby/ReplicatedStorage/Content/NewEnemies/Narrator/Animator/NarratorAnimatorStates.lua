local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Narrator = ReplicatedStorage.Assets.Effects.Mob.Narrator
local LocalPlayer = Players.LocalPlayer

return {
	{
		name = "Walk",
		onEnter = function(_) end
	},
	{
		name = "Death",
		onEnter = function(object)
			object:animate("Death")

			local clone = object.legacySounds.Death:Clone()
			clone.Parent = LocalPlayer:WaitForChild("PlayerGui")
			clone:Play()

			clone.Ended:Connect(function()
				clone:Destroy()
			end)

			EasySound.bindTimeScale(clone)

			local left = object._hands.left
			local right = object._hands.right

			left:PlayAnimation("Death")
			right:PlayAnimation("Death")

			local position = object.Model.PrimaryPart.Node.WorldPosition + Vector3.new(0, 0.2, 0)

			TweenService:Create(left.handModel.Mesh, TweenInfo.new(3), {
				Color = Color3.fromRGB(49, 39, 43)
			}):Play()
			TweenService:Create(right.handModel.Mesh, TweenInfo.new(3), {
				Color = Color3.fromRGB(49, 39, 43)
			}):Play()

			object.Maid:Mark(RunService.Heartbeat:Connect(function(dt)
				local handModel = left.handModel
				local handModel2 = right.handModel

				handModel.PrimaryPart.CFrame = handModel.PrimaryPart.CFrame * CFrame.Angles(0, math.rad(10 * dt), 0) * CFrame.new(0, -dt * 2, 0)
				handModel2.PrimaryPart.CFrame = handModel2.PrimaryPart.CFrame * CFrame.Angles(0, math.rad(-10 * dt), 0) * CFrame.new(0, -dt * 2, 0)
			end))

			object:Delay(object.Stats.DeathTime)

			object.Model.Parent = nil

			local clone2 = Narrator.BaseExplosion:Clone()
			clone2.Position = position
			clone2.Parent = workspace
			EmitterManager.manualEmit(clone2)
			TimescaleUtilities.CleanUp(clone2, 5)
		end
	},
	{
		name = "HandSlam",
		onEnter = function(object, p)
			local left = p.Left
			local right = p.Right

			object.legacySounds.HandSlam:Play()

			local function createBezierCurveSlam(object2, vector3: Vector3)
				local position = object2.handModel:GetPivot().Position
				local v = position + Vector3.new(0, 10, 0)
				local v2 = (position + vector3) / 2 + Vector3.new(0, 8, 0)
				local v3 = vector3 + Vector3.new(0, 4, 0)

				local v4 = Bezier.new(position, v, v2, v3)

				local numberValue = Instance.new("NumberValue")
				numberValue.Value = 0
				local rotation = object2.handModel.PrimaryPart.CFrame.Rotation
				local v5 = math.rad((math.random(-380, 380)))

				TweenService:Create(
					numberValue,
					TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ Value = 1 }
				):Play()

				local preRenderConnection = nil

				TimescaleUtilities.Delay(0.3, function()
					object2:PlayAnimation("Slam")
					TimescaleUtilities.Delay(0.5, function()
						local clone = Narrator.HandSlam:Clone()
						clone.Position = vector3 + Vector3.new(0, 0.03, 0)
						clone.Parent = workspace.Trash
						EmitterManager.manualEmit(clone)
						TimescaleUtilities.CleanUp(clone, 5)
						object:Shake(2, 0.3)
					end)
				end)

				preRenderConnection = RunService.PreRender:Connect(function(dt)
					local v6 = v4:Get(numberValue.Value)
					rotation = rotation:Lerp(CFrame.Angles(0, v5, 0), dt * 2)
					object2.handModel.PrimaryPart.CFrame = CFrame.new(v6) * rotation

					if numberValue.Value >= 1 then
						preRenderConnection:Disconnect()
						numberValue:Destroy()
					end
				end)
			end

			if left then
				createBezierCurveSlam(object._hands.left, left)
			end

			TimescaleUtilities.Delay(0.1, function()
				if right then
					createBezierCurveSlam(object._hands.right, right)
				end
			end)
		end
	},
	{
		name = "HandLaser",
		onEnter = function(object, items)
			local handLaser = object.Stats.Moveset.HandLaser

			local v = Maid.new()

			local function createBeam(_, value, p)
				local clone = Narrator.HandBeam:Clone()
				clone.Parent = workspace.Trash

				local worldPosition = value.WorldPosition
				local total = 0

				TweenService:Create(clone.End.Light.PointLight, TweenInfo.new(1), {
					Brightness = 0.6
				}):Play()

				local flag = false
				local v2 = 0

				local preRenderConnection = RunService.PreRender:Connect(function(dt)
					total += dt * GameState.TimeScale
					clone.Start.Position = value.WorldPosition

					if flag then
						v2 = math.lerp(v2, 0, dt * 5)
						worldPosition = worldPosition:Lerp(value.WorldPosition, dt * 30)
					else
						v2 = math.lerp(v2, 1, dt * 5)
						worldPosition = worldPosition:Lerp(p, dt * 10)
					end

					local v3 = math.noise(total * 3, 0) * 0.5
					local v4 = math.cos(total * 5 + v3) * 0.06 * v2
					local v5 = math.sin(total * 5 + v3) * 0.06 * v2

					worldPosition += Vector3.new(v4, 0, v5)

					clone.End.Position = worldPosition
				end)

				v:Mark(function()
					flag = true

					TweenService:Create(
						clone.End.Light.PointLight,
						TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Brightness = 0 }
					):Play()

					for _, emitter in clone:GetDescendants() do
						if emitter:IsA("ParticleEmitter") then
							emitter.Enabled = false
						end
					end

					TimescaleUtilities.Delay(1, function()
						clone:Destroy()
						preRenderConnection:Disconnect()
					end)
				end)
			end

			local function faceAtPosition(object2, p)
				object2:PlayAnimation("Stun")

				local cframe = CFrame.new(math.random(-5, 5) * 0.3, math.random(-5, 5) * 0.3, math.random(-5, 5) * 0.3)

				v:Mark(RunService.PreRender:Connect(function(dt)
					local cframe2 = object2.handModel.PrimaryPart.CFrame
					local v2 = CFrame.new(cframe2.Position, p) * cframe
					object2.handModel.PrimaryPart.CFrame = cframe2:Lerp(v2, dt * 2)
				end))

				v:Mark(function()
					object2:StopAnimation("Stun")
					object2:PlayAnimation("StunEnd")
				end)
			end

			local v2 = { left = Vector3.new(0, 0, 0), right = Vector3.new(0, 0, 0) }

			for k, item in items do
				for i, child in object._hands[k].handModel.BeamRefs:GetChildren() do
					v2[k] += item[i]
					createBeam(object._hands.left, child.Value, item[i])
				end
			end

			for k, v3 in v2 do
				v2[k] = v3 / #items[k]
			end

			for k, v3 in v2 do
				faceAtPosition(object._hands[k], v3)
			end

			object.legacySounds.HandLaser:Play()

			object:Delay(handLaser.Duration)

			v:Sweep()
		end
	},
	{
		name = "HandSummon",
		onEnter = function(object)
			object:_animateLoop(1.4)
		end
	},
	{
		name = "BossBaseAttack",
		onEnter = function(object, p)
			warn("BossBaseAttack initiated")

			local v = p - workspace:GetServerTimeNow()

			local baseAttackIntro = object.animations.BaseAttackIntro
			baseAttackIntro:ScaleAnimationToTime(v + 0.5)
			baseAttackIntro:Play()

			local baseMaid = Maid.new()

			object._baseMaid = baseMaid

			object:_flash()

			baseMaid:Mark(function()
				baseAttackIntro:Stop()
			end)

			Shaker:Shake({ 0.5, 25, 0, 7, 4 }, 1.25, 2)

			local clone = Narrator.Shrinking:Clone()
			clone.Parent = workspace.Trash
			clone.Position = object.Model.PrimaryPart.Node.WorldPosition

			baseMaid:Mark(clone)

			task.spawn(function()
				local v2 = { value = 0 }

				local cframe = object.Model.PrimaryPart.CFrame
				local numberValue = Instance.new("NumberValue")
				local numberValue2 = Instance.new("NumberValue")
				local numberValue3 = Instance.new("NumberValue")

				baseMaid:Mark(numberValue)
				baseMaid:Mark(numberValue2)
				baseMaid:Mark(numberValue3)

				numberValue.Value = 5400
				numberValue2.Value = 20
				numberValue3.Value = 30

				local clone2 = Narrator.FlingBall:Clone()
				local part = clone2.Part
				clone2.Parent = workspace

				local clone3 = object.legacySounds.BaseAttackFlameBall:Clone()
				clone3.Looped = true
				clone3.Playing = true
				clone3.Volume = 2
				clone3.Parent = clone2

				object._flingBall = clone2

				spr.target(v2, 0.1, 0.6, { value = 1.2 })

				TweenService:Create(numberValue, TweenInfo.new(v, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					Value = 0
				}):Play()

				TweenService:Create(numberValue3, TweenInfo.new(v, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					Value = 0
				}):Play()

				TweenService:Create(
					numberValue2,
					TweenInfo.new(v, Enum.EasingStyle.Circular, Enum.EasingDirection.In),
					{ Value = 0 }
				):Play()

				local v3 = Vector3.new(0, 0, 0)
				local total = 0

				baseMaid:Mark(RunService.Heartbeat:Connect(function(dt)
					local v4 = dt * GameState.TimeScale

					local v5 = math.sin(numberValue3.Value * 4) * 9

					local v6 = cframe * CFrame.Angles(0, math.rad(numberValue.Value), 0) * CFrame.new(0, 5, numberValue2.Value) * CFrame.new(0, v5, 0)

					local v7 = (part.Position - Vector3.new(0, 0, 0)) / v4
					v3 = v3:Lerp(v7, (math.clamp(v4 * 5, 0, 1)))

					local v8 = math.clamp(v3.Magnitude / 20, 0.5, 1.6)

					clone3.PlaybackSpeed = math.lerp(v8 + math.sin(total * 2) / 2.5, clone3.PlaybackSpeed, v4 * 4) * 0.7 * GameState.TimeScale

					clone2:PivotTo(v6)
					clone2:ScaleTo((math.max(v2.value, 0.01)))

					total += v4
				end))

				baseMaid:Mark(clone2)
			end)

			local function faceAtPosition(data, p2)
				local shootStart = data._animations.ShootStart
				shootStart:ScaleAnimationToTime(v)
				shootStart:Play()
				local v2 = SpringClass.new(0, 0.7, 9)

				object[data.handName .. "spring"] = v2

				local random = Random.new()

				local cframe = CFrame.new(
					random:NextNumber(-5, 5) * 0.7,
					random:NextNumber(1, 12) * 1.1,
					random:NextNumber(-5, 5) * 0.7
				)

				local numberValue = Instance.new("NumberValue")
				baseMaid:Mark(numberValue)

				local tween = TweenService:Create(
					numberValue,
					TweenInfo.new(v - 2, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
					{ Value = 1 }
				)

				local tween2 = TweenService:Create(
					data.handModel.Mesh,
					TweenInfo.new(v, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ Color = Color3.fromRGB(49, 39, 43) }
				)

				tween:Play()
				tween2:Play()

				baseMaid:Mark(function()
					tween:Cancel()
					tween2:Cancel()
				end)

				local position = data.handModel.PrimaryPart.CFrame.Position

				baseMaid:Mark(RunService.PreRender:Connect(function(dt)
					local cframe2 = data.handModel.PrimaryPart.CFrame
					local v3 = CFrame.new(position, p2) * cframe

					local vector3 = Vector3.new(
						math.noise(os.clock() * 50, 0) * 0.2 * numberValue.Value,
						math.noise(0, os.clock() * 50) * 1 * numberValue.Value,
						math.noise(os.clock() * 50, os.clock() * 20) * 0.2 * numberValue.Value
					)

					data.handModel.PrimaryPart.CFrame = cframe2:Lerp(v3, dt * 2) * CFrame.new(vector3) * CFrame.new(0, 0, v2.p)
				end))

				TimescaleUtilities.Delay(v, function()
					TweenService:Create(
						numberValue,
						TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Value = 0 }
					):Play()
				end)

				baseMaid:Mark(function()
					TweenService:Create(
						numberValue,
						TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Value = 0 }
					):Play()
					shootStart:Stop()
				end)
			end

			local right = object._hands.right
			local left = object._hands.left

			local v2 = object.Path:GetScalar(object.Path.PathDistance) + Vector3.new(0, 1, 0)

			faceAtPosition(right, v2)
			faceAtPosition(left, v2)

			object:Delay(v - 10, function()
				object.legacySounds.BaseAttackCharge:Play()
			end)

			object:Delay(v + 4)

			baseMaid:Sweep()
		end
	},
	{
		name = "RageMode",
		onEnter = function(object)
			object:Shake(1.25, 3)

			object.legacySounds.RageMode:Play()

			object:animate("Rage")

			object:_flash()

			object:_animateVignette({
				transparency = 0.3,
				tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				color = Color3.new(1, 0, 0.54902)
			})

			object:Delay(1, function()
				object:_animateVignette({
					transparency = 1,
					tweenInfo = TweenInfo.new(7, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					color = Color3.new(1, 0.384314, 0.72549)
				})
			end)

			local v = Maid.new()
			task.spawn(function()
				for _ = 1, 5 do
					local numberValue = Instance.new("NumberValue")
					local numberValue2 = Instance.new("NumberValue")
					local numberValue3 = Instance.new("NumberValue")

					local numberValue4 = Instance.new("NumberValue")
					numberValue4.Value = 0

					v:Mark(numberValue)
					v:Mark(numberValue2)
					v:Mark(numberValue3)

					numberValue.Value = 360 * (6 * (math.random(1, 2) == 2 and -1 or 1))
					numberValue2.Value = 0
					numberValue3.Value = 30 * Random.new():NextNumber(0.5, 1.6)

					TweenService:Create(
						numberValue,
						TweenInfo.new(8, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
						{ Value = 0 }
					):Play()

					TweenService:Create(
						numberValue2,
						TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{
							Value = 60 * Random.new():NextNumber(0.5, 1.6)
						}
					):Play()

					TweenService:Create(
						numberValue4,
						TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Value = 1 }
					):Play()

					task.delay(6, function()
						TweenService:Create(
							numberValue2,
							TweenInfo.new(8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							{ Value = 0 }
						):Play()

						TweenService:Create(
							numberValue4,
							TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
							{ Value = 0 }
						):Play()
					end)

					local cframe = object.Model.PrimaryPart.CFrame

					local clone = Narrator.Beams:GetChildren()[math.random(1, #Narrator.Beams:GetChildren())]:Clone()
					clone.Parent = workspace

					local v2 = math.random(1, 15)

					clone.Start.CFrame = cframe * CFrame.new(math.random(-5, 5), v2, math.random(-5, 5))

					local v3 = math.random(0, 300)

					local cframe2 = CFrame.new(math.random(-5, 5), v2, math.random(-5, 5))

					spr.target({ value = 0 }, 1, 0.1, { value = 1 })

					for _, effect in clone:GetDescendants() do
						if not (effect:IsA("Beam") or effect:IsA("ParticleEmitter") or effect:IsA("Trail")) then
							continue
						end

						effect.Enabled = false
					end

					task.delay(0.01, function()
						for _, effect in clone:GetDescendants() do
							if not (effect:IsA("Beam") or effect:IsA("ParticleEmitter") or effect:IsA("Trail")) then
								continue
							end

							effect.Enabled = true
						end
					end)

					v:Mark(RunService.Heartbeat:Connect(function(_)
						clone.Start.CFrame = cframe * cframe2 * CFrame.new(
							math.sin(os.clock() * 1) * 4 * numberValue4.Value,
							math.sin(os.clock() * 3) * 6 * numberValue4.Value,
							math.cos(os.clock() * 4) * 12 * numberValue4.Value
						)

						local cframe3 = cframe * CFrame.new(
							math.sin(os.clock() + v3 * 1) * 20 * numberValue4.Value,
							math.sin(os.clock() + v3 * 2) * 30 * numberValue4.Value,
							math.cos(os.clock() + v3 * 1) * 20 * numberValue4.Value
						) * CFrame.Angles(0, math.rad(numberValue.Value), 0) * CFrame.new(0, 0, numberValue2.Value)
						clone.End.CFrame = cframe3
					end))

					task.delay(4, function()
						TweenService:Create(
							numberValue2,
							TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
							{ Value = 0 }
						):Play()

						TweenService:Create(
							numberValue4,
							TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
							{ Value = 0 }
						):Play()

						for _, effect in clone:GetDescendants() do
							if not (effect:IsA("Beam") or effect:IsA("ParticleEmitter") or effect:IsA("Trail")) then
								continue
							end

							effect.Enabled = false
						end
					end)

					v:Mark(clone)
				end
			end)

			object:Delay(4)
			v:Sweep()
		end
	}
}