local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local function toVector3(position) -- 1 equivalent call inferred from this helper
	return (Vector3.new(position.x, position.y, position.z))
end

local function flatDisc(parent, name, material, color, p)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Cylinder
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = material
	part.Color = color
	part.Size = Vector3.new(p, 1, 1)
	part.Orientation = Vector3.new(0, 0, 90)
	part.Parent = parent
	return part
end

local function ball(parent, name, color) -- 2 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Ball
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = Vector3.new(1, 1, 1)
	part.Parent = parent
	return part
end

local function block(parent, name, color, p) -- 1 equivalent call inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = p or Enum.Material.Slate
	part.Color = color
	part.Size = Vector3.new(1, 1, 1)
	part.Parent = parent
	return part
end

local function ring(parent, name, color, sonicBoom)
	if sonicBoom then
		local clone = sonicBoom:Clone()

		for _, descendant in clone:GetDescendants() do
			if descendant:IsA("ParticleEmitter") or descendant:IsA("Decal") then
				descendant:Destroy()
			end
		end

		clone.Name = name
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
		clone.CastShadow = false
		clone.Material = Enum.Material.Neon
		clone.Color = color
		clone.Transparency = 1
		clone.Parent = parent
		return { part = clone, isMesh = true }
	else
		local neon = Enum.Material.Neon
		local part = Instance.new("Part")
		part.Name = name
		part.Shape = Enum.PartType.Cylinder
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = neon
		part.Color = color
		part.Size = Vector3.new(0.15, 1, 1)
		part.Orientation = Vector3.new(0, 0, 90)
		part.Parent = parent

		part.Transparency = 1
		return { part = part, isMesh = false }
	end
end

local function updateRing(warnRing, position, p, transparency)
	local v = math.clamp(p * 0.08, 0.6, 1.5)
	local part = warnRing.part

	if warnRing.isMesh then
		part.Size = Vector3.new(p, p, v)
		part.CFrame = CFrame.new(position) * CFrame.Angles(1.5707963267948966, 0, 0)
		part.Transparency = transparency
	else
		part.Size = Vector3.new(v, p, p)
		part.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, 1.5707963267948966)
		part.Transparency = math.max(transparency, 0.7)
	end
end

local function updateShockwave(shockRing, flashPosition, p, p2, transparency)
	local v = math.clamp(p2 * 0.05, 0.3, 0.8)
	local part = shockRing.part

	if shockRing.isMesh then
		part.Size = Vector3.new(p2, p2, v)
		part.CFrame = CFrame.lookAt(flashPosition, p)
		part.Transparency = transparency
	else
		part.Size = Vector3.new(v, p2, p2)
		part.CFrame = CFrame.new(flashPosition) * CFrame.Angles(0, 0, 1.5707963267948966)
		part.Transparency = math.max(transparency, 0.7)
	end
end

local function scaleNumberSequence(size, p)
	local numberSequenceKeypoints = {}

	for _, keypoint in size.Keypoints do
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * p, keypoint.Envelope)
		)
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local function randomizeSpin(clone)
	if clone.Rotation.Min == 0 and clone.Rotation.Max == 0 then
		clone.Rotation = NumberRange.new(-180, 180)
	end

	if clone.RotSpeed.Min == 0 and clone.RotSpeed.Max == 0 then
		clone.RotSpeed = NumberRange.new(-40, 40)
	end
end

return function(p, callback, parent)
	local data = p.data or {}
	local positions = data.positions or { data.position }
	local fuse = data.fuse or 0

	local v = {}

	for k, position in positions do
		if k > 20 then
			break
		end

		if position then
			table.insert(v, toVector3(position)) -- inferred equivalent call
		end
	end

	if #v == 0 then
		return function() end
	end

	local v2 = {}

	local success, towerReplicator = pcall(require, ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)

	if success then
		pcall(towerReplicator.getTowers)
	end

	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local effects = assets and assets:FindFirstChild("Effects")
	local mob = effects and effects:FindFirstChild("Mob")
	local sonicBoom = mob and mob:FindFirstChild("SonicBoom")

	if not (sonicBoom and sonicBoom:IsA("MeshPart")) then
		sonicBoom = nil
	end

	local v3 = {}

	for k, v4 in v do
		local v5 = {
			position = v4,
			groundPosition = v4,
			flashPosition = v4 + Vector3.new(0, 1.5, 0),
			seed = math.floor(v4.X * 73 + v4.Z * 131) + k * 997
		}

		local adornee = v2[k]

		if adornee then
			local fuseHighlight = Instance.new("Highlight")
			fuseHighlight.Name = "FuseHighlight"
			fuseHighlight.FillColor = Color3.fromRGB(255, 70, 30)
			fuseHighlight.OutlineColor = Color3.fromRGB(255, 220, 120)
			fuseHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			fuseHighlight.Adornee = adornee
			fuseHighlight.Parent = parent
			v5.highlight = fuseHighlight
		end

		v5.warnRing = ring(parent, "WarnRing", Color3.fromRGB(255, 90, 40), sonicBoom)

		local fuseBadge = Instance.new("BillboardGui")
		fuseBadge.Name = "FuseBadge"
		fuseBadge.Adornee = v5.warnRing.part
		fuseBadge.AlwaysOnTop = true
		fuseBadge.Size = UDim2.fromScale(2.2, 2.2)
		fuseBadge.StudsOffset = Vector3.new(0, 6, 0)
		fuseBadge.Parent = parent

		local circle = Instance.new("Frame")
		circle.Name = "Circle"
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.fromScale(0.5, 0.5)
		circle.Size = UDim2.fromScale(1, 1)
		circle.BackgroundColor3 = Color3.fromRGB(220, 60, 30)
		circle.BorderSizePixel = 0
		circle.Parent = fuseBadge

		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = circle

		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color = Color3.new(1, 1, 1)
		uiStroke.Thickness = 2
		uiStroke.Parent = circle

		local mark = Instance.new("TextLabel")
		mark.Name = "Mark"
		mark.BackgroundTransparency = 1
		mark.Size = UDim2.fromScale(1, 1)
		mark.Text = "!"
		mark.TextColor3 = Color3.new(1, 1, 1)
		mark.TextScaled = true
		mark.Font = Enum.Font.GothamBlack
		mark.Parent = circle

		v5.fuseBadge = { billboard = fuseBadge, circle = circle, stroke = uiStroke, label = mark }

		local v6 = ball(parent, "Flash", Color3.fromRGB(255, 230, 120)) -- inferred equivalent call
		v6.Size = Vector3.new(0.1, 0.1, 0.1)
		v6.Transparency = 1
		v5.flash = v6

		local pointLight = Instance.new("PointLight")
		pointLight.Color = Color3.fromRGB(255, 150, 60)
		pointLight.Range = 30
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Parent = v6
		v5.light = pointLight

		v5.shockRing = ring(parent, "Shockwave", Color3.fromRGB(255, 250, 220), sonicBoom)

		local smoothPlastic = Enum.Material.SmoothPlastic
		local color = Color3.fromRGB(8, 6, 5)
		local scorch = Instance.new("Part")
		scorch.Name = "Scorch"
		scorch.Shape = Enum.PartType.Cylinder
		scorch.Anchored = true
		scorch.CanCollide = false
		scorch.CanTouch = false
		scorch.CanQuery = false
		scorch.CastShadow = false
		scorch.Material = smoothPlastic
		scorch.Color = color
		scorch.Size = Vector3.new(0.06, 1, 1)
		scorch.Orientation = Vector3.new(0, 0, 90)
		scorch.Parent = parent

		scorch.Transparency = 1
		v5.scorch = scorch

		local embers = {}

		for i = 1, 12 do
			local random = Random.new(v5.seed + 900 + i)
			local number = random:NextNumber(0, 6.283185307179586)
			local v7 = random:NextNumber(0.7, 1.05) * 7.15
			local part = ball(parent, "Ember", Color3.fromRGB(255, 120, 40)) -- inferred equivalent call
			part.Size = Vector3.new(1, 1, 1) * random:NextNumber(0.3, 0.6)
			part.Transparency = 1
			part.CFrame = CFrame.new(v4 + Vector3.new(math.cos(number) * v7, 0.15, math.sin(number) * v7))

			table.insert(embers, {
				part = part,
				flickerRate = random:NextNumber(5, 12),
				flickerPhase = random:NextNumber(0, 6.283185307179586)
			})
		end

		v5.embers = embers

		v3[k] = v5
	end

	local success2, result = pcall(function()
		return ReplicatedStorage.Assets.Effects.Particles.ExplosionTrail.Center.Smoke2
	end)

	if not (success2 and result and result:IsA("ParticleEmitter")) then
		result = nil
	end

	local success3, result2 = pcall(function()
		local bigExplosion = ReplicatedStorage.Assets.Effects.SingleEmit.BigExplosion
		local smoke1 = bigExplosion:FindFirstChild("Smoke1", true) or bigExplosion:FindFirstChild("Smoke2", true)

		if smoke1 and smoke1:IsA("ParticleEmitter") then
			return smoke1
		end

		return nil
	end)
	local v4 = success3 and result2 or nil
	local v5 = nil

	local position2 = v[1]
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		local position = currentCamera.CFrame.Position
		local v6 = nil

		for _, v7 in v do
			local magnitude = (position - v7).Magnitude

			if not (not v6 or magnitude < v6) then
				continue
			end

			position2 = v7
			v6 = magnitude
		end
	end

	local success4, sounds = pcall(require, ReplicatedStorage.Shared.Data.Sounds)
	local properties = success4 and sounds.Beep and sounds.Beep.Properties

	if properties and properties.SoundId then
		pcall(function()
			local attachment = Instance.new("Attachment")
			attachment.Position = position2
			attachment.Parent = workspace.Terrain
			callback(function()
				attachment:Destroy()
			end)
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://" .. tostring(properties.SoundId)
			sound.Volume = properties.Volume or 1
			sound.SoundGroup = SoundService.Towers
			sound.Parent = attachment
			v5 = sound
		end)
	end

	local function buildDebris(p2)
		local debris = {}

		for i = 1, 7 do
			local random = Random.new(p2.seed + i)
			local number = random:NextNumber(0, 6.283185307179586)
			local number2 = random:NextNumber(6, 14)
			local number3 = random:NextNumber(14, 24)
			local number4 = random:NextNumber()
			local v6 = i <= 2
			local color

			if v6 then
				color = Color3.fromRGB(255, 80 + number4 * 30, 15 + number4 * 15)
			else
				color = Color3.fromRGB(25 + number4 * 35, 22 + number4 * 20, 18 + number4 * 12)
			end

			local v7

			if v6 then
				v7 = Enum.Material.Neon
			elseif i % 2 == 0 then
				v7 = Enum.Material.SmoothPlastic
			end

			local part = block(parent, "Debris", color, v7) -- inferred equivalent call
			part.Transparency = 1
			local v8 = Vector3.new(1, 1, 1) * random:NextNumber(0.7, 1.3)
			part.Size = v8
			table.insert(debris, {
				part = part,
				baseSize = v8,
				velocity = Vector3.new(math.cos(number) * number2, number3, math.sin(number) * number2),
				spin = Vector3.new(random:NextNumber(3, 8), random:NextNumber(3, 8), random:NextNumber(3, 8)),
				settleTime = v6 and 0.5 or 1,
				fadeTime = v6 and 0.24 or 0.4
			})
		end

		p2.debris = debris
	end

	local function buildSmoke(p2) -- 1 equivalent call inferred from this helper
		if not result then
			return
		end

		if not pcall(function()
			local attachment = Instance.new("Attachment")
			attachment.Position = p2.flashPosition
			attachment.Parent = workspace.Terrain
			callback(function()
				attachment:Destroy()
			end)

			local clone = result:Clone()
			clone.Enabled = true
			clone.Rate *= 1.6
			clone.Size = scaleNumberSequence(clone.Size, 1.4)
			randomizeSpin(clone)
			clone.Parent = attachment
			p2.smoke = clone

			if v4 then
				local clone2 = v4:Clone()
				clone2.Enabled = true
				clone2.Rate *= 1.1
				clone2.Size = scaleNumberSequence(clone2.Size, 1.9)
				randomizeSpin(clone2)
				clone2.Parent = attachment
				p2.smokeSecondary = clone2
			end
		end) then
			p2.smoke = nil
			p2.smokeSecondary = nil
		end
	end

	local function playSound(position, p2)
		local attachment = Instance.new("Attachment")
		attachment.Position = position
		attachment.Parent = workspace.Terrain
		callback(function()
			attachment:Destroy()
		end)
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. p2
		sound.SoundGroup = SoundService.Towers
		sound.Parent = attachment
		sound:Play()
		sound.Ended:Connect(function()
			attachment:Destroy()
		end)
	end

	local function triggerDetonation(p2)
		local currentCamera2 = workspace.CurrentCamera
		local position = currentCamera2 and currentCamera2.CFrame.Position

		local v6 = {}

		for k, v7 in v do
			local distance

			if position then
				distance = (position - v7).Magnitude
			else
				distance = k
			end

			table.insert(v6, { index = k, distance = distance })
		end

		table.sort(v6, function(a, b): boolean
			return a.distance < b.distance
		end)

		if not p2 then
			return
		end

		local success5, emitterManager = pcall(require, ReplicatedStorage.Shared.Modules.EmitterManager)

		for i = 1, math.min(8, #v6) do
			local v7 = v3[v6[i].index]

			if success5 then
				pcall(emitterManager.Emit, "BigExplosion", CFrame.new(v7.flashPosition), 7.8, 2.5, false, nil, {
					priority = "GameplayCritical"
				})

				pcall(emitterManager.Emit, "FireExplosion", CFrame.new(v7.flashPosition), 7.8, 1.5, false, nil, {
					priority = "GameplayCritical"
				})

				pcall(emitterManager.Emit, "GroundImpact", CFrame.new(v7.groundPosition), 6.5, nil, false, nil, {
					priority = "GameplayCritical"
				})
			end

			buildDebris(v7)
			buildSmoke(v7) -- inferred equivalent call
		end

		if v6[1] then
			local success6, shaker = pcall(require, ReplicatedStorage.Client.Modules.Shaker)

			if success6 then
				pcall(function()
					shaker:ShakePreset("Explosion", 0.6, 0.3, {
						position = v[v6[1].index],
						radius = 70
					})
				end)
			end

			pcall(playSound, v[v6[1].index], 2814354338)
			pcall(playSound, v[v6[1].index], 1452071798)
		end

		if v6[2] then
			pcall(playSound, v[v6[2].index], 2814354338)
		end
	end

	local v6 = false
	local v7 = false
	local v8 = false
	local v9 = false
	local v10 = -1

	return function(p2)
		if not v7 then
			v7 = true
			v8 = p2 <= fuse + 0.25

			v9 = p2 < fuse
		end

		local v11 = p2 - fuse
		local v12 = v11 >= 0

		if v12 and not v6 then
			v6 = true
			local success5, result3 = pcall(triggerDetonation, v8)

			if not success5 then
				warn(`Explosion live event detonation failed: {result3}`)
			end
		end

		if not v12 and v9 and v5 then
			local v13

			if fuse > 0 then
				v13 = 6.283185307179586 * (3 * p2 + 9 / (2 * fuse) * p2 * p2)
			else
				v13 = 75.39822368615503 * p2
			end

			local v14 = math.floor(v13 / 6.283185307179586)

			if v10 < v14 then
				v10 = v14
				v5.PlaybackSpeed = math.clamp(p2 / fuse, 0, 1) * 0.35 + 1
				v5:Play()
			end
		end

		local currentCamera2 = workspace.CurrentCamera
		local position

		if currentCamera2 then
			position = currentCamera2.CFrame.Position
		end

		for _, v13 in v3 do
			if v13.highlight then
				v13.highlight.Enabled = not v12
			end

			v13.fuseBadge.billboard.Enabled = not v12

			if v12 then
				v13.warnRing.part.Transparency = 1
			else
				local v14

				if fuse > 0 then
					v14 = 6.283185307179586 * (3 * p2 + 9 / (2 * fuse) * p2 * p2)
				else
					v14 = 75.39822368615503 * p2
				end

				local midpoint = (math.sin(v14) + 1) / 2
				local v15 = not (fuse > 0) and 1 or math.clamp(p2 / fuse, 0, 1)

				if v13.highlight then
					v13.highlight.FillTransparency = 0.85 - midpoint * 0.65
					v13.highlight.OutlineTransparency = 0.6 - midpoint * 0.5
				end

				local v16 = 14.3 - v15 * 3.9
				updateRing(v13.warnRing, v13.groundPosition + Vector3.new(0, 0.3, 0), v16, 0.55 - midpoint * 0.35)

				local v17 = (midpoint * 0.2 + 0.9) * 2.2
				v13.fuseBadge.billboard.Size = UDim2.fromScale(v17, v17)
				v13.fuseBadge.circle.BackgroundColor3 = Color3.fromRGB(180, 40, 20):Lerp(
					Color3.fromRGB(255, 130, 40),
					midpoint
				)
				v13.fuseBadge.stroke.Transparency = 0.6 - midpoint * 0.5
				v13.fuseBadge.label.TextTransparency = 0.3 - midpoint * 0.25
			end

			if v12 and v11 <= 0.12 then
				local v14 = math.clamp(v11 / 0.04, 0, 1)
				local v15 = math.clamp((v11 - 0.04) / 0.07999999999999999, 0, 1)

				local v16 = v14 * 4.35 + 0.2
				v13.flash.Size = Vector3.new(1, 1, 1) * v16
				v13.flash.CFrame = CFrame.new(v13.flashPosition)
				v13.flash.Transparency = v15 * 0.8 + 0.2
				v13.flash.Color = Color3.fromRGB(255, 230, 120):Lerp(Color3.fromRGB(255, 120, 40), v15)
				v13.light.Brightness = (1 - math.clamp(v11 / 0.5, 0, 1)) * 6
			else
				v13.flash.Transparency = 1
				v13.light.Brightness = 0
			end

			if v12 and v11 <= 0.3 then
				local transparency = v11 / 0.3

				local v14 = 6.5 * (0.6 + 2.4 * transparency)

				updateShockwave(
					v13.shockRing,
					v13.flashPosition,
					position or v13.flashPosition + Vector3.new(0, 0, 1),
					v14,
					transparency
				)
			else
				v13.shockRing.part.Transparency = 1
			end

			if v12 then
				local v14 = math.clamp(v11 / 0.3, 0, 1)
				local v15 = math.clamp((p2 - 3.2) / 0.5999999999999996, 0, 1)

				local v16 = v14 * 14.3
				v13.scorch.Size = Vector3.new(v13.scorch.Size.X, v16, v16)
				v13.scorch.CFrame = CFrame.new(v13.groundPosition + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, 1.5707963267948966)
				v13.scorch.Transparency = math.max(1 - v14, v15)

				local v17 = math.clamp(v11 / 2, 0, 1)
				local lerped = Color3.fromRGB(255, 120, 40):Lerp(Color3.fromRGB(90, 20, 15), v17)

				for _, ember in v13.embers do
					local midpoint = (math.sin(v11 * ember.flickerRate + ember.flickerPhase) + 1) / 2

					ember.part.Color = lerped
					ember.part.Transparency = math.max(v17, v15, (1 - midpoint) * 0.5)
				end
			else
				v13.scorch.Transparency = 1

				for _, ember in v13.embers do
					ember.part.Transparency = 1
				end
			end

			if v13.debris then
				for _, v14 in v13.debris do
					if v11 < 0 then
						v14.part.Transparency = 1
					else
						local v15 = math.clamp((v11 - v14.settleTime) / v14.fadeTime, 0, 1)

						if v15 >= 1 then
							v14.part.Transparency = 1
						else
							local v16 = v14.velocity * v11 + Vector3.new(0, -45 * v11 * v11, 0)

							local v17 = v13.flashPosition + v16

							if v17.Y < v13.groundPosition.Y + 0.3 then
								v17 = Vector3.new(v17.X, v13.groundPosition.Y + 0.3, v17.Z)
							end

							v14.part.CFrame = CFrame.new(v17) * CFrame.Angles(
								v14.spin.X * v11,
								v14.spin.Y * v11,
								v14.spin.Z * v11
							)

							v14.part.Size = v14.baseSize * (1 - v15 * 0.3)
							v14.part.Transparency = v15 * 0.9
						end
					end
				end
			end

			local enabled = v12 and v11 < 1.5

			if v13.smoke then
				v13.smoke.Enabled = enabled
			end

			if v13.smokeSecondary then
				v13.smokeSecondary.Enabled = enabled
			end
		end
	end
end