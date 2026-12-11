local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local VoidCaster = ReplicatedStorage.Assets.Effects.Mob.VoidCaster
local VoidReaver = ReplicatedStorage.Assets.Effects.Mob.VoidReaver

local cframe = CFrame.new(0, 0.1, 0)

local random = Random.new()

local function randomInRange(interval: NumberRange) -- 4 equivalent calls inferred from this helper
	return random:NextNumber(interval.Min, interval.Max)
end

local VoidCasterEffects = {}

function VoidCasterEffects.summonPortal(p, cframe2: CFrame, p2: number)
	local clone = VoidReaver.Portal:Clone()

	clone:PivotTo(cframe2 * cframe)

	clone:ScaleTo(0.01)
	local v = { progress = 0.01 }

	spr.target(v, 0.5, 0.8, { progress = 1 })

	clone.Parent = workspace.Trash

	local heartbeatConnection = RunService.Heartbeat:Connect(function()
		clone:ScaleTo(v.progress)
	end)

	p.Maid:Mark(heartbeatConnection)

	TimescaleUtilities.Delay(4, function()
		heartbeatConnection:Disconnect()
	end)

	TimescaleUtilities.Delay(p2, function()
		local clone2 = VoidReaver.EyeExplosion:Clone()
		clone2:ScaleTo(5)
		clone2:PivotTo(CFrame.new(cframe2.Position) * CFrame.new(0, 2, 0))
		clone2.Parent = workspace.Trash
		EmitterManager.manualEmit(clone2)
		clone:Destroy()
	end)
end

function VoidCasterEffects.statueHandler(p, flag: boolean)
	local function getBoneKey(instance) -- 2 equivalent calls inferred from this helper
		if instance.Parent then
			return `{instance.Parent.Name}_{instance.Name}`
		end

		return instance.Name
	end

	local function turnModelIntoStatue()
		EmitterManager.toggle(p.Model, false, "ParticleEmitter")

		for _, descendant in p.Model:GetDescendants() do
			if descendant:IsA("SurfaceAppearance") then
				descendant:Destroy()
			end

			if not descendant:IsA("BasePart") then
				continue
			end

			descendant.Material = Enum.Material.Slate
			descendant.Color = Color3.fromRGB(90, 73, 97)
		end
	end

	local function createCorpse()
		local transformsByBoneKey = {}

		for _, descendant in p.Model:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false
				descendant.Anchored = true
			elseif descendant:IsA("Bone") then
				local boneKey = getBoneKey(descendant) -- inferred equivalent call
				transformsByBoneKey[boneKey] = descendant.Transform
			end
		end

		local clone = p.Model:Clone()
		clone.Name = p.Model.Name .. "_Corpse"
		clone.Parent = workspace.Trash

		local highlight = clone:FindFirstChild("Highlight")

		if highlight then
			highlight:Destroy()
		end

		if flag then
			TimescaleUtilities.CleanUp(clone, 60)
		end

		for _, v in clone:WaitForChild("RootPart"):QueryDescendants("Bone") do
			local v2 = transformsByBoneKey[getBoneKey(v)] -- inferred equivalent call

			if v2 then
				v.CFrame *= v2
			end
		end
	end

	return turnModelIntoStatue, createCorpse
end

