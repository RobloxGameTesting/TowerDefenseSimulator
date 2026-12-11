local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Game = SettingsController.Game
local random = Random.new()
local part = Instance.new("Part")

local cframe = CFrame.new(1000000, 1000000, 1000000)

local LaserPool = workspace:FindFirstChild("LaserPool")

if not LaserPool then
	LaserPool = Instance.new("Folder")
	LaserPool.Name = "LaserPool"
	LaserPool.Parent = workspace.CurrentCamera
end

local v = { Parts = {}, BulletEffects = {}, Attachments = {} }

local function acquirePart()
	local v2 = tbl.remove(v.Parts)

	if v2 then
		return v2
	end

	local pooledBeam = part:Clone()
	pooledBeam.Name = "PooledBeam"
	pooledBeam.Anchored = true
	pooledBeam.CanCollide = false
	pooledBeam.Locked = true
	pooledBeam.CastShadow = false
	pooledBeam.Material = Enum.Material.Neon
	pooledBeam.Parent = LaserPool
	return pooledBeam
end

local function releasePart(instance) -- 1 equivalent call inferred from this helper
	instance.Transparency = 1
	instance.Size = Vector3.new(0, 0, 0)
	instance.CFrame = cframe
	tbl.insert(v.Parts, instance)
end

local function acquireAttachment()
	local v2 = tbl.remove(v.Attachments)

	if v2 then
		return v2
	end

	local pooledLaserAttachment = Instance.new("Attachment")
	pooledLaserAttachment.Name = "PooledLaserAttachment"

	pooledLaserAttachment.Parent = workspace.Trash
	return pooledLaserAttachment
end

local function releaseAttachment(p) -- 3 equivalent calls inferred from this helper
	p.WorldCFrame = cframe
	tbl.insert(v.Attachments, p)
end

local function acquireBulletEffect(bullet: string) -- 1 equivalent call inferred from this helper
	local bulletEffect = v.BulletEffects[bullet]

	if bulletEffect and #bulletEffect > 0 then
		return tbl.remove(bulletEffect)
	end

	local child = ReplicatedStorage.Assets.Effects.Misc.Bullets:FindFirstChild(bullet)

	if not child then
		return nil
	end

	local clone = child:Clone()
	clone.Parent = LaserPool
	return clone
end

local function releaseBulletEffect(state, p: string) -- 2 equivalent calls inferred from this helper
	if state.Attachment0 then
		state.Attachment0 = nil
	end

	if state.Attachment1 then
		state.Attachment1 = nil
	end

	tbl.insert(v.BulletEffects[p], state)
end

local function ensureBulletBucket(bullet) -- 1 equivalent call inferred from this helper
	if not v.BulletEffects[bullet] then
		v.BulletEffects[bullet] = {}
	end
end

local function schedule(p: number, p2) -- 2 equivalent calls inferred from this helper
	TimescaleUtilities.Delay(p, p2)
end

local function debrisAddItemPooled(p: string, instance, p2: number, p3) -- 4 equivalent calls inferred from this helper
	local function fn()
		if p == "Part" then
			releasePart(instance) -- inferred equivalent call
		elseif p == "BulletEffect" then
			releaseBulletEffect(instance, p3) -- inferred equivalent call
		elseif p == "Attachment" then
			releaseAttachment(instance) -- inferred equivalent call
		elseif instance.Destroy then
			instance:Destroy()
		end
	end

	schedule(p2, fn) -- inferred equivalent call
end

local Laser = {}
Laser.__index = Laser

