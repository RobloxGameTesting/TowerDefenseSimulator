local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MoonFlurryEffects = require(script.Parent.MoonFlurryEffects)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local UmbraEffects = require(script.Parent.UmbraEffects)

local color = Color3.fromRGB(150, 70, 255)

local v = { 15, 60, 105, 150, 195, 240, 285, 330 }
local color2 = Color3.fromRGB(206, 150, 255)
local color3 = Color3.fromRGB(244, 226, 255)

local function backIn(value: number) -- 1 equivalent call inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 ^ 3 * 2.70158 - v2 ^ 2 * 1.70158
end

local function easeOut(value: number) -- 5 equivalent calls inferred from this helper
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 3
end

local function getRandomPointAcrossParts(list, random)
	local total = 0

	for _, item in list do
		total += item.Size.X * item.Size.Z
	end

	if total <= 0 then
		return nil
	end

	local number = random:NextNumber(0, total)

	for _, item in list do
		number -= item.Size.X * item.Size.Z

		if number <= 0 then
			return item.CFrame * Vector3.new(
				random:NextNumber(-item.Size.X / 2, item.Size.X / 2),
				item.Size.Y / 2,
				random:NextNumber(-item.Size.Z / 2, item.Size.Z / 2)
			)
		end
	end

	return list[#list].Position
end

local function getSpreadPoints(p, p2: number, p3: number)
	local random = Random.new()
	local spreadPoints = {}

	for _ = 1, p2 do
		local v2 = nil
		local v3 = -1

		for _ = 1, 6 do
			local randomPointAcrossParts = getRandomPointAcrossParts(p, random)

			if not randomPointAcrossParts then
				return spreadPoints
			end

			local minMagnitude = 1e999

			for _, spreadPoint in spreadPoints do
				minMagnitude = math.min(minMagnitude, (spreadPoint - randomPointAcrossParts).Magnitude)
			end

			if p3 <= minMagnitude then
				v2 = randomPointAcrossParts
				break
			end

			if not (v3 < minMagnitude) then
				continue
			end

			v3 = minMagnitude
			v2 = randomPointAcrossParts
		end

		table.insert(spreadPoints, v2)
	end

	return spreadPoints
end

local function getZoneCenter(items)
	local total = Vector3.new(0, 0, 0)
	local total2 = 0

	for _, item in items do
		local v2 = item.Size.X * item.Size.Z
		total += item.Position * v2
		total2 += v2
	end

	if total2 > 0 then
		return total / total2
	end

	return nil
end

local function getEclipsePosition(p, zoneCenter: Vector3) -- 1 equivalent call inferred from this helper
	local v2 = Vector3.new(0, 0, 0)
	local model = p.Parent and p.Parent:FindFirstAncestorWhichIsA("Model")

	if model then
		local v3 = (zoneCenter - model:GetPivot().Position) * Vector3.new(1, 0, 1)

		if v3.Magnitude > 0 then
			v2 = v3.Unit * 16
		end
	end

	return zoneCenter + v2 + Vector3.new(0, 46, 0)
end

local function getBezierPoint(list, p: number) -- 2 equivalent calls inferred from this helper
	local v2 = 1 - p
	return list[1] * v2 ^ 3 + list[2] * 3 * v2 * v2 * p + list[3] * 3 * v2 * p * p + list[4] * p ^ 3
end

local function getRandomDirection(random, p: number) -- 2 equivalent calls inferred from this helper
	local vector3 = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(p, 1), random:NextNumber(-1, 1))

	if vector3.Magnitude > 0 then
		return vector3.Unit
	end

	return Vector3.new(0, 1, 0)
end

local function placeOrb(orb, bezierPoint: Vector3, vector3: Vector3?) -- 2 equivalent calls inferred from this helper
	local part = orb.part
	local cframe

	if vector3 and vector3.Magnitude > 0 then
		cframe = CFrame.lookAlong(bezierPoint, vector3)
	else
		cframe = CFrame.new(bezierPoint)
	end

	part.CFrame = cframe
end

local function createAnchor(name: string, position: Vector3) -- 3 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.CFrame = CFrame.new(position)
	return part
end