function VoidCasterEffects.reviveBeams(data, data2)
	local v = {}
	local v2 = true

	local function getWorldPosition(value)
		if not value then
			return data.Position
		end

		if value:IsA("Attachment") then
			return value.WorldPosition
		end

		if value:IsA("BasePart") then
			return value.Position
		end

		if value:IsA("Model") then
			return value:GetPivot().Position
		end

		local attachment = value:FindFirstChildWhichIsA("Attachment", true)

		if attachment then
			return attachment.WorldPosition
		end

		local basePart = value:FindFirstChildWhichIsA("BasePart", true)

		return if basePart then basePart.Position else data.Position
	end

	local function getSideVector(worldPosition: Vector3, endPosition: Vector3) -- 1 equivalent call inferred from this helper
		local cross = (endPosition - worldPosition):Cross(Vector3.new(0, 1, 0))

		if cross.Magnitude <= 0.001 then
			return Vector3.new(1, 0, 0)
		end

		return cross.Unit
	end

	local function setTrailEnabled(folder, enabled: boolean)
		for _, trail in folder:GetDescendants() do
			if trail:IsA("Trail") then
				trail.Enabled = enabled
			end
		end
	end

	local function getPositionForBeam()
		local worldPosition = getWorldPosition(data.Model.ReviveStaff.Value)
		local lerped = worldPosition:Lerp(data2.endPosition, 0.5)
		local sideVector = getSideVector(worldPosition, data2.endPosition) -- inferred equivalent call

		return {
			worldPosition,
			worldPosition:Lerp(lerped, 0.5) + Vector3.new(0, 1, 0) * random:NextNumber(-12, 12) + sideVector * random:NextNumber(-13, 13),
			lerped + Vector3.new(0, 1, 0) * random:NextNumber(-12, 12) + sideVector * random:NextNumber(-12, 12),
			lerped:Lerp(data2.endPosition, 0.75) + Vector3.new(0, 1, 0) * random:NextNumber(-12, 12) + sideVector * random:NextNumber(-12, 12),
			data2.endPosition
		}
	end

	data._revivingMaid:Mark(function()
		v2 = false

		for _, v3 in v do
			setTrailEnabled(v3.trail, false)
			TimescaleUtilities.CleanUp(v3.trail, 3)
		end
	end)

	task.spawn(function()
		local v3 = math.max((data.Stats.ReviveChargeTime or data2.beamCount) - data2.introTime, 0.1) / data2.beamCount

		for i = 1, data2.beamCount do
			if not v2 then
				break
			end

			local clone = VoidCaster.Trail:Clone()
			v[i] = {
				trail = clone,
				positions = getPositionForBeam(),
				t = 0,
				randomTime = random:NextNumber(0.5, 1.25)
			}

			v[i].bez = Bezier.new(unpack(v[i].positions))

			clone.Position = v[i].positions[1]
			clone.Parent = workspace.Trash

			TimescaleUtilities.Wait(v3)
		end
	end)

	data._revivingMaid:Mark(RunService.Heartbeat:Connect(function(dt)
		for i = 1, #v do
			local v3 = v[i]

			if not v3 then
				continue
			end

			v3.t += dt / v3.randomTime * GameState.TimeScale

			if v3.t > 1 then
				v3.t = 0
				v3.positions = getPositionForBeam()
				v3.bez = Bezier.new(unpack(v3.positions))

				for _, trail in v3.trail:GetDescendants() do
					if not trail:IsA("Trail") then
						continue
					end

					trail.Enabled = false
					local v4 = trail
					task.delay(0.01, function()
						if v2 and v3.trail.Parent then
							v4.Enabled = true
						end
					end)
				end
			end

			v3.trail.Position = v3.bez:Get(v3.t, 1)
		end
	end))
end

function VoidCasterEffects.deathEnergyOrbs(p, data)
	local v = {}
	local v2 = ServerTicks.getTime() + data.duration

	local function shouldSpawnEnergyOrbs(): boolean -- 2 equivalent calls inferred from this helper
		return ServerTicks.getTime() < v2
	end

	local function shouldStopEnergyOrbConnection(): boolean -- 1 equivalent call inferred from this helper
		return not shouldSpawnEnergyOrbs() and #v == 0 -- inferred equivalent call
	end

	local function getDeathEnergyOrbPath()
		local position = p.Model:GetPivot().Position
		local worldPosition = p.Model.ReviveStaff.Value.WorldPosition
		local vector3 = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1))

		local v3 = vector3.Magnitude <= 0.001 and Vector3.new(0, 1, 0) or vector3
		local v4 = position + v3.Unit * randomInRange(data.radius) -- inferred equivalent call
		local lerped = v4:Lerp(worldPosition, 0.5)
		local cframe2 = CFrame.lookAlong(lerped, v3)
		local v5 = randomInRange(data.controlOffset) -- inferred equivalent call
		return { v4, (cframe2 * CFrame.new(v5, randomInRange(data.controlOffset), 0)).Position, worldPosition } -- inferred equivalent call
	end

	local function destroyEnergyOrb(p2) -- 1 equivalent call inferred from this helper
		p2.trail.Position = p2.bez:Get(1, 1)
		EmitterManager.toggle(p2.trail, false)
		Debris:AddItem(p2.trail, 1)
	end

	local function spawnEnergyOrb()
		local clone = VoidCaster.DeathTrail:Clone()
		local deathEnergyOrbPath = getDeathEnergyOrbPath()

		clone.Position = deathEnergyOrbPath[1]
		clone.Parent = workspace.Trash

		local v3 = {
			trail = clone,
			t = 0,
			travelTime = randomInRange(data.travelTime), -- inferred equivalent call
			bez = Bezier.new(unpack(deathEnergyOrbPath))
		}
		table.insert(v, v3)
	end

	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		for i = #v, 1, -1 do
			local v3 = v[i]
			v3.t += dt / v3.travelTime * GameState.TimeScale

			if v3.t >= 1 then
				destroyEnergyOrb(v3) -- inferred equivalent call
				table.remove(v, i)
			else
				v3.trail.Position = v3.bez:Get(v3.t, 1)
			end
		end

		if shouldStopEnergyOrbConnection() and heartbeatConnection then -- inferred equivalent call
			heartbeatConnection:Disconnect()
		end
	end)

	task.spawn(function()
		while shouldSpawnEnergyOrbs() do -- inferred equivalent call
			spawnEnergyOrb()
			TimescaleUtilities.Wait(randomInRange(data.interval))
		end
	end)
end

return VoidCasterEffects