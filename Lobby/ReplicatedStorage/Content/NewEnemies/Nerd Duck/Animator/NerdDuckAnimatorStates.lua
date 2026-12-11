local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local nerdDuck = ReplicatedStorage.Assets.Effects.Mob["Nerd Duck"]

local function getBone(p, cannon) -- 6 equivalent calls inferred from this helper
	for _, descendant in p.Model.RootPart:GetDescendants() do
		if descendant.Name == cannon then
			return descendant
		end
	end

	return nil
end

return {
	{
		name = "Idle",
		onEnter = function(p)
			p.animations.Idle:Play()
			return { p }
		end,
		onLeave = function(p)
			p.animations.Idle:Stop()
		end
	},
	{
		name = "Walk",
		onEnter = function(p)
			p.animations.Idle:Stop()
			p.animations.StunLoop:Stop()
			return { p }
		end
	},
	{
		name = "DuckyBlast",
		onEnter = function(object, p)
			local duckyBlast = object.Stats.Moveset.DuckyBlast

			object.animations.DuckyBlast:Play()
			object:Face(p.faceAt)

			object.sounds.BlastAttack:Play()

			local v = {
				{ time = 2.2, cannon = "DEF_CANNON_02.R", pod = 3, solo = false },
				{ time = 2.37, cannon = "DEF_CANNON_02.L", pod = 4, solo = false },
				{ time = 2.53, cannon = "DEF_CANNON_01.R", pod = 5, solo = false },
				{ time = 2.7, cannon = "DEF_CANNON_01.L", pod = 6, solo = false }
			}

			local rocketExplosions = {}
			local v2 = {}

			local cframes = {}
			local parts = {}
			local heartbeatConnection = nil

			for i = 1, #v do
				local bulletPosition = p.bulletPositions[i]

				if not bulletPosition then
					continue
				end

				local clone = nerdDuck.Blast:Clone()
				clone.Parent = workspace
				clone.Indicator.Anchored = true
				clone.Indicator.CFrame = CFrame.new(bulletPosition) * CFrame.new(0, 0.1, 0)
				EmitterManager.manualEmit(clone.Indicator)

				rocketExplosions[i] = clone.RocketExplosion
				TimescaleUtilities.CleanUp(clone, 10)
			end

			for k, v3 in v do
				if p.bulletPositions[k] then
					TimescaleUtilities.Delay(v3.time, function()
						local bone = getBone(object, v3.cannon) -- inferred equivalent call

						local clone = nerdDuck.Rocket:Clone()
						clone.Parent = workspace
						clone.CFrame = bone.WorldCFrame

						v2[clone] = {
							Start = bone.WorldPosition,
							End = p.bulletPositions[k],
							TravelTime = duckyBlast.ProjectileTime,
							ElapsedTime = 0,
							Part = clone,
							PodNumber = v3.pod,
							Solo = v3.solo,
							index = k
						}
					end)
				end
			end

			local count = 0

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				local v3 = dt * GameState.TimeScale

				for k, v4 in pairs(v2) do
					v4.ElapsedTime += v3
					local v5 = math.min(v4.ElapsedTime / v4.TravelTime, 1)
					local lastPos = v4.LastPos or v4.Start
					local lerped = v4.Start:Lerp(v4.End, v5)

					local podNumber = v4.PodNumber or 1
					local elapsedTime = v4.ElapsedTime
					local v6 = (v4.End - v4.Start).Magnitude / 4
					local v7 = math.sin(v5 * 3.141592653589793)
					local v8 = math.min(math.sin(v5 * 3.141592653589793) * 2, 1)
					local v9 = (elapsedTime + math.pow(2, podNumber)) * 8
					local v10 = v4.Solo == false and math.pow(-1, podNumber % 2) or 0
					local v11 = podNumber > 2 and 0 or 1
					local cframe = CFrame.new((math.sin(v9 * 1.75) + v10) * v8, v6 * v7 + (math.sin(v9) + v11) * v8, 0)

					local v12 = CFrame.new(lerped) * cframe
					local unit = (v12.Position - lastPos).Unit
					local cframe2 = CFrame.new(v12.Position, v12.Position + unit)

					table.insert(cframes, cframe2)
					table.insert(parts, v4.Part)
					v4.LastPos = cframe2.Position

					if v5 >= 1 then
						v2[k] = nil
						k.Transparency = 1
						TimescaleUtilities.CleanUp(k, 3)

						local v13 = rocketExplosions[v4.index]

						if v13 then
							v13.CFrame = CFrame.new(v4.End)
							EmitterManager.manualEmit(v13)
							v13.Parent = workspace
						end

						EffectsController.Explosion({
							Radius = duckyBlast.ExplosionRadius,
							Position = v4.End
						})

						count += 1
					end

					if not (count >= #p.bulletPositions) then
						continue
					end

					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
				end

				workspace:BulkMoveTo(parts, cframes)
			end)

			return { object }
		end
	},
	{
		name = "DuckyReposition",
		onEnter = function(object, p)
			local bone = getBone(object, "DEF_FINGERS_B_01.R") -- inferred equivalent call
			object.sounds.RepositionIntro:Play()
			TimescaleUtilities.Delay(0.1, function()
				object.sounds.RepositionLoop:Play()
			end)

			local function createBeam(parent, position)
				local attachment = Instance.new("Attachment")
				attachment.Parent = parent
				attachment.Position = Vector3.new(0.5, 0.5, 0)
				object.lightningGoal = {
					WorldPosition = position,
					WorldAxis = Vector3.new(0, 0, 1)
				}

				local beam = LightningBolt.new(attachment, object.lightningGoal, 25)
				beam.Thickness = 0.5
				beam.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 255, 255))
				})

				beam.MaxRadius = 1
				beam.PulseSpeed = 2.8
				beam.AnimationSpeed = 5

				return {
					clean = function()
						attachment:Destroy()
						beam:DestroyDissipate(0.65)
					end,
					beam = beam
				}
			end

			local clone = nerdDuck.Reposition:Clone()
			clone.Parent = workspace

			clone.Tower1.CFrame = CFrame.new(p.tower1.PrimaryPart.Position) * CFrame.new(0, 0.1, 0)
			clone.Tower2.CFrame = CFrame.new(p.tower2.PrimaryPart.Position) * CFrame.new(0, 0.1, 0)

			object.animations.RepositionIntro:Play()
			object.animations.RepositionLoop:Play()

			object:Face(p.tower1.PrimaryPart.Position)

			local v = {}

			object:Delay(1.1, function()
				table.insert(v, createBeam(bone, p.tower1.PrimaryPart.Position))

				object:Delay(1, function()
					if p.tower2.Parent then
						table.insert(v, createBeam(p.tower1.PrimaryPart, p.tower2.PrimaryPart.Position))
					end
				end)
			end)

			object:Delay(4)

			clone.Reposition1.CFrame = CFrame.new(p.tower1.PrimaryPart.Position) * CFrame.new(0, 0.1, 0)

			clone.Reposition2.CFrame = CFrame.new(p.tower2.PrimaryPart.Position) * CFrame.new(0, 0.1, 0)

			EmitterManager.manualEmit(clone.Reposition1)
			EmitterManager.manualEmit(clone.Reposition2)

			clone.Tower1:Destroy()
			clone.Tower2:Destroy()

			TimescaleUtilities.CleanUp(clone, 3)

			object.sounds.RepositionLoop:Stop()

			if p.tower2.Parent then
				v[2].beam.Attachment1.WorldPosition = p.tower2.PrimaryPart.Position
			end

			for _, v2 in v do
				v2.clean()
			end

			object.sounds.RepositionOutro:Play()
			object.animations.RepositionOutro:Play()
			object.animations.RepositionLoop:Stop()

			return { object }
		end
	},
	{
		name = "DuckyDischarge",
		onEnter = function(data, p)
			local duckyDischarge = data.Stats.Moveset.DuckyDischarge

			if p then
				data.sounds.CancelDischarge:Play()
				data.animations.StunIntro:Play()
				data.animations.StunLoop:Play()
			else
				EmitterManager.manualEmit(data.Model.ChargeVFX)
				data.sounds.Discharge:Play()
				data.animations.DuckyDischarge:Play()
				data.animations.Idle:Play()
			end

			if not p then
				TimescaleUtilities.Delay(5.93, function()
					Shaker:Shake({ 2, 30, 0.1, 1 }, 0.1, 0.5)
					local bone = getBone(data, "DEF_FINGERS_B_01.R") -- inferred equivalent call
					EffectsController.GroundSmash(CFrame.new(bone.WorldPosition), duckyDischarge.ExplosionRadius, 1.4)
				end)
			end

			return { data }
		end,
		onLeave = function(p)
			p.sounds.CancelStunLoop:Stop()
			p.sounds.CancelStunOutro:Play()
		end
	},
	{
		name = "DuckyStampede",
		onEnter = function(state)
			local scalar = state.Path:GetScalar(state.PathDistance + 2)

			local clone = nerdDuck.SummonEffect:Clone()
			clone.CFrame = CFrame.new((Vector3.new(scalar.X, state.Position.Y, scalar.Z)))
			clone.Parent = workspace

			for _, emitter in clone:GetChildren() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			state._summonEffect = clone

			state.sounds.StampedeIntro:Play()
			state.animations.StampedIntro:Play()

			state.animations.StampedIntro.Controller.Stopped:Wait()

			state.sounds.StampedeLoop:Play()
			state.animations.StampedLoop:Play()

			return { state }
		end,
		onLeave = function(state)
			state.sounds.StampedeLoop:Stop()
			state.animations.StampedLoop:Stop()
			state.animations.StampedOutro:Play()
			state.sounds.StampedeOutro:Play()

			for _, emitter in state._summonEffect:GetChildren() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			TimescaleUtilities.Delay(4, function()
				state._summonEffect:Destroy()
				state._summonEffect = nil
			end)

			return { state }
		end
	},
	{
		name = "SwitchPath",
		onEnter = function(object, p: number, _: number, data, p2: number)
			object:Face(data.endPosition, TweenInfo.new(0.6), true)

			object.animations.JumpIntro:Play()
			object.animations.JumpLoop:Play()

			object.sounds.HopIntro:Play()
			local bone = getBone(object, "TORSO_PIVOT") -- inferred equivalent call

			for _, child in bone.Trail.Top:GetChildren() do
				child.Enabled = true
			end

			local scalar = GameState.Paths[object.PathTeam][p]:GetScalar(object.PathDistance + 5, 1)
			object.Rotation = CFrame.new() * CFrame.new(object.Position, scalar).Rotation

			local v = p2 - workspace:GetServerTimeNow()
			TimescaleUtilities.Delay(math.max(v - 0.3, 0), function()
				object.sounds.HopOutro:Play()
				object.animations.JumpOutro:Play()
			end)
			local primaryPart = object.Model.PrimaryPart

			TimescaleUtilities.Delay(0.9, function()
				local rotation = CFrame.new(data.startPosition, data.endPosition).Rotation
				ItemDrop.Drop(
					data.startPosition,
					data.endPosition,
					primaryPart,
					data.dtMultiplier,
					data.gravity,
					data.velocity,
					function()
						return rotation
					end
				):andThen(function()
					local bone2 = getBone(object, "TORSO_PIVOT") -- inferred equivalent call

					for _, child in bone2.Trail.Top:GetChildren() do
						child.Enabled = false
					end

					object.animations.JumpLoop:Stop()
					Shaker:Shake({ 1.5, 10, 0, 1.5 }, 0.5, 1, {
						position = data.endPosition,
						radius = 100
					})

					local clone = nerdDuck.LandVFX:Clone()
					clone.Parent = workspace
					clone.CFrame = CFrame.new(primaryPart.Node.WorldPosition) * CFrame.new(0, 0.3, 0)
					EmitterManager.manualEmit(clone)
					TimescaleUtilities.CleanUp(clone, 3)
				end)
			end)

			return { object }
		end
	},
	{
		name = "RageMode",
		onEnter = function(p)
			p.sounds.NerdRage:Play()
			p.animations.NerdRageIntro:Play()

			return { p }
		end
	},
	{
		name = "NerdRage",
		onEnter = function(object, _)
			EmitterManager.manualEmit(object.Model.RageCharge)

			object.animations.NerdRageAttack:Play()
			object.sounds.StunAttack:Play()
			object:Delay(1.9)
			local bone = getBone(object, "DEF_FINGERS_B_02.L") -- inferred equivalent call
			local clone = nerdDuck.TowerHit:Clone()
			clone.Parent = workspace
			clone.CFrame = CFrame.new(bone.WorldPosition) * CFrame.new(0, 0.1, 0)
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 3)

			return { object }
		end
	},
	{
		name = "Death",
		onEnter = function(object)
			object.sounds.Death:Play()
			object.animations.Death:Play()
			object:Delay(1.5)
		end
	}
}