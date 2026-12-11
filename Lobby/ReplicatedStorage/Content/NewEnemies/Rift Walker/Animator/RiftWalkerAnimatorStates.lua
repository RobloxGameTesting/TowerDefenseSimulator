local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Modules.ItemDrop)
require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService2 = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local riftWalker = ReplicatedStorage.Assets.Effects.Mob["Rift Walker"]

local clone = riftWalker.Lord_Exo:Clone()
clone.Parent = workspace
local v = {}

for _, child in clone.Animations:GetChildren() do
	v[child.Name] = Animation.new({
		Track = child,
		Target = clone.AnimationController.Animator,
		IgnorePriority = true,
		Preload = true
	})
end

clone:PivotTo(CFrame.new(0, 10000, 0))

local function validEmitter(effect) -- 1 equivalent call inferred from this helper
	return effect and effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam")
end

local function toggleEmitters(folder, enabled) -- 8 equivalent calls inferred from this helper
	for _, descendant in folder:GetDescendants() do
		if validEmitter(descendant) then -- inferred equivalent call
			descendant.Enabled = enabled
		end
	end
end

return {
	{
		name = "Walk",
		onEnter = function(object)
			object:_continueWalk()
			return { object }
		end,
		onLeave = function(_) end
	},
	{
		name = "WalkOutro",
		onEnter = function(p)
			return { p }
		end,
		onLeave = function(_) end
	},
	{
		name = "Death",
		onEnter = function(object)
			object.sounds.MumbleLoop:Stop()

			object.sounds.Dead:Play()
			object.animations.Death:Play()
			object:Delay(1.5)

			local clone2 = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.PortalVFX:Clone()
			clone2.Position = object.Model.PrimaryPart.Node.WorldCFrame.Position + Vector3.new(0, 1, 0)
			clone2.Parent = workspace.Terrain

			TimescaleUtilities.Delay(1, function()
				for _, emitter in ipairs(clone2:GetDescendants()) do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = true
					end
				end

				object:Delay(3)

				for _, part in object.Model:GetDescendants() do
					if part:IsA("BasePart") then
						TweenService2:Create(part, TweenInfo.new(4), {
							LocalTransparencyModifier = 1
						}):Play()
					end
				end

				for _, emitter in ipairs(clone2:GetDescendants()) do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end

				object:Delay(3)

				clone2:Destroy()
			end)
		end
	},
	{
		name = "NullBeam",
		onEnter = function(object, items)
			local v2 = {}

			for _, folder in items do
				if folder:IsA("Folder") then
					table.insert(v2, folder.Parent)
				else
					table.insert(v2, folder)
				end
			end

			local total = Vector3.new(0, 0, 0)

			for _, v3 in v2 do
				total += v3.PrimaryPart.Position
			end

			object:Face(total / #v2, TweenInfo.new(0.3), true)

			object.animations.NullBeam:Play()
			object.sounds["NullBeam Part1"]:Play()

			object:Delay(0.4, function()
				object.sounds["NullBeam Part2"]:Play()

				object:CameraShake(2)

				toggleEmitters(object.Model.StaffGlow.Value, true) -- inferred equivalent call

				TweenService2:Create(object.Model.StaffGlow.Value.PointLight, TweenInfo.new(0.05), {
					Brightness = 15
				}):Play()

				local v3 = object.Model.StaffBottom.Value.WorldPosition * Vector3.new(1, 0, 1) + Vector3.new(0, 1, 0) * object.Model.PrimaryPart.Node.WorldPosition.Y

				TimescaleUtilities.Delay(0.05, function()
					TweenService2:Create(
						object.Model.StaffGlow.Value.PointLight,
						TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Brightness = 0 }
					):Play()
					EffectsController.GroundSmash(CFrame.new(v3), 20)
				end)

				object._beams = {}

				for _, v4 in v2 do
					if not (v4 and v4.PrimaryPart) then
						continue
					end

					local primaryPart = v4.PrimaryPart

					if not primaryPart:FindFirstChild("RiftBeamAttachment") then
						local riftBeamAttachment = Instance.new("Attachment")
						riftBeamAttachment.Name = "RiftBeamAttachment"
						riftBeamAttachment.Parent = primaryPart
					end

					for _, child in riftWalker.StaffTrails:GetChildren() do
						local clone2 = child:Clone()
						clone2.Parent = object.Model
						clone2.Attachment0 = object.Model.StaffGlow.Value
						clone2.Attachment1 = primaryPart.RiftBeamAttachment

						table.insert(object._beams, clone2)
					end
				end

				object:Delay(0.8, function()
					for _, beam in object._beams do
						beam.Enabled = false
						beam:Destroy()
					end

					object._beams = nil
					toggleEmitters(object.Model.StaffGlow.Value, false) -- inferred equivalent call
				end)
			end)

			return { object }
		end
	},
	{
		name = "NullInvasion",
		onEnter = function(object)
			toggleEmitters(object.Model.StaffGlow.Value, true) -- inferred equivalent call

			object.animations.NullInvasion:Play()
			object.sounds["Null Invasion Part1"]:Play()

			object:Delay(1.3, function()
				object.sounds["Null Invasion Part2"]:Play()
			end)

			object:Delay(2.5, function()
				toggleEmitters(object.Model.StaffGlow.Value, false) -- inferred equivalent call
			end)

			return { object }
		end
	},
	{
		name = "NullBubbles",
		onEnter = function(object, list)
			object.sounds.BubbleAttack:Play()

			if object._bubbles then
				for _, bubble in object._bubbles do
					bubble:Destroy()
				end

				object._bubbles = nil
			end

			local total = Vector3.new(0, 0, 0)

			for _, item in list do
				total += item
			end

			object:Face(total / #list, TweenInfo.new(1), true)

			object.animations.NullBubbleStart:Play()
			object.animations.NullBubbleLoop:Play()

			object._nullBubbleMaid = Maid.new()

			object._sphere = riftWalker.Sphere:Clone()

			object._scaleValue = { progress = 0 }

			spr.target(object._scaleValue, 0.1, 2, { progress = 2 })

			TweenService2:Create(
				object._sphere.PrimaryPart.PointLight,
				TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Brightness = 10 }
			):Play()

			local total2 = 0
			object._nullBubbleMaid:Mark(RunService.Heartbeat:Connect(function(dt)
				total2 += dt
				object._sphere:PivotTo(object.Model.HandSphere.Value.WorldCFrame * CFrame.new(
					0,
					math.sin(total2 * 3) * 0.2,
					math.cos(total2 * 3) * 0.2
				))

				object._sphere:ScaleTo((math.max(object._scaleValue.progress, 0.01)))
			end))

			object._nullBubbleMaid:Mark(object._sphere)

			object._sphere.Parent = workspace.Trash

			object:Delay(1, function()
				for _, position in list do
					local clone2 = riftWalker.Trail:Clone()

					local clone3 = object.sounds.TrailLoop:Clone()
					clone3.Parent = clone2
					clone3.Volume *= 0.3
					clone3:Play()

					local v2 = {
						object.Model.HandSphere.Value.WorldPosition + Vector3.new(0, 3, 0),
						object.Model.HandSphere.Value.WorldPosition + Vector3.new(0, 12, 0),
						(object.Model.HandSphere.Value.WorldPosition + position) / 2.3 + Vector3.new(0, 5, 0) + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5)),
						(object.Model.HandSphere.Value.WorldPosition + position) / 1.4 + Vector3.new(0, 5, 0) + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5)),
						position + Vector3.new(0, 2, 0),
						position
					}

					local v3 = Bezier.new(unpack(v2))
					local total3 = 0
					local heartbeatConnection = nil
					local v4 = Random.new():NextNumber(1.3, 2.1) / 1.25
					heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
						total3 += dt * v4 * GameState.TimeScale
						local v5 = math.clamp(total3, 0, 1)

						clone2.Position = v3:Get(v5)

						if v5 >= 1 then
							clone3:Stop()

							heartbeatConnection:Disconnect()
							TimescaleUtilities.CleanUp(clone2, 2)

							local clone4 = riftWalker.nullBubble:Clone()
							clone4:PivotTo(CFrame.new(position))
							clone4:ScaleTo(0.1)

							for _, emitter in clone4:GetDescendants() do
								if emitter:IsA("ParticleEmitter") then
									emitter.LocalTransparencyModifier = 0.8
								end
							end

							local clone5 = object.sounds.BubbleExplosion:Clone()
							clone5.PlaybackSpeed = Random.new():NextNumber(0.9, 1.1)
							clone5.Parent = clone4.PrimaryPart
							clone5:Play()
							clone5.Ended:Connect(function()
								clone5:Destroy()
							end)

							local clone6 = object.sounds.BubbleLoop:Clone()
							clone6.Parent = clone4.PrimaryPart
							clone6.Volume = 0.3
							clone6:Play()

							local v6 = { progress = 0 }

							spr.target(v6, 0.3, 2, { progress = 1 })

							if not object._bubbles then
								object._bubbles = {}
							end

							table.insert(object._bubbles, clone4)

							local heartbeatConnection2 = nil
							heartbeatConnection2 = RunService.Heartbeat:Connect(function(_: number)
								clone4:ScaleTo((math.max(v6.progress, 0.01)))

								if v6.progress >= 2 then
									heartbeatConnection2:Disconnect()
								end
							end)

							clone4.Parent = workspace.Trash
						end
					end)

					clone2.Position = v3:Get(0)
					clone2.Parent = workspace.Trash
					TimescaleUtilities.Wait(Random.new():NextNumber(0.1, 0.3))
				end
			end)

			return { object }
		end,
		onLeave = function(object)
			object.animations.NullBubbleLoop:Stop(0.6)
			spr.target(object._scaleValue, 0.6, 5, { progress = 0 })

			TweenService2:Create(
				object._sphere.PrimaryPart.PointLight,
				TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Brightness = 0 }
			):Play()

			object:Delay(1, function()
				object._nullBubbleMaid:Sweep()
				object._nullBubbleMaid = nil
			end)
		end
	},
	{
		name = "DimensionalShift",
		onEnter = function(object, list)
			task.spawn(function()
				object:_playAnimation("DimensionalShift")
				object.sounds["Dimensional Shift Part1"]:Play()
			end)

			object._beamMaid = Maid.new()

			task.spawn(function()
				object:_waitForAnimation(1)

				for i = 1, #list do
					local item = list[i]
					local item2 = list[i + 1]

					if not (item and item2 and item.PrimaryPart and item2.PrimaryPart) then
						break
					end

					local position = item.PrimaryPart.Position
					local position2 = item2.PrimaryPart.Position

					local clone2 = riftWalker.DimensionalShift.BeamEffect:Clone()
					clone2.CFrame = CFrame.new(position, position2)
					clone2.Parent = workspace.Trash

					local weldConstraint = Instance.new("WeldConstraint")
					weldConstraint.Part0 = clone2
					weldConstraint.Part1 = item.PrimaryPart
					weldConstraint.Parent = clone2

					local clone3 = riftWalker.DimensionalShift.Beam:Clone()
					clone3.Start.Position = position
					clone3.End.Position = position
					clone3.Parent = workspace.Trash

					TweenService2:Create(
						clone3.End,
						TweenInfo.new(0.15, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Position = position2 }
					):Play()

					object._beamMaid:Mark(clone2)
					object._beamMaid:Mark(clone3)

					TimescaleUtilities.Wait(0.15)
				end
			end)

			object:_waitForAnimation(1)

			object._shiftMaid = Maid.new()

			object._sphere = riftWalker.Sphere:Clone()

			object._scaleValue = { progress = 0 }

			spr.target(object._scaleValue, 0.1, 2, { progress = 2 })

			TweenService2:Create(
				object._sphere.PrimaryPart.PointLight,
				TweenInfo.new(0.8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Brightness = 10 }
			):Play()

			local total = 0
			object._shiftMaid:Mark(RunService.Heartbeat:Connect(function(dt)
				total += dt
				object._sphere:PivotTo(object.Model.HandSphere.Value.WorldCFrame * CFrame.new(
					0,
					math.sin(total * 12) * 0.2,
					math.cos(total * 12) * 0.2
				))

				object._sphere:ScaleTo((math.max(object._scaleValue.progress, 0.01)))
			end))

			object._shiftMaid:Mark(object._sphere)

			object._sphere.Parent = workspace.Trash

			object:Delay(1, function()
				object.sounds["Dimensional Shift Part2"]:Play()

				object._beamMaid:Sweep()

				for i = 1, #list do
					local item = list[i]

					if not (item and item.PrimaryPart) then
						continue
					end

					local clone2 = riftWalker.DimensionalShift.BeamExplosion:Clone()
					clone2.CFrame = item.PrimaryPart.CFrame
					clone2.Parent = workspace.Trash
					EmitterManager.manualEmit(clone2)
					TimescaleUtilities.CleanUp(clone2, 3)
				end

				spr.target(object._scaleValue, 0.6, 5, { progress = 0 })

				TweenService2:Create(
					object._sphere.PrimaryPart.PointLight,
					TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()

				object:Delay(1, function()
					object._shiftMaid:Sweep()
					object._shiftMaid = nil
				end)
			end)

			return { object }
		end
	},
	{
		name = "DimensionalDischarge",
		onEnter = function(object, _)
			local dimensionalDischarge = object.animations.DimensionalDischarge
			dimensionalDischarge:Play(0.5)
			dimensionalDischarge:AdjustSpeed(dimensionalDischarge.Controller.Length / 6)

			object.sounds["Dimensional Discharge Part1"]:Play()

			toggleEmitters(object.Model.StaffGlow.Value, true) -- inferred equivalent call
			object:Delay(5, function()
				toggleEmitters(object.Model.StaffGlow.Value, false) -- inferred equivalent call
			end)

			TweenService2:Create(
				object.Model.StaffGlow.Value.PointLight,
				TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Brightness = 15 }
			):Play()

			local clone2 = riftWalker.Orbs:Clone()
			clone2.Parent = workspace.Trash
			clone2.AnimationController:LoadAnimation(clone2.Animations.Orb):Play(0)

			clone2.Root.CFrame = object.Model.PrimaryPart.Node.WorldCFrame

			TweenService2:Create(clone2.Root, TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				CFrame = object.Model.PrimaryPart.CFrame * CFrame.new(0, 8, 0)
			}):Play()

			local clone3 = riftWalker.DimensionalDischarge.BigOrb:Clone()
			clone3:ScaleTo(0.01)
			clone3.Parent = workspace.Trash

			local clone4 = riftWalker.DimensionalDischarge.Aura:Clone()
			clone4.Parent = workspace.Trash

			object:Delay(1, function()
				object.sounds["Dimensional Discharge Part2"]:Play()
			end)

			local v2 = { value = 0 }

			clone3:PivotTo(clone2.Root.CFrame)
			TimescaleUtilities.Delay(3, function()
				spr.target(v2, 0.9, 0.5, { value = 1 })

				object.sounds["Dimensional Discharge Part3"]:Play()
			end)

			object._bigOrbConnection = RunService.Heartbeat:Connect(function(_)
				clone4:PivotTo(object.Model.PrimaryPart.Node.WorldCFrame * CFrame.new(0, 0.01, 0))

				if clone2 and clone2.Parent then
					clone3:PivotTo(clone2.Offset.CFrame * CFrame.new(0, math.sin(tick() * 5) * 0.3, 0))
				end

				clone3:ScaleTo((math.max(v2.value, 0.01)))
			end)

			Shaker:Shake({ 0.8, 15, 4, 0, 12 }, 5, 1)

			TweenService2:Create(
				workspace.CurrentCamera,
				TweenInfo.new(5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ FieldOfView = 60 }
			):Play()

			object:_animateVignette({
				transparency = 0.4,
				tweenInfo = TweenInfo.new(5, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
				color = Color3.new(0.968627, 0, 1)
			})

			object:_animateCC({
				tweenInfo = TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
				data = { Brightness = 0.3, Contrast = 2 }
			})

			object:Delay(5.0001)

			object.sounds["Dimensional Discharge Boom"]:Play()

			TweenService2:Create(
				object.Model.StaffGlow.Value.PointLight,
				TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Brightness = 0 }
			):Play()

			TweenService2:Create(
				workspace.CurrentCamera,
				TweenInfo.new(5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
				{ FieldOfView = 70 }
			):Play()

			object:_animateVignette({
				transparency = 1,
				tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				color = Color3.new(0.968627, 0, 1)
			})

			object:_animateCC({
				tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				data = { Brightness = 0, Contrast = 0 }
			})

			object:_flash()
			spr.target(v2, 0.2, 4, { value = 4 })

			TimescaleUtilities.Delay(2, function()
				object._bigOrbConnection:Disconnect()
			end)
			clone2:Destroy()

			GameState.Replicator:Set("WaveGlitch", true)

			TimescaleUtilities.Delay(0.3, function()
				GameState.Replicator:Set("WaveGlitch", false)
			end)

			TimescaleUtilities.Delay(0.2, function()
				TweenService2:Create(clone3.PrimaryPart, TweenInfo.new(0.5), { Transparency = 1 }):Play()

				for _, emitter in clone3:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end

				for _, emitter in clone4:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end
			end)

			TimescaleUtilities.CleanUp(clone3, 4)
			TimescaleUtilities.CleanUp(clone4, 4)

			local clone5 = riftWalker.DimensionalDischarge.Explosion:Clone()
			clone5.Position = object.Model.PrimaryPart.Node.WorldPosition + Vector3.new(0, 0.01, 0)
			clone5.Parent = workspace.Trash

			EmitterManager.manualEmit(clone5)
			TimescaleUtilities.CleanUp(clone5, 4)

			Shaker:Shake({ 0.8, 8, 0, 5, 6 }, 0.2, 1)

			return { object }
		end
	},
	{
		name = "RageMode",
		onEnter = function(object)
			object.sounds.Rage:Play()
			local phase2Rage = object.animations.Phase2Rage
			phase2Rage:Play()

			object.sounds.MumbleLoop.Volume = 2
			object.sounds.MumbleLoop:Play()

			phase2Rage.Controller:GetMarkerReachedSignal("Slam"):Connect(function()
				object:CameraShake(1)

				TweenService2:Create(object.Model.StaffGlow.Value.PointLight, TweenInfo.new(0.08), {
					Brightness = 15
				}):Play()

				local v2 = object.Model.StaffBottom.Value.WorldPosition * Vector3.new(1, 0, 1) + Vector3.new(0, 1, 0) * object.Model.PrimaryPart.Node.WorldPosition.Y

				EffectsController.GroundSmash(CFrame.new(v2), 10)

				TimescaleUtilities.Delay(0.08, function()
					TweenService2:Create(
						object.Model.StaffGlow.Value.PointLight,
						TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Brightness = 0 }
					):Play()
				end)
			end)

			toggleEmitters(object.Model.StaffGlow.Value, true) -- inferred equivalent call

			TweenService2:Create(
				object.Model.StaffGlow.Value.PointLight,
				TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ Brightness = 5 }
			):Play()

			object:Delay(3, function()
				toggleEmitters(object.Model.StaffGlow.Value, false) -- inferred equivalent call
			end)

			return { object }
		end
	},
	{
		name = "LordExoAttack",
		onEnter = function(object)
			object:_playAnimation("StunnedIntro")

			object.sounds.Exo:Play()
			object.sounds.Exo.PlaybackSpeed = 2

			clone.PrimaryPart.CFrame = object.Model.PrimaryPart.CFrame
			v.Intro:Play(0)
			v.Loop:Play(0)

			object.animations.StunnedLoop:Play(0)

			local clone2 = riftWalker.DimensionalDischarge.Aura:Clone()
			clone2.Parent = workspace.Trash
			clone2:PivotTo(object.Model.PrimaryPart.Node.WorldCFrame * CFrame.new(0, 0.01, 0))

			object._aura = clone2

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("ParticleEmitter") or descendant:IsA("Light") or descendant:IsA("Highlight") then
					descendant.Enabled = false
				end

				if descendant:IsA("BasePart") then
					descendant.LocalTransparencyModifier = 1
				end
			end

			v.Intro.Controller:GetMarkerReachedSignal("Start"):Wait()

			object:_flash()

			Shaker:Shake({ 2, 25, 0, 7, 4 }, 1.25, 2)

			TweenService2:Create(
				workspace.CurrentCamera,
				TweenInfo.new(6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ FieldOfView = 60 }
			):Play()

			TimescaleUtilities.Delay(2, function()
				object:_animateVignette({
					transparency = 0.3,
					tweenInfo = TweenInfo.new(6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					color = Color3.new(0, 0, 0)
				})
			end)

			object:_animateVignette({
				transparency = 0.6,
				tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				color = Color3.new(1, 0.901961, 0)
			})

			object:_animateCC({
				tweenInfo = TweenInfo.new(4, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
				data = { Brightness = 0.3, Contrast = 1 }
			})

			TweenService2:Create(object.Model.TorsoGlow.Value, TweenInfo.new(0.5), {
				Brightness = 12
			}):Play()

			local v2 = 0
			object._connectionExo = RunService.Heartbeat:Connect(function(dt)
				v2 += dt
				v2 %= 1

				object.Model.TorsoGlow.Value.Color = Color3.fromHSV(v2, 0.5, 0.5)
			end)

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("ParticleEmitter") or descendant:IsA("Light") or descendant:IsA("Highlight") then
					descendant.Enabled = true
				end

				if descendant:IsA("BasePart") then
					descendant.LocalTransparencyModifier = 0
				end
			end

			TimescaleUtilities.Delay(0.1, function()
				TweenService2:Create(
					clone.PrimaryPart,
					TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{
						CFrame = CFrame.new(
							(object.Model.PrimaryPart.CFrame * CFrame.new(3, 4, 0)).Position,
							workspace.Map.LookAt.Position
						)
					}
				):Play()
			end)

			object._aura = clone2

			object:Delay(1, function()
				local clone3 = riftWalker.Sword:Clone()

				clone3.Color = Color3.new(1, 1, 1)
				clone3.Transparency = 1

				for _, effect in clone3:GetDescendants() do
					if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
						effect.Enabled = false
					end
				end

				clone3.Parent = workspace

				local numberValue = Instance.new("NumberValue")
				numberValue.Value = 680

				local numberValue2 = Instance.new("NumberValue")
				numberValue2.Value = 1

				TweenService2:Create(
					numberValue,
					TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Value = 0 }
				):Play()

				local v3 = {
					clone.PrimaryPart.Root.Torso.WorldCFrame * CFrame.new(0, 12, 4) * CFrame.Angles(0, 3.141592653589793, 0),
					clone.PrimaryPart.Root.Torso.WorldCFrame * CFrame.new(0, 6, 8) * CFrame.Angles(0, 3.141592653589793, 0),
					clone.PrimaryPart.Root.Torso.WorldCFrame * CFrame.new(4, 0, 0) * CFrame.Angles(1.6580627893946132, 3.141592653589793, 0)
				}

				local v4 = CatRom.new(v3, 0.5, 0)
				local total = 0

				TweenService2:Create(clone3, TweenInfo.new(2), { Transparency = 0 }):Play()
				TweenService2:Create(clone3, TweenInfo.new(2), {
					Color = Color3.fromRGB(43, 36, 98)
				}):Play()

				TimescaleUtilities.Delay(2, function()
					TweenService2:Create(numberValue2, TweenInfo.new(5), { Value = 0.55 }):Play()
					TweenService2:Create(clone3, TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
						Color = Color3.new(1, 0.27451, 0.929412)
					}):Play()

					for _, effect in clone3:GetDescendants() do
						if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
							effect.Enabled = true
						end
					end
				end)

				object._sword = clone3

				object._lordExoConnection = RunService.Heartbeat:Connect(function(dt: number)
					total += dt / 2
					local value = TweenService:GetValue(
						math.clamp(total, 0, 1),
						Enum.EasingStyle.Quad,
						Enum.EasingDirection.Out
					)

					local lerped = CFrame.new(
						Random.new():NextNumber(-1, 1),
						Random.new():NextNumber(-1, 2),
						Random.new():NextNumber(-1, 1)
					):Lerp(
						CFrame.new(),
						numberValue2.Value
					)

					clone3.CFrame = v4:SolveRotCFrame(value) * CFrame.new(
						0,
						math.sin((tick())) * 0.5,
						math.cos((tick())) * 0.8
					) * CFrame.Angles(math.rad(numberValue.Value), 0, 0) * lerped
				end)
			end)

			return { object }
		end,
		onLeave = function()
			TweenService2:Create(
				workspace.CurrentCamera,
				TweenInfo.new(4, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
				{ FieldOfView = 70 }
			):Play()
		end
	},
	{
		name = "LaneSwap",
		onEnter = function(object, _, _)
			object:_playAnimation("LaneSwitch")
			return { object }
		end
	},
	{
		name = "LordExoSuccess",
		onEnter = function(object)
			object._lordExoConnection:Disconnect()
			object._connectionExo:Disconnect()
			object._sword:Destroy()
			object._aura:Destroy()

			object:_flash()

			object:_animateVignette({
				transparency = 1,
				tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				color = Color3.new(0, 0, 0)
			})

			object:_animateCC({
				tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				data = { Brightness = 0, Contrast = 0 }
			})

			v.Lost:Play()
			v.Lost.Controller:GetMarkerReachedSignal("Stop"):Wait()

			object.animations.StunnedOutro:Play()
			object.animations.StunnedLoop:Stop(0)

			TweenService2:Create(object.Model.TorsoGlow.Value, TweenInfo.new(0.5), {
				Brightness = 0
			}):Play()

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("ParticleEmitter") or descendant:IsA("Light") or descendant:IsA("Highlight") then
					descendant.Enabled = false
				end

				if descendant:IsA("BasePart") then
					descendant.LocalTransparencyModifier = 1
				end
			end

			clone:PivotTo(CFrame.new(0, 10000, 0))
		end
	},
	{
		name = "LordExoFail",
		onEnter = function(object)
			pcall(function()
				local cframe = object._sword.CFrame
				local clone2 = riftWalker.SwordMain:Clone()

				clone2.CFrame = cframe
				clone2.Parent = workspace.Trash

				TweenService2:Create(clone2, TweenInfo.new(0.75, Enum.EasingStyle.Linear), {
					CFrame = workspace.Map.LookAt.CFrame * CFrame.Angles(0, -1.5707963267948966, 0) * CFrame.Angles(-1.5707963267948966, 0, 0)
				}):Play()

				TimescaleUtilities.Delay(0.75, function()
					clone2.Transparency = 1

					for _, effect in clone2:GetDescendants() do
						if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
							effect.Enabled = false
						end
					end

					TimescaleUtilities.CleanUp(clone2, 4)
				end)
			end)

			object._lordExoConnection:Disconnect()
			object._connectionExo:Disconnect()
			object._sword:Destroy()
			object._aura:Destroy()

			object:_flash()

			object:_animateVignette({
				transparency = 1,
				tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				color = Color3.new(0, 0, 0)
			})

			object:_animateCC({
				tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				data = { Brightness = 0, Contrast = 0 }
			})

			v.Won:Play()
			v.Won.Controller:GetMarkerReachedSignal("Stop"):Wait()

			object.animations.StunnedOutro:Play()
			object.animations.StunnedLoop:Stop(0)

			TweenService2:Create(object.Model.TorsoGlow.Value, TweenInfo.new(0.5), {
				Brightness = 0
			}):Play()

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("ParticleEmitter") or descendant:IsA("Light") or descendant:IsA("Highlight") then
					descendant.Enabled = false
				end

				if descendant:IsA("BasePart") then
					descendant.LocalTransparencyModifier = 1
				end
			end

			clone:PivotTo(CFrame.new(0, 10000, 0))
		end
	}
}