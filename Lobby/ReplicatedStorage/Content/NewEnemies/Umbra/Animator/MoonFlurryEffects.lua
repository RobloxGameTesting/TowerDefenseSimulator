local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local UmbraEffects = require(script.Parent.UmbraEffects)

local color = Color3.fromRGB(150, 90, 255)

local function backOut(p: number) -- 2 equivalent calls inferred from this helper
	return (p - 1) ^ 3 * 2.70158 + 1 + (p - 1) ^ 2 * 1.70158
end

local function scaleSequence(siz, p: number)
	local numberSequenceKeypoints = {}

	for k, keypoint in siz.Keypoints do
		numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(
			keypoint.Time,
			keypoint.Value * p,
			keypoint.Envelope * p
		)
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local function scaleOrb(data, p: number)
	data.part.Size = data.size * p

	for k, attachment in data.attachments do
		k.Position = attachment * p
	end

	for k, siz in data.sizes do
		k.Size = scaleSequence(siz, p)
	end
end

local function createLight(parent, range: number) -- 3 equivalent calls inferred from this helper
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Brightness = 0
	pointLight.Range = range
	pointLight.Shadows = false
	pointLight.Parent = parent
	return pointLight
end

local function createOrb(angle: number, spawnAt: number, launchAt: number)
	local clone = UmbraEffects.clone("MoonFlurry", "Orb")

	if not (clone and clone:IsA("BasePart")) then
		return nil
	end

	local v = {
		part = clone,
		size = clone.Size,
		attachments = {},
		sizes = {},
		angle = angle,
		spawnAt = spawnAt,
		launchAt = launchAt,
		spawned = false,
		grown = false,
		launched = false
	}

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("Attachment") then
			v.attachments[descendant] = descendant.Position
		elseif descendant:IsA("ParticleEmitter") then
			v.sizes[descendant] = descendant.Size
		end
	end

	local light = createLight(clone, 8) -- inferred equivalent call
	light.Brightness = 1.5
	scaleOrb(v, 0)

	return v
end

local function stepMoonFlurryProjectile(data)
	local v = math.min(data.elapsedTime / data.timeToDest, 1)
	local lerped = data.start:Lerp(data.goal, v)
	local v2 = math.sin(v * 3.141592653589793)
	local v3 = math.min(v2 * 2, 1)
	local v4 = (data.elapsedTime + data._podPow) * 8
	local cframe = CFrame.new((math.sin(v4 * 1.75) + data._peakOffsetX) * v3, data._height * v2 + math.sin(v4) * v3, 0)

	local v5 = CFrame.new(lerped) * cframe
	local unit = (v5.Position - data.lastCFrame.Position).Unit

	return CFrame.lookAlong(v5.Position, unit)
end

local function stepOrb(state)
	local v = math.min(state.elapsedTime / 0.25, 1)

	if not state._grown then
		scaleOrb(state._orb, backOut(v) * 0.5 + 0.5) -- inferred equivalent call
		state._grown = v >= 1
	end

	return stepMoonFlurryProjectile(state)
end

local function retireOrb(p)
	local part = p.part
	part.Transparency = 1

	for _, descendant in part:GetDescendants() do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
			descendant.Enabled = false
		elseif descendant:IsA("Light") then
			descendant:Destroy()
		end
	end

	Debris:AddItem(part, 0.6)
end

local function playImpact(endPosition: Vector3)
	local clone = UmbraEffects.clone("MoonFlurry", "Explosion")

	if not (clone and clone:IsA("BasePart")) then
		return
	end

	clone.CFrame = CFrame.new(endPosition) * CFrame.Angles(0, math.random() * 3.141592653589793 * 2, 0)
	local light = createLight(clone, 16) -- inferred equivalent call
	clone.Parent = workspace.Trash
	EmitterManager.manualEmit(clone)
	UmbraEffects.playSound("MoonFlurryOrbExplosion", clone, 0.133)

	task.delay(0.133, function()
		light.Brightness = 5
		TweenService:Create(
			light,
			TweenInfo.new(0.5 / GameState.TimeScale, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Brightness = 0, Range = 6 }
		):Play()
	end)

	TimescaleUtilities.CleanUp(clone, 5)
end

return {
	["createOrb"] = createOrb,
	scaleOrb = scaleOrb,
	retireOrb = retireOrb,
	play = function(object, list)
		local projectileData = object.Stats.Moveset["Moon Flurry"].ProjectileData
		local launchDelay = projectileData.LaunchDelay
		local launchInterval = projectileData.LaunchInterval or 0
		local count = #list

		if count == 0 then
			return
		end

		local torso = object.Model:FindFirstChild("Torso", true)
		local function getRingCFrame()
			local pivot = object.Model:GetPivot()
			local v

			if torso and torso:IsA("Bone") then
				v = torso.TransformedWorldCFrame.Position
			else
				v = UmbraEffects.getGroundPosition(object) + Vector3.new(0, 5, 0)
			end

			local v2 = pivot.LookVector * Vector3.new(1, 0, 1)
			local v3 = not (v2.Magnitude > 0.01) and Vector3.new(0, 0, 1) or v2.Unit
			return CFrame.lookAlong(v - v3 * 1.5 + Vector3.new(0, 1, 0), v3)
		end

		local attachment = Instance.new("Attachment")
		attachment.WorldCFrame = getRingCFrame()
		attachment.Parent = workspace.Terrain
		local light = createLight(attachment, 20) -- inferred equivalent call
		local v = math.max(launchDelay - 0.35 - 0.1, 0)
		local orbs = {}

		for i = 1, count do
			local v2 = not (count > 1) and 0 or (i - 1) / (count - 1)
			local orb = createOrb(
				(i - 1) / count * 3.141592653589793 * 2,
				v * v2 + 0.1,
				launchDelay + (i - 1) * launchInterval
			)

			if orb then
				orbs[i] = orb
			end
		end

		local v2 = launchDelay + (count - 1) * launchInterval
		local total = 0
		local total2 = 0
		local flag = false
		local heartbeatConnection = nil

		local function cleanUp()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end

			for _, v3 in orbs do
				if not v3.launched then
					v3.part:Destroy()
				end
			end

			attachment:Destroy()
		end
		object.Maid:Mark(cleanUp)

		local function launch(k: number, orb)
			local item = list[k]
			orb.launched = true

			CustomProjectile:ThrowProjectile(
				orb.part.Position,
				item.endPosition,
				item.travelTime,
				orb.part,
				stepOrb,
				retireOrb,
				{
					_orb = orb,
					_podPow = 2 ^ k,
					_peakOffsetX = count == 1 and 0 or (-1) ^ (k % 2),
					_height = (item.startPosition - item.endPosition).Magnitude / 4
				}
			)

			object:Delay(math.max(item.travelTime - 0.133 * GameState.TimeScale, 0), function()
				playImpact(item.endPosition)
			end)
		end

		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			local v3 = dt * GameState.TimeScale
			total += v3

			local v4 = math.clamp(total / launchDelay, 0, 1)
			local v5 = v4 * v4 * (3 - v4 * 2)
			total2 += math.rad(v4 ^ 2 * 460 + 60) * v3

			local ringCFrame = getRingCFrame()
			attachment.WorldCFrame = ringCFrame

			if flag then
				light.Brightness = (1 - math.clamp((total - launchDelay) / (v2 - launchDelay + 0.4), 0, 1)) ^ 2 * 7
			else
				light.Brightness = v5 * 3
				light.Range = v5 * 12 + 8

				if launchDelay <= total then
					flag = true
					light.Brightness = 7
					UmbraEffects.playSound("MoonFlurryShootOrbs", object.Model)
					Shaker:Shake({ 0.8, 12, 0.05 }, 0.2, 0.5)
				end
			end

			local v6 = (v5 * 0.45 + 0.55) * 4.5

			for k, v7 in orbs do
				if v7.launched then
					continue
				end

				if total >= v7.spawnAt and not v7.spawned then
					v7.spawned = true
					v7.part.Parent = workspace.Trash
					EmitterManager.manualEmit(v7.part)
				end

				if not v7.spawned then
					continue
				end

				local v8 = v7.angle + total2
				v7.part.CFrame = ringCFrame * CFrame.new(math.cos(v8) * v6, math.sin(v8) * v6, 0)

				if not v7.grown then
					local v9 = math.min((total - v7.spawnAt) / 0.3, 1)
					scaleOrb(v7, math.max(backOut(v9), 0) * 0.5) -- inferred equivalent call
					v7.grown = v9 >= 1
				end

				if total >= v7.launchAt then
					launch(k, v7)
				end
			end

			if flag then
				local v7 = total

				if v2 + 0.4 <= v7 then
					object.Maid:Unmark(cleanUp)
					cleanUp()
				end
			end
		end)
	end
}