function Laser.Cast(_, state)
	if SettingsController.Game:Get("Bullet Trails") == false then
		return
	end

	if typeof(state.Color) == "BrickColor" then
		state.Color = state.Color.Color
	end

	local magnitude = (state.Start - state.Pos).Magnitude

	if state.Type == "Fade" then
		local pooledBeam = tbl.remove(v.Parts)

		if not pooledBeam then
			pooledBeam = part:Clone()
			pooledBeam.Name = "PooledBeam"
			pooledBeam.Anchored = true
			pooledBeam.CanCollide = false
			pooledBeam.Locked = true
			pooledBeam.CastShadow = false
			pooledBeam.Material = Enum.Material.Neon
			pooledBeam.Parent = LaserPool
		end

		if state.Color then
			pooledBeam.Color = state.Color
		end

		pooledBeam.Material = Enum.Material.Neon
		pooledBeam.Transparency = 0
		pooledBeam.Size = Vector3.new(state.Size, state.Size, magnitude)
		pooledBeam.CFrame = CFrame.new(state.Start, state.Pos) * CFrame.new(0, 0, -magnitude / 2)

		TweenService:Create(
			pooledBeam,
			TweenInfo.new(state.Fade, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
			{ Transparency = 1 }
		):Play()
		debrisAddItemPooled("Part", pooledBeam, state.Fade) -- inferred equivalent call
	elseif state.Type == "Bullet" then
		local fade = tonumber(state.Fade) or 0
		local v2 = (fade <= 0 or fade ~= fade or fade == Math.huge or fade == -Math.huge) and 90 or fade

		if magnitude ~= magnitude or magnitude == Math.huge or magnitude == -Math.huge then
			return
		end

		local v3 = magnitude / v2
		ensureBulletBucket(state.Bullet) -- inferred equivalent call
		local bulletEffect = acquireBulletEffect(state.Bullet) -- inferred equivalent call

		if bulletEffect then
			local pooledLaserAttachment = tbl.remove(v.Attachments)

			if not pooledLaserAttachment then
				pooledLaserAttachment = Instance.new("Attachment")
				pooledLaserAttachment.Name = "PooledLaserAttachment"

				pooledLaserAttachment.Parent = workspace.Trash
			end

			local pooledLaserAttachment2 = tbl.remove(v.Attachments)

			if not pooledLaserAttachment2 then
				pooledLaserAttachment2 = Instance.new("Attachment")
				pooledLaserAttachment2.Name = "PooledLaserAttachment"

				pooledLaserAttachment2.Parent = workspace.Trash
			end

			local flag = false

			local function cleanupBulletTrail()
				if flag then
					return
				end

				flag = true
				releaseAttachment(pooledLaserAttachment) -- inferred equivalent call
				releaseAttachment(pooledLaserAttachment2) -- inferred equivalent call
				releaseBulletEffect(bulletEffect, state.Bullet) -- inferred equivalent call
			end

			pooledLaserAttachment.WorldCFrame = CFrame.new(state.Start, state.Pos)
			pooledLaserAttachment2.WorldCFrame = CFrame.new(state.Start, state.Pos)
			local attachment

			if state.Reversed then
				attachment = pooledLaserAttachment2
			else
				attachment = pooledLaserAttachment
			end

			bulletEffect.Attachment0 = attachment
			local attachment2

			if state.Reversed then
				attachment2 = pooledLaserAttachment
			else
				attachment2 = pooledLaserAttachment2
			end

			bulletEffect.Attachment1 = attachment2

			if state.Color then
				bulletEffect.Color = ColorSequence.new(state.Color, state.Color)
			end

			TweenService:Create(
				pooledLaserAttachment2,
				TweenInfo.new(v3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
				{
					WorldCFrame = pooledLaserAttachment2.WorldCFrame * CFrame.new(0, 0, -magnitude)
				}
			):Play()
			schedule(v3, cleanupBulletTrail) -- inferred equivalent call
			task.delay(Math.min(2, v3 * 60), cleanupBulletTrail)
		end
	end
end

function Laser.Bolt(_, data)
	local v2 = data.Start

	local offset = data.Offset or 2.5
	local magnitude = (data.Start - data.Pos).Magnitude
	local floor = Math.floor(magnitude / 3 + 0.5)

	for i = 1, floor do
		local vector3 = Vector3.new(
			random:NextNumber(-offset, offset),
			random:NextNumber(-offset, offset),
			random:NextNumber(-offset, offset)
		)
		local v3

		if floor <= i then
			v3 = data.Pos
		else
			v3 = v2 + -(v2 - data.Pos).unit * 3 + vector3
		end

		local magnitude2 = (v2 - v3).Magnitude
		local pooledBeam = tbl.remove(v.Parts)

		if not pooledBeam then
			pooledBeam = part:Clone()
			pooledBeam.Name = "PooledBeam"
			pooledBeam.Anchored = true
			pooledBeam.CanCollide = false
			pooledBeam.Locked = true
			pooledBeam.CastShadow = false
			pooledBeam.Material = Enum.Material.Neon
			pooledBeam.Parent = LaserPool
		end

		if data.Color then
			pooledBeam.BrickColor = data.Color
		end

		pooledBeam.Transparency = data.Transparency
		pooledBeam.Size = Vector3.new(data.Size, data.Size, magnitude2)
		pooledBeam.CFrame = CFrame.new(v2:Lerp(v3, 0.5), v3)

		if data.ColorLerp1 then
			pooledBeam.Color = data.ColorLerp1:lerp(data.ColorLerp2, i / floor)
		end

		if data.Type == "Fade" then
			TweenService:Create(
				pooledBeam,
				TweenInfo.new(data.Fade, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
				{
					Size = data.Zero and Vector3.new(0, 0, magnitude2) or Vector3.new(data.Size, data.Size, magnitude2),
					Transparency = 1
				}
			):Play()
			debrisAddItemPooled("Part", pooledBeam, data.Fade) -- inferred equivalent call
		elseif data.Type == "Bullet" and Game:Get("Bullet Trails") then
			local v4 = data.Fade / floor
			local v5 = pooledBeam
			delay(i * v4, function()
				TweenService:Create(
					v5,
					TweenInfo.new(v4, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
					{
						Size = Vector3.new(data.Size, data.Size, 0),
						CFrame = v5.CFrame * CFrame.new(0, 0, -magnitude2 / 2),
						Transparency = 1
					}
				):Play()
				debrisAddItemPooled("Part", v5, v4) -- inferred equivalent call
			end)
		else
			debrisAddItemPooled("Part", pooledBeam, 0.1) -- inferred equivalent call
		end

		v2 = v3
	end
end

local v2 = {}

function Laser.Lightning(_, data)
	local v3 = {}
	local magnitude = (data.Start - data.End).Magnitude
	local clamped = Math.clamp(Math.floor(magnitude / 4), 3, Math.huge)
	local v4 = magnitude / clamped
	local random2 = Random.new()

	if clamped ~= clamped or clamped == Math.huge then
		return
	end

	local part2 = Instance.new("Part")
	part2.Anchored = true
	part2.Transparency = 1
	part2.CanCollide = false

	part2.Size = Vector3.new(0, 0, magnitude)
	part2.CFrame = CFrame.new(data.Start, data.End) * CFrame.new(0, 0, -magnitude / 2)
	part2.Parent = workspace.CurrentCamera

	local function fn(i) -- 2 equivalent calls inferred from this helper
		local v5 = v4 * i
		local attachment = Instance.new("Attachment")
		attachment.Name = "Node" .. i
		attachment.Position = Vector3.new(0, 0, -magnitude / 2 + v5)
		attachment.Parent = part2
		return attachment
	end

	for i = 1, data.Bursts do
		tbl.insert(v3, {})
		tbl.insert(v3[i], fn(0)) -- inferred equivalent call

		local number = random2:NextNumber(data.minWidth, data.maxWidth)
		local v5 = data.Lifetime * random2:NextNumber(0.2, 1)

		for j = 1, clamped do
			local attachment = fn(j) -- inferred equivalent call
			local beam = Instance.new("Beam")
			local color

			if data.EndColor then
				color = ColorSequence.new(data.Color:Lerp(data.EndColor, j / clamped))
			else
				color = ColorSequence.new(data.Color)
			end

			beam.Color = color

			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.TextureLength = 2
			beam.TextureSpeed = 10
			beam.Segments = 1
			beam.Brightness = data.Brightness or 1
			beam.Transparency = data.Transparency or NumberSequence.new(0, 0)
			beam.TextureMode = Enum.TextureMode.Static
			beam.FaceCamera = true
			beam.Width0 = number
			beam.Width1 = number
			beam.Attachment0 = v3[i][j]
			beam.Attachment1 = attachment
			beam.Parent = part2

			TweenService:Create(beam, TweenInfo.new(v5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0), {
				Width0 = 0,
				Width1 = 0
			}):Play()

			tbl.insert(v3[i], attachment)
		end
	end

	local v5 = tick() - 0.03
	local total = 0
	local function fn2(p: number)
		total += p
		local v6 = total / data.Lifetime

		if tick() - v5 >= 0.03 then
			for _, v7 in pairs(v3) do
				for k, v8 in pairs(v7) do
					if k > 1 and k < #v7 then
						v8.Position = Vector3.new(
							random2:NextNumber(-data.Offset, data.Offset),
							random2:NextNumber(-data.Offset, data.Offset),
							v8.Position.Z
						)
					end
				end
			end

			v5 = tick()
		end

		if v6 >= 1 then
			v2[fn2] = nil
			part2:Destroy()
		end
	end

	v2[fn2] = true
end

Scheduler.add("UpdateLasers", RunService.Heartbeat, function(p)
	for k in v2 do
		k(p)
	end
end)

return Laser