local function createAura()
	local clone = UmbraEffects.clone("ShotOfTheCentury", "SpaceAura")
	local result = {}

	if not (clone and clone:IsA("BasePart")) then
		return nil, result
	end

	for _, emitter in clone:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		table.insert(result, {
			emitter = emitter,
			rate = emitter.Rate,
			transparency = emitter.Transparency
		})

		emitter.Rate = 0
		emitter.Enabled = true
	end

	return clone, result
end

local function createTwinkle(eclipsePosition: Vector3)
	local anchor = createAnchor("DarkestHourTwinkle", eclipsePosition) -- inferred equivalent call
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Size = UDim2.fromScale(32, 32)
	billboardGui.LightInfluence = 0
	billboardGui.Brightness = 1.6
	billboardGui.MaxDistance = 1e999
	billboardGui.Parent = anchor

	local function image(image2: string, imageColor: Color3, zIndex: number)
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.Position = UDim2.fromScale(0.5, 0.5)
		imageLabel.Size = UDim2.fromScale(0, 0)
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = image2
		imageLabel.ImageColor3 = imageColor
		imageLabel.ImageTransparency = 1
		imageLabel.ZIndex = zIndex
		imageLabel.Parent = billboardGui
		return imageLabel
	end

	local sparkles = {}

	for k in v do
		local v2 = if k % 2 == 0 then color2 else color3
		sparkles[k] = image("rbxassetid://115411021659526", v2, 3)
	end

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxassetid://115411021659526"
	particleEmitter.Color = ColorSequence.new(color3, color2)
	particleEmitter.LightEmission = 1
	particleEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2.4),
		NumberSequenceKeypoint.new(0.4, 1.6),
		NumberSequenceKeypoint.new(1, 0)
	})

	particleEmitter.Transparency = NumberSequence.new(0, 1)
	particleEmitter.Lifetime = NumberRange.new(0.7, 1.4)
	particleEmitter.Speed = NumberRange.new(14, 32)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Drag = 4
	particleEmitter.Rotation = NumberRange.new(0, 360)
	particleEmitter.RotSpeed = NumberRange.new(-220, 220)
	particleEmitter.Rate = 0
	particleEmitter.Parent = anchor

	return {
		anchor = anchor,
		glow = image("rbxassetid://100527775569539", Color3.new(1, 1, 1), 1),
		ting = image("rbxassetid://115411021659526", Color3.new(1, 1, 1), 4),
		sparkles = sparkles,
		particles = particleEmitter
	}
end

local function stepTwinkle(twinkle, value: number)
	local v2

	if value > 0 then
		v2 = value < 1
	else
		v2 = false
	end

	local v3 = math.sin(math.clamp(value, 0, 1) * 3.141592653589793)

	twinkle.ting.Size = UDim2.fromScale(v3 / 2, v3 / 2)
	twinkle.ting.Rotation = value * 120
	twinkle.ting.ImageTransparency = not v2 and 1 or value * 0.3

	twinkle.glow.Size = UDim2.fromScale(v3 * 0.5, v3 * 0.5)
	twinkle.glow.ImageTransparency = not v2 and 1 or value * 0.3 + 0.7
	local v4 = (easeOut(value) * 10.4 + 0.6) / 32 -- inferred equivalent call

	local v5 = v3 ^ 0.6 * 3.5 / 32

	for k, sparkle in twinkle.sparkles do
		local v6 = math.rad(v[k])
		sparkle.Position = UDim2.fromScale(math.cos(v6) * v4 + 0.5, 0.5 - math.sin(v6) * v4)
		sparkle.Size = UDim2.fromScale(v5, v5)
		sparkle.Rotation = value * (k % 2 == 0 and 180 or -180)
		sparkle.ImageTransparency = not v2 and 1 or value * 0.4
	end
end

local function createTint() -- 1 equivalent call inferred from this helper
	local umbraDarkestHour = Instance.new("ColorCorrectionEffect")
	umbraDarkestHour.Name = "UmbraDarkestHour"
	umbraDarkestHour.Archivable = false
	umbraDarkestHour.Parent = Lighting
	return umbraDarkestHour
end

local function playExplosion(position: Vector3, p: number)
	local clone = UmbraEffects.clone("DarkestHour", "Explosion")

	if not clone then
		return
	end

	if clone:IsA("Model") and p ~= 1 then
		clone:ScaleTo(p)
	end

	clone:PivotTo(CFrame.new(position) * CFrame.Angles(0, math.random() * 3.141592653589793 * 2, 0))
	clone.Parent = workspace.Trash
	EmitterManager.manualEmit(clone)
	TimescaleUtilities.CleanUp(clone, 5)
