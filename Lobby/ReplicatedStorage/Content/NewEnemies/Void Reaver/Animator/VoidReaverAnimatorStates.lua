local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local cframe = CFrame.new(0, 0.1, 0)
local VoidReaver = ReplicatedStorage.Assets.Effects.Mob.VoidReaver

local random = Random.new()

local function randomVector() -- 4 equivalent calls inferred from this helper
	return random:NextUnitVector()
end

return {
	{
		name = "Idle",
		onEnter = function(p)
			return { p }
		end
	},
	{
		name = "Walk",
		onEnter = function(p)
			return { p }
		end,
		onLeave = function(_) end
	},
	{
		name = "Death",
		onEnter = function(object)
			TweenService:Create(
				workspace.CurrentCamera,
				TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ FieldOfView = 60 }
			):Play()

			TimescaleUtilities.Delay(0.1, function()
				TweenService:Create(
					workspace.CurrentCamera,
					TweenInfo.new(4, Enum.EasingStyle.Circular, Enum.EasingDirection.Out),
					{ FieldOfView = 70 }
				):Play()
			end)

			object:_animateVignette({
				transparency = 0,
				tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				color = Color3.fromRGB(116, 66, 255)
			})

			TimescaleUtilities.Delay(0.05, function()
				object:_animateVignette({
					transparency = 1,
					tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					color = Color3.fromRGB(255, 255, 255)
				})
			end)

			object:_playSound("death")

			object:_emissiveTween(false)

			for _, emitter in object.Model.PrimaryPart:GetDescendants() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			for _, animation in object.animations do
				animation:Stop()
			end

			object.WalkTrack:Stop()
			object:_playAnimation("FinalDeath")

			object:Delay(0.1, function()
				for _, child in object.Model.RageBeams.Value:GetChildren() do
					child.Enabled = false
				end
			end)

			object:Delay(4, function()
				local clone = VoidReaver.DeathEffect:Clone()
				clone.CFrame = object.Model.RootPart.Node.WorldCFrame * CFrame.new(0, 0, -5) * CFrame.Angles(0, 1.5707963267948966, 0)
				clone.Parent = workspace.Trash

				for _, emitter in clone:GetDescendants() do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					emitter.Enabled = true
					TweenService:Create(emitter, TweenInfo.new(6), { TimeScale = 1 }):Play()
				end

				for _, part in object.Model:GetDescendants() do
					if part:IsA("BasePart") then
						TweenService:Create(part, TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
							LocalTransparencyModifier = 1
						}):Play()
					end
				end

				object:Delay(3, function()
					for _, emitter in clone:GetDescendants() do
						if emitter:IsA("ParticleEmitter") then
							emitter.Enabled = false
						end
					end
				end)

				object:_playSound("death_scream")
			end)
		end
	},
	{
		name = "Cursed Blade",
		onEnter = function(object, p, p2)
			object:_playSound("cursed_blade")

			local cursedBlade = object.Stats.Moveset["Cursed Blade"]

			object:_playAnimation("Cursed Blade")
			object:Face(p, TweenInfo.new(0.35), true)

			local clone = VoidReaver.CursedBlade:Clone()
			local surfaceGui = clone.UI.SurfaceGui
			surfaceGui.Frame.GroupTransparency = 1
			surfaceGui.Frame.UIScale.Scale = 0.3

			TweenService:Create(surfaceGui.Frame, TweenInfo.new(0.35), { GroupTransparency = 0 }):Play()
			TweenService:Create(
				surfaceGui.Frame.UIScale,
				TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Scale = 1 }
			):Play()

			clone:PivotTo(p2 * cframe)
			clone.Parent = workspace.Trash

			object:Delay(cursedBlade.SwingDelayDamage, function()
				EmitterManager.manualEmit(clone)

				TimescaleUtilities.Wait(0.3)

				TweenService:Create(
					surfaceGui.Frame,
					TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ GroupTransparency = 1 }
				):Play()
				TweenService:Create(
					surfaceGui.Frame.UIScale,
					TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ Scale = 0.6 }
				):Play()
			end)

			TimescaleUtilities.CleanUp(clone, 3)

			return { object }
		end
	},
	{
		name = "Void Judgement",
		onEnter = function(object, list)
			object:_playSound("void_judgement")

			local voidJudgement = object.Stats.Moveset["Void Judgement"]

			local v = object:_playAnimation("Void Judgement")
			v:AdjustSpeed(v.Controller.Length / (voidJudgement.BeamChargeTime * 1.454))
			local total = Vector3.new(0, 0, 0)

			for _, item in list do
				total += item
			end

			object:Face(total / #list, TweenInfo.new(0.35), true)

			object:_chargeSwordEffect(true)
			object:Delay(2, function()
				object:_chargeSwordEffect(false)
			end)

			for _, position in list do
				task.spawn(function()
					local clone = VoidReaver.VoidJudgement:Clone()
					clone:ScaleTo((math.max(voidJudgement.BeamRadius, 8)))
					clone:PivotTo(CFrame.new(position) * cframe)

					local main = clone.Main

					local surfaceGui = clone.Main.SurfaceGui
					surfaceGui.Frame.UIScale.Scale = 2
					surfaceGui.Frame.Indicator.ImageTransparency = 1
					surfaceGui.Frame.Shadow.ImageTransparency = 1

					spr.target(surfaceGui.Frame.UIScale, 0.6, 0.8, { Scale = 1 })

					TweenService:Create(
						surfaceGui.Frame.Indicator,
						TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ ImageTransparency = 0.1 }
					):Play()
					TweenService:Create(
						surfaceGui.Frame.Shadow,
						TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ ImageTransparency = 0.5 }
					):Play()

					clone.Parent = workspace.Trash
					TimescaleUtilities.CleanUp(clone, 10)

					object:Delay(voidJudgement.BeamChargeTime)

					object:Delay(1, function()
						TweenService:Create(
							surfaceGui.Frame.Indicator,
							TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{ ImageTransparency = 1 }
						):Play()
						TweenService:Create(
							surfaceGui.Frame.Shadow,
							TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{ ImageTransparency = 1 }
						):Play()

						spr.stop(surfaceGui.Frame.UIScale)

						TweenService:Create(
							surfaceGui.Frame.UIScale,
							TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{ Scale = 0.7 }
						):Play()
					end)

					if not object:IsAlive() then
						return
					end

					EmitterManager.manualEmit(main)

					for _, instance in main.Beams:GetChildren() do
						TweenService:Create(instance, TweenInfo.new(0.45), {
							Width0 = 0,
							Width1 = 0
						}):Play()
					end
				end)
			end

			return { object }
		end
	},
	{
		name = "Unnerving Gaze",
		onEnter = function(object, items)
			object:_playSound("unnerving_gaze")

			local unnervingGaze = object.Stats.Moveset["Unnerving Gaze"]

			local v = object:_playAnimation("Unnerving Gaze Intro")
			v:AdjustSpeed(v.Controller.Length / unnervingGaze.ChargeUpTime)

			local function smashEffect(position, value)
				local clone = VoidReaver.SmashExplosion:Clone()
				clone:ScaleTo(value or 4)
				clone:PivotTo(CFrame.new(position) * CFrame.new(0, 0.01, 0))
				clone.Parent = workspace.Trash
				EmitterManager.manualEmit(clone)
			end

			object.Maid:Mark(v.Controller.Stopped:Once(function()
				object:_playAnimation("Unnerving Gaze Outro")

				smashEffect(object.Model.SwordPoint.Value.WorldPosition)

				local worldPosition = object.Model.SwordPoint.Value.WorldPosition

				local function randomOffset()
					return (Vector3.new(
						Random.new():NextNumber(-6, 6),
						Random.new():NextNumber(2, 14),
						(Random.new():NextNumber(-6, 6))
					))
				end

				local function portalEffect(pathDistance, pathName)
					local v2 = GameState.Paths[object.PathTeam][tonumber(pathName)]
					local scalar = v2:GetScalar(pathDistance)
					local scalar2 = v2:GetScalar(pathDistance + 0.1)

					if not scalar then
						return
					end

					object:_playSound("portal_spawn", true)

					local clone = VoidReaver.Portal:Clone()
					clone:PivotTo(CFrame.new(scalar, scalar2) * cframe)

					clone:ScaleTo(0.01)
					local v3 = { progress = 0.01 }

					spr.target(v3, 0.5, 0.8, { progress = 1 })

					clone.Parent = workspace.Trash

					local heartbeatConnection = RunService.Heartbeat:Connect(function(_)
						clone:ScaleTo(v3.progress)
					end)

					object.Maid:Mark(heartbeatConnection)

					TimescaleUtilities.Delay(4, function()
						heartbeatConnection:Disconnect()
					end)

					object:Delay(unnervingGaze.PortalDelaySpawn, function()
						local clone2 = VoidReaver.EyeExplosion:Clone()
						clone2:ScaleTo(5)
						clone2:PivotTo(CFrame.new(scalar) * CFrame.new(0, 2, 0))
						clone2.Parent = workspace.Trash
						EmitterManager.manualEmit(clone2)
						clone:Destroy()
					end)
				end

				for _, item in items do
					local position = item.Position
					local pathDistance = item.PathDistance
					local pathName = item.PathName

					local clone = VoidReaver.Trail:Clone()

					local v2 = {
						worldPosition,
						worldPosition:Lerp(position + Vector3.new(0, 15, 0) + -randomOffset(), 0.25),
						worldPosition:Lerp(position + Vector3.new(0, 15, 0) + randomOffset(), 0.6),
						position
					}

					local v3 = Bezier.new(unpack(v2))

					local total = 0
					local number = Random.new():NextNumber(0.02, 0.06)
					local beamSpeedTime = unnervingGaze.BeamSpeedTime
					clone.Parent = workspace.Trash

					local heartbeatConnection = nil
					heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
						total += dt / beamSpeedTime * GameState.TimeScale

						clone.Position = v3:Get(total, 1)

						if total >= 1 then
							smashEffect(position, 8)
							heartbeatConnection:Disconnect()
							portalEffect(pathDistance, pathName)
						end
					end)

					object:Delay(number)
				end
			end))
		end
	},
	{
		name = "Void Rupture",
		onEnter = function(object, items)
			object:_playSound("rupture_intro")

			local controller = object:_playAnimation("Void Rupture").Controller

			local clones = {}
			object._currentEffects = clones

			local count = 0

			local connection = controller:GetMarkerReachedSignal("Swing"):Connect(function()
				count += 1

				if clones[count] then
					EmitterManager.manualEmit(clones[count])

					local surfaceGui = clones[count].Indicator.SurfaceGui
					TweenService:Create(
						surfaceGui.CanvasGroup.UIScale,
						TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
						{ Scale = 0.1 }
					):Play()

					for _, image in surfaceGui:GetDescendants() do
						if image:IsA("ImageLabel") then
							TweenService:Create(
								image,
								TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
								{ ImageTransparency = 1 }
							):Play()
						end
					end

					TimescaleUtilities.CleanUp(clones[count], 4)
				end
			end)

			for k, item in items do
				local clone = VoidReaver.VoidRupture["Slash" .. k]:Clone()
				clones[k] = clone

				if k ~= 1 then
					controller:GetMarkerReachedSignal("Face"):Wait()
				end

				object:Face(item.targetPosition, TweenInfo.new(0.55), true)

				clone:PivotTo(item.face * cframe)

				local surfaceGui = clone.Indicator.SurfaceGui
				surfaceGui.CanvasGroup.UIScale.Scale = 0.1
				TweenService:Create(
					surfaceGui.CanvasGroup.UIScale,
					TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Scale = 1 }
				):Play()

				for _, image in surfaceGui:GetDescendants() do
					if not image:IsA("ImageLabel") then
						continue
					end

					local imageTransparency = image.ImageTransparency
					image.ImageTransparency = 1
					TweenService:Create(image, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						ImageTransparency = imageTransparency
					}):Play()
				end

				clone.Parent = workspace.Trash
			end

			object.Maid:Mark(connection)
		end
	},
	{
		name = "ChargeSwing",
		onEnter = function(object)
			object:_playSound("rupture_charge_up")

			local voidRupture = object.Stats.Moveset["Void Rupture"]

			object:_chargeSwordEffect(true, 2)

			object._chargeSwing = object:_playAnimation("SwordCharge")
			object._chargingMaid = Maid.new()

			object.Maid:Mark(object._chargingMaid)

			local v = {}

			local count = 0
			object.charging = true

			local function getPositionForBeam()
				return {
					object.Position + Vector3.new(0, 50, 0) + randomVector() * 60, -- inferred equivalent call
					object.Position + Vector3.new(0, 20, 0) - randomVector() * 30, -- inferred equivalent call
					object.Position + Vector3.new(0, 10, 0) + randomVector() * 10, -- inferred equivalent call
					object.Model.SwordPoint.Value.WorldPosition
				}
			end

			object._chargingMaid:Mark(function()
				object:_chargeSwordEffect(false)

				for _, v2 in v do
					for _, trail in v2.trail:GetDescendants() do
						if trail:IsA("Trail") then
							trail.Enabled = false
						end
					end

					TimescaleUtilities.CleanUp(v2.trail, 3)
				end
			end)

			object._chargingMaid:Mark(task.spawn(function()
				for i = 1, 20 do
					count += 1

					local clone = VoidReaver.Trail:Clone()
					v[i] = {
						trail = clone,
						positions = getPositionForBeam(),
						t = 0,
						randomTime = Random.new():NextNumber(0.5, 1.25)
					}

					v[i].bez = Bezier.new(unpack(v[i].positions))

					clone.Position = v[i].positions[1]
					clone.Parent = workspace.Trash

					TimescaleUtilities.Wait(voidRupture.ChargeUpTime / 20)
				end
			end))

			object._chargingMaid:Mark(RunService.Heartbeat:Connect(function(dt)
				for i = 1, #v do
					local v2 = v[i]

					if not v2 then
						continue
					end

					v2.t += dt / v2.randomTime * GameState.TimeScale

					if v2.t > 1 then
						v2.t = 0
						v2.positions = getPositionForBeam()
						v2.bez = Bezier.new(unpack(v2.positions))

						for _, trail in v2.trail:GetDescendants() do
							if not trail:IsA("Trail") then
								continue
							end

							trail.Enabled = false
							local v3 = trail
							task.delay(0.01, function()
								v3.Enabled = true
							end)
						end
					end

					v2.trail.Position = v2.bez:Get(v2.t, 1)
				end
			end))

			local shake = object:_shake({
				mag = 1.1,
				rough = 20,
				fadeIn = voidRupture.ChargeUpTime * 0.85,
				posInfluence = 0.1,
				rotInfluence = 0.3,
				cancelTime = voidRupture.ChargeUpTime + 0.1,
				fadeOut = 0.7
			})

			object._chargingMaid:Mark(function()
				shake:Stop(0.1)
			end)

			object:_animateVignette({
				transparency = 1,
				tweenInfo = TweenInfo.new(0),
				color = Color3.fromRGB(255, 255, 255)
			})

			local tween = TweenService:Create(
				workspace.CurrentCamera,
				TweenInfo.new(voidRupture.ChargeUpTime + 0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In),
				{ FieldOfView = 50 }
			)

			tween:Play()

			object._chargingMaid:Mark(function()
				tween:Cancel()
			end)

			object:_animateVignette({
				transparency = 0,
				tweenInfo = TweenInfo.new(
					voidRupture.ChargeUpTime + 0.5,
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.In
				),
				color = Color3.fromRGB(0, 0, 0)
			})

			object.Replicator:Set("ChargeEffect", {
				enabled = true,
				animationLookFor = "SwordCharge",
				info = {
					waitTime = voidRupture.ChargeUpTime,
					infoIn = TweenInfo.new(
						voidRupture.ChargeUpTime + 0.5,
						Enum.EasingStyle.Quint,
						Enum.EasingDirection.In
					),
					infoOut = TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				}
			})

			local v2 = TimescaleUtilities.Delay(voidRupture.ChargeUpTime + 0.5, function()
				object._chargingMaid:Sweep()

				TweenService:Create(
					workspace.CurrentCamera,
					TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ FieldOfView = 90 }
				):Play()

				TimescaleUtilities.Delay(0.2, function()
					TweenService:Create(
						workspace.CurrentCamera,
						TweenInfo.new(6, Enum.EasingStyle.Circular, Enum.EasingDirection.Out),
						{ FieldOfView = 70 }
					):Play()
				end)

				object:_animateVignette({
					transparency = 0,
					tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					color = Color3.fromRGB(255, 255, 255)
				})

				TimescaleUtilities.Delay(0.05, function()
					object:_animateVignette({
						transparency = 1,
						tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						color = Color3.fromRGB(255, 255, 255)
					})
				end)

				object.Replicator:Set("ChargeEffect", { enabled = false })
			end)

			object._chargingMaid:Mark(function()
				pcall(function()
					task.cancel(v2)
				end)
			end)

			return { object }
		end,
		onLeave = function(p)
			if p._chargeSwing then
				p._chargeSwing:Stop()
			end
		end
	},
	{
		name = "VoidRuptureSwing",
		onEnter = function(object)
			object:_playSound("rupture_outro")
			object:_stopSound("rupture_charge_up")

			object:_playAnimation("Sword Spin")
			object._chargeSwing:Stop()

			local function sword(color)
				local clone = VoidReaver.SwordSpin:Clone()
				clone:ScaleTo(4)
				clone.sword.Color = color
				clone.sword.Transparency = 1

				clone.Parent = workspace.Trash

				TweenService:Create(
					clone.sword,
					TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
					{ Transparency = -3 }
				):Play()

				local numberValue = Instance.new("NumberValue")
				numberValue.Value = 0

				object.Maid:Mark(numberValue)
				TweenService:Create(
					numberValue,
					TweenInfo.new(0.45, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
					{ Value = 360 }
				):Play()

				local heartbeatConnection = RunService.Heartbeat:Connect(function()
					clone:PivotTo(object.Model:GetPivot() * CFrame.Angles(0, math.rad(-numberValue.Value), 0) * CFrame.new(0, 6, 27) * CFrame.Angles(0, 1.5707963267948966, 1.5707963267948966) * CFrame.Angles(0, 1.5707963267948966, 0))
				end)

				object:Delay(0.35, function()
					TweenService:Create(
						clone.sword,
						TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
						{ Transparency = 1 }
					):Play()
					TimescaleUtilities.CleanUp(clone, 1)
				end)

				object:Delay(0.45, function()
					heartbeatConnection:Disconnect()
				end)

				object.Maid:Mark(heartbeatConnection)
			end

			local create = Create("ColorCorrectionEffect", {
				Contrast = 20,
				Saturation = -1,
				Brightness = 0,
				TintColor = Color3.fromRGB(227, 16, 255),
				Parent = Lighting,
				Name = "VoidRuptureSwingCC"
			})

			TweenService:Create(Lighting, TweenInfo.new(0.03), { ExposureCompensation = 1 }):Play()

			TimescaleUtilities.Delay(0.03, function()
				TweenService:Create(
					Lighting,
					TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ ExposureCompensation = 0 }
				):Play()
			end)

			TweenService:Create(create, TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Contrast = 0,
				Saturation = 0,
				Brightness = 0,
				TintColor = Color3.fromRGB(255, 255, 255)
			}):Play()

			TimescaleUtilities.CleanUp(create, 5)
			local v = {
				Color3.fromRGB(255, 0, 234),
				Color3.fromRGB(141, 48, 255),
				Color3.fromRGB(255, 255, 255),
				Color3.fromRGB(0, 0, 0)
			}

			object:Delay(0.5, function()
				task.spawn(function()
					local clone = VoidReaver.SpinEffect:Clone()
					clone:PivotTo(object.Model:GetPivot() * CFrame.new(0, 1, 0))
					EmitterManager.manualEmit(clone)
					clone.Parent = workspace.Trash
					TimescaleUtilities.CleanUp(clone, 3)
				end)

				for k, v2 in v do
					object:Delay((k - 1) * 0.03, function()
						sword(v2)
					end)
				end
			end)

			return { object }
		end
	},
	{
		name = "VoidRuptureFailed",
		onEnter = function(object, p)
			object:_playSound("rupture_cancel")
			object:_stopSound("rupture_intro")

			if object._chargingMaid then
				object._chargingMaid:Sweep()
			end

			pcall(function()
				for _, currentEffect in object._currentEffects do
					if not currentEffect then
						continue
					end

					local surfaceGui = currentEffect.Indicator.SurfaceGui
					TweenService:Create(
						surfaceGui.CanvasGroup.UIScale,
						TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
						{ Scale = 0.1 }
					):Play()

					for _, image in surfaceGui:GetDescendants() do
						if image:IsA("ImageLabel") then
							TweenService:Create(
								image,
								TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
								{ ImageTransparency = 1 }
							):Play()
						end
					end

					TimescaleUtilities.CleanUp(currentEffect, 4)
				end
			end)

			object._currentEffects = nil

			object:_stopAnimation("Void Rupture")

			object:_shake({
				mag = 1.1,
				rough = 10,
				fadeIn = 0,
				posInfluence = 0.2,
				rotInfluence = 0.1,
				cancelTime = 0,
				fadeOut = 2
			})

			object.Replicator:Set("ChargeEffect", { enabled = false })

			if p then
				TweenService:Create(
					workspace.CurrentCamera,
					TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ FieldOfView = 60 }
				):Play()

				TimescaleUtilities.Delay(0.1, function()
					TweenService:Create(
						workspace.CurrentCamera,
						TweenInfo.new(4, Enum.EasingStyle.Circular, Enum.EasingDirection.Out),
						{ FieldOfView = 70 }
					):Play()
				end)

				object:_animateVignette({
					transparency = 0,
					tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					color = Color3.fromRGB(116, 66, 255)
				})

				TimescaleUtilities.Delay(0.05, function()
					object:_animateVignette({
						transparency = 1,
						tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						color = Color3.fromRGB(255, 255, 255)
					})
				end)
			else
				object:_knockAnimation(true)
			end

			if object._chargeSwing then
				object._chargeSwing:Stop()
			end

			if object._chargingMaid then
				object._chargingMaid:Sweep()
			end

			return { object }
		end
	},
	{
		name = "VoidRuptureFailedEnd",
		onEnter = function(object)
			object:_knockAnimation(false)
		end
	},
	{
		name = "RageMode",
		onEnter = function(object)
			object:_playSound("rage_mode")

			local controller = object:_playAnimation("Rage").Controller
			object._didRage = true

			for _, child in object.Model.RageBeams.Value:GetChildren() do
				child.Enabled = true
			end

			object:Delay(0.02, function()
				object.Replicator:Set("ChargeEffect", {
					enabled = true,
					animationLookFor = "Rage",
					tvStatic = true,
					info = {
						waitTime = 2,
						infoIn = TweenInfo.new(2, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
						infoOut = TweenInfo.new(15, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
					}
				})
			end)

			object:Delay(2.5, function()
				object.Replicator:Set("ChargeEffect", {
					enabled = true,
					animationLookFor = "Rage",
					tvStatic = false,
					info = {
						waitTime = 2,
						infoIn = TweenInfo.new(2, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
						infoOut = TweenInfo.new(15, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
					}
				})

				object:Delay(1, function()
					object.Replicator:Set("ChargeEffect", { enabled = false, tvStatic = false })
				end)
			end)

			controller:GetMarkerReachedSignal("Effect1"):Once(function()
				for _, instance in object.Model.RageObjects:GetChildren() do
					TweenService:Create(instance, TweenInfo.new(0.2), { Transparency = 0 }):Play()
					TimescaleUtilities.Wait(0.4)
				end
			end)

			controller:GetMarkerReachedSignal("Effect2"):Once(function()
				local helmet = object.Model.Helmet
				local clone = helmet:Clone()
				helmet.Transparency = 1

				clone.Parent = workspace.Trash
				clone.Anchored = true

				for _, motor6D in clone:GetDescendants() do
					if motor6D:IsA("Motor6D") then
						motor6D:Destroy()
					end
				end

				ItemDrop.Drop(
					helmet.Position,
					helmet.Position + Vector3.new(0, -12, 0) + randomVector() * Vector3.new(1, 0, 1) * 20, -- inferred equivalent call
					clone,
					7,
					-2,
					4,
					function(p, _, _)
						return CFrame.Angles(math.rad(p * 10), -math.rad(p * 12), (math.rad(p * 50)))
					end
				)
			end)

			return { object }
		end
	},
	{
		name = "FinalStand",
		onEnter = function(object)
			local v = object:_playAnimation("Run")
			object._finalStand = true

			local numberValue = Instance.new("NumberValue")
			numberValue.Value = 0

			object:Delay(1.5, function()
				TweenService:Create(numberValue, TweenInfo.new(1), { Value = 1 }):Play()
			end)

			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				if not object:IsAlive() then
					heartbeatConnection:Disconnect()
					return
				end

				v.Controller:AdjustWeight(numberValue.Value)
				v.Controller:AdjustSpeed(object.Speed / v.Controller.Length / 2)
			end)

			object.Maid:Mark(object._connectStompSound(object.animations.Run))

			for _, emitter in object.Model.PrimaryPart:GetChildren() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			object:_knockAnimation(false)

			return { object }
		end
	},
	{
		name = "FinalStandSimple",
		onEnter = function(object)
			local v = object:_playAnimation("Run")
			object._finalStand = true

			local numberValue = Instance.new("NumberValue")
			numberValue.Value = 0

			object:Delay(1.5, function()
				TweenService:Create(numberValue, TweenInfo.new(1), { Value = 1 }):Play()
			end)

			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				if not object:IsAlive() then
					heartbeatConnection:Disconnect()
					return
				end

				v.Controller:AdjustWeight(numberValue.Value)
				v.Controller:AdjustSpeed(object.Speed / v.Controller.Length / 2)
			end)

			for _, emitter in object.Model.PrimaryPart:GetChildren() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			return { object }
		end
	}
}