end

local function getHandPosition(p)
	local model = p.Model

	if not (model and model.Parent) then
		return nil
	end

	local v2 = nil

	for _, childName in { "Left Arm", "Right Arm" } do
		local bone = model:FindFirstChild(childName, true)

		if not (bone and bone:IsA("Bone")) then
			continue
		end

		local transformedWorldCFrame = bone.TransformedWorldCFrame
		local v3 = transformedWorldCFrame.Position - transformedWorldCFrame.UpVector * 2 * model:GetScale()

		if not v2 or v3.Y > v2.Y then
			v2 = v3
		end
	end

	return v2
end

local function stepFlight(state, total: number): boolean
	local orb = state.orb
	local v2 = (total - state.launchAt) / (state.landAt - state.launchAt)

	if orb then
		local v3 = easeOut((total - state.launchAt) / 0.2) -- inferred equivalent call
		local v4 = easeOut((total - state.landAt + 0.12) / 0.12) -- inferred equivalent call
		MoonFlurryEffects.scaleOrb(orb, state.scale * v3 * (1 - v4))

		if v2 >= 0 then
			local bezierPoint = getBezierPoint(state.points, math.min(v2, 1)) -- inferred equivalent call
			placeOrb(orb, bezierPoint, bezierPoint - orb.part.Position) -- inferred equivalent call
		end
	end

	if not (v2 >= 1) then
		return false
	end

	state.done = true

	if orb then
		MoonFlurryEffects.retireOrb(orb)
	end

	return true
end

return {
	play = function(p, p2, p3, p4: number, p5: number, data, callback, callback2)
		local zoneCenter = getZoneCenter(p3)

		if not zoneCenter then
			TimescaleUtilities.Delay(p4, callback2)
			return
		end

		local v2 = Maid.new()
		local random = Random.new()
		local eclipsePosition = getEclipsePosition(p2, zoneCenter) -- inferred equivalent call
		local anchor = createAnchor("DarkestHourMoonLight", eclipsePosition) -- inferred equivalent call
		local pointLight = Instance.new("PointLight")
		pointLight.Color = color
		pointLight.Range = 60
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Parent = anchor
		anchor.Parent = workspace.Trash
		v2:Mark(anchor)

		local aura, v3 = createAura()

		if aura then
			aura.CFrame = CFrame.new(eclipsePosition)
			aura.Parent = workspace.Trash
			v2:Mark(aura)
		end

		local twinkle = createTwinkle(eclipsePosition)
		twinkle.anchor.Parent = workspace.Trash
		v2:Mark(twinkle.anchor)
		local v4 = nil

		local orb = MoonFlurryEffects.createOrb(0, 0, 0)
		local v5 = nil
		local v6 = nil
		local v7 = false

		if orb then
			v2:Mark(orb.part)
		end

		local tint = createTint() -- inferred equivalent call
		v2:Mark(tint)

		local function createFlightOrb(position: Vector3) -- 2 equivalent calls inferred from this helper
			local orb2 = MoonFlurryEffects.createOrb(0, 0, 0)

			if orb2 then
				orb2.part.CFrame = CFrame.new(position)

				orb2.part.Parent = workspace.Trash
				v2:Mark(orb2.part)
			end

			return orb2
		end

		local v8 = {}
		local count = 0
		local v9 = {}

		for _, target in getSpreadPoints(p3, p5, 6) do
			table.insert(v8, {
				orb = nil,
				points = {},
				launchAt = 0,
				landAt = 0,
				scale = 1.4,
				done = false,
				target = target,
				explosionScale = 1.5 + random:NextNumber(0, 0.4)
			})
		end

		local spreadPoints = getSpreadPoints(p3, 4, 10)
		local v10 = {}
		local function addFlash(vector3: Vector3, brightness: number, range: number, total: number)
			local anchor2 = createAnchor("DarkestHourFlash", vector3 + Vector3.new(0, 2, 0)) -- inferred equivalent call
			local pointLight2 = Instance.new("PointLight")
			pointLight2.Color = color
			pointLight2.Range = range
			pointLight2.Brightness = 0
			pointLight2.Shadows = false
			pointLight2.Parent = anchor2
			anchor2.Parent = workspace.Trash
			v2:Mark(anchor2)
			table.insert(v10, { light = pointLight2, startsAt = total, brightness = brightness })
		end

		local total = 0
		local v11 = nil
		local v12 = nil
		local v13 = nil
		local v14 = p4 + 0.9 + 0.6
		local flag = false
		local function finish() -- 2 equivalent calls inferred from this helper
			if flag then
				return
			end

			flag = true
			v2:Sweep()
		end

		local function impact()
			if v13 then
				return
			end

			v13 = total
			callback2()
			UmbraEffects.playSound("DarkestHourMapDestruction", zoneCenter)

			for _, spreadPoint in spreadPoints do
				playExplosion(spreadPoint, 2.4)
				addFlash(spreadPoint, 10, 28, total)
			end

			addFlash(zoneCenter, 8, 50, total)
		end

		local function slam()
			v12 = total
			Shaker:Shake({ 1.2, 20, 0, 0.6 }, 0.1, 0.6)
			playExplosion(eclipsePosition, 3.5)
			addFlash(eclipsePosition, 8, 60, total)

			local v15 = #v8

			for k, v16 in v8 do
				local launchAt = total

				if k > 1 then
					launchAt += 0.9 * (k - 1 + random:NextNumber(-0.3, 0.3)) / math.max(v15 - 1, 1)
				end

				local landAt = launchAt + 0.6
				v14 = math.max(v14, landAt)
				local randomDirection = getRandomDirection(random, 0.15) -- inferred equivalent call
				local vector3 = Vector3.new(random:NextNumber(-14, 14), 0, random:NextNumber(-14, 14))
				v16.orb = createFlightOrb(eclipsePosition) -- inferred equivalent call
				v16.launchAt = launchAt
				v16.landAt = landAt
				v16.points = {
					eclipsePosition,
					eclipsePosition + randomDirection * random:NextNumber(18, 30),
					v16.target + vector3 + Vector3.new(0, 1, 0) * random:NextNumber(22, 38),
					v16.target
				}
			end
		end

		v2:Mark(RunService.Heartbeat:Connect(function(dt)
			total += dt * GameState.TimeScale

			if callback() then
				if not v11 then
					if data and data.IsPlaying and data.Length > 0 and data.TimePosition > 0 then
						v11 = total - data.TimePosition
					elseif not data or total >= 1 then
						v11 = total
					end
				end

				local v15 = not v11 and 0 or total - v11
				local v16 = p.stateManager == nil or p.stateManager:getState() == "Darkest Hour"

				if not v12 then
					if v15 >= 2.4 then
						slam()
					else
						local v17 = total

						if p4 - 0.6 <= v17 then
							slam()
						end
					end
				end

				while count < 14 and not v12 and v16 do
					local v17 = count * 1.15 / 13 + 1
					local handPosition = getHandPosition(p)

					if v15 < v17 or not handPosition then
						break
					end

					count += 1

					local v18 = eclipsePosition + Vector3.new(
						random:NextNumber(-2, 2),
						random:NextNumber(-2, 2),
						random:NextNumber(-2, 2)
					)

					local v19 = v18 - handPosition
					local v20 = {
						orb = createFlightOrb(handPosition), -- inferred equivalent call
						points = 0,
						launchAt = 0,
						landAt = 0,
						scale = 0.8,
						done = false
					}

					local v21 = handPosition + getRandomDirection(random, 0.3) * random:NextNumber(8, 16) -- inferred equivalent call

					local v22 = v18 - v19.Unit * random:NextNumber(10, 18)
					local v23 = random
					local vector3 = Vector3.new(v23:NextNumber(-1, 1), v23:NextNumber(-1, 1), v23:NextNumber(-1, 1))

					v20.points = {
						handPosition,
						v21,
						v22 + (not (vector3.Magnitude > 0) and Vector3.new(0, 1, 0) or vector3.Unit) * random:NextNumber(6, 14),
						v18
					}

					v20.launchAt = total
					v20.landAt = total + 0.55
					table.insert(v9, v20)
				end

				local v17 = math.clamp((v15 - 0.3) / 0.9, 0, 1)
				local v18 = easeOut((v15 - 1) / 1.4) -- inferred equivalent call
				local v19 = not v12 and -1 or total - v12
				local v20 = not (v19 >= 0) and 0 or math.exp(-v19 * 4)
				local v21 = math.clamp((total - v14) / 0.6, 0, 1)
				local v22 = backIn(v21) -- inferred equivalent call
				local v23 = math.max(v22, 0)
				local v24 = math.sin(total * 6) * 0.5 + 0.5
				local v25 = easeOut(v17) -- inferred equivalent call

				if orb and not v7 then
					if not v6 and v15 >= 0.3 then
						local v26 = getHandPosition(p) or p.Model and p.Model:GetPivot().Position or eclipsePosition

						local vector = eclipsePosition - v26
						local cross = vector:Cross(Vector3.new(0, 1, 0))
						local v27 = (not (cross.Magnitude > 0) and Vector3.new(1, 0, 0) or cross.Unit) * (random:NextNumber() < 0.5 and -1 or 1) * vector.Magnitude * 0.35

						v5 = v26
						v6 = {
							v26,
							v26 + Vector3.new(0, 1, 0) * vector.Magnitude * 0.45 + v27,
							eclipsePosition - vector * 0.15 + Vector3.new(0, 10, 0) + v27 * 0.5,
							eclipsePosition
						}
						orb.part.CFrame = CFrame.new(v26)

						orb.part.Parent = workspace.Trash
					end

					if v6 and v5 then
						local v26 = (v25 * 0.45 + 0.25 + v18 * 0.3) * 4.5 * (v20 * 0.3 + 1 + v24 * 0.04) * math.max(1 - v22, 0)
						MoonFlurryEffects.scaleOrb(orb, v26)

						if v17 < 1 then
							local bezierPoint = getBezierPoint(v6, 1 - (1 - v17) ^ 2) -- inferred equivalent call
							placeOrb(orb, bezierPoint, bezierPoint - orb.part.Position) -- inferred equivalent call
						else
							orb.part.CFrame = CFrame.new(eclipsePosition) * CFrame.Angles(0.3, total * 0.6, 0)
						end

						if v21 >= 1 then
							v7 = true
							MoonFlurryEffects.retireOrb(orb)
						end
					end
				end

				if not v4 and v21 >= 0.7 then
					v4 = total
					twinkle.particles:Emit(24)
					addFlash(eclipsePosition, 6, 40, total)
				end

				if v4 then
					stepTwinkle(twinkle, (total - v4) / 0.8)
				end

				if aura then
					local v26 = v18 * (1 - v23)

					for _, v27 in v3 do
						v27.emitter.Rate = v27.rate * v26 * (v20 + 1)
					end

					UmbraEffects.fadeEmitters(v3, 1 - math.max(v26, v20))
				end

				pointLight.Brightness = v25 * ((v12 and 1 or v18 * 0.5) * 2 + 1.5 + v20 * 6) * (1 - v23)

				local v26 = math.max(v25 * 0.4, v18) * (1 - math.clamp((total - v14) / 1.6, 0, 1))
				local v27 = not v13 and 0 or math.exp(-(total - v13) * 5)
				tint.Brightness = v26 * -0.12 + v27 * 0.3 + v20 * 0.08
				tint.Contrast = v26 * 0.15
				tint.Saturation = v26 * -0.3
				tint.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(205, 185, 255), v26)

				for _, v28 in v9 do
					if v28.done or not stepFlight(v28, total) then
						continue
					end

					addFlash(eclipsePosition, 2, 30, total)
				end

				if v12 then
					for _, v28 in v8 do
						if v28.done or not stepFlight(v28, total) then
							continue
						end

						playExplosion(v28.target, v28.explosionScale)
						UmbraEffects.playSound("DarkestHourProjectileHit", v28.target)
						addFlash(v28.target, 6, 18, total)
						Shaker:Shake({ 0.8, 22, 0, 0.35 }, 0.05, 0.3)
						impact()
					end
				end

				if not v13 and #v8 == 0 and p4 <= total then
					impact()
				end

				for _, v28 in v10 do
					local v29 = math.clamp((total - v28.startsAt) / 0.5, 0, 1)
					v28.light.Brightness = v28.brightness * (1 - v29) ^ 2
				end

				if v12 then
					local v28 = total

					if v14 + 2.62 <= v28 then
						finish() -- inferred equivalent call
					end
				end
			else
				finish() -- inferred equivalent call
			end
		end))

		return finish
	end
}