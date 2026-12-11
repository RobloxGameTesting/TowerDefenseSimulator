local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MoonFlurryEffects = require(script.Parent.MoonFlurryEffects)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local UmbraEffects = require(script.Parent.UmbraEffects)

local color = Color3.fromRGB(255, 140, 40)
local color2 = Color3.fromRGB(255, 40, 40)
local color3 = Color3.fromRGB(52, 96, 255)
local color4 = Color3.fromRGB(150, 185, 255)

local numberRange = NumberRange.new(45, 70)
local numberRange2 = NumberRange.new(35, 60)

local v = {}

local function backOut(value: number) -- 2 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1) - 1
	return v2 ^ 3 * 2.70158 + 1 + v2 ^ 2 * 1.70158
end

local function backIn(value: number) -- 2 equivalent calls inferred from this helper
	local v2 = math.clamp(value, 0, 1)
	return v2 ^ 3 * 2.70158 - v2 ^ 2 * 1.70158
end

local function easeOut(value: number) -- 7 equivalent calls inferred from this helper
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 3
end

local function getBezierPoint(list, p: number) -- 2 equivalent calls inferred from this helper
	local v2 = 1 - p
	return list[1] * v2 ^ 3 + list[2] * 3 * v2 * v2 * p + list[3] * 3 * v2 * p * p + list[4] * p ^ 3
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

local function createSun(parent)
	local clone = UmbraEffects.clone("Nova", "TheSun")
	local basePart = clone and clone:FindFirstChildWhichIsA("BasePart", true)

	if clone and basePart then
		basePart.Parent = parent
		clone:Destroy()

		local v2 = {
			part = basePart,
			size = basePart.Size,
			attachments = {},
			sizes = {},
			rates = {},
			light = Instance.new("PointLight"),
			color = basePart.Color
		}

		for _, descendant in basePart:GetDescendants() do
			if descendant:IsA("Attachment") then
				v2.attachments[descendant] = descendant.Position
			elseif descendant:IsA("ParticleEmitter") then
				v2.sizes[descendant] = descendant.Size
				v2.rates[descendant] = descendant.Rate
			end
		end

		v2.light.Color = color
		v2.light.Brightness = 0
		v2.light.Range = 20
		v2.light.Shadows = false
		v2.light.Parent = basePart

		return v2
	end

	if clone then
		clone:Destroy()
	end

	return nil
end

local function scaleSun(sun, p: number, value: number?)
	local v2 = p > 0.01
	sun.part.Size = sun.size * (math.max)(p, 0.01)
	sun.part.Transparency = v2 and 0 or 1

	for k, attachment in sun.attachments do
		k.Position = attachment * p
	end

	for k, siz in sun.sizes do
		k.Size = scaleSequence(siz, p)
		k.Rate = not v2 and 0 or sun.rates[k] * (value or 1)
	end
end

local function flashLight(light, color5: Color3, brightness: number, range: number) -- 3 equivalent calls inferred from this helper
	light.Color = color5
	light.Brightness = brightness
	light.Range = range
end

local function createCircle(p: number, color5: Color3, backgroundTransparency: number) -- 1 equivalent call inferred from this helper
	local clone = ReplicatedStorage.Assets.Effects.Client.Circle:Clone()
	clone.Size = Vector3.new(p, 0.001, p)
	clone.SurfaceGui.Frame.BackgroundColor3 = color5
	clone.SurfaceGui.Frame.BackgroundTransparency = backgroundTransparency
	clone.SurfaceGui.Frame.UIStroke.Color = color5
	return clone
end

local function createIndicator(state, radius: number)
	local v2 = color
	local clone = ReplicatedStorage.Assets.Effects.Client.Circle:Clone()
	clone.Size = Vector3.new(0, 0.001, 0)
	clone.SurfaceGui.Frame.BackgroundColor3 = v2
	clone.SurfaceGui.Frame.BackgroundTransparency = 0.8
	clone.SurfaceGui.Frame.UIStroke.Color = v2

	clone.CFrame = CFrame.new(state.position + Vector3.new(0, 0.05, 0))
	clone.Parent = workspace.Trash
	state.maid:Mark(clone)

	local v3 = color3
	local clone2 = ReplicatedStorage.Assets.Effects.Client.Circle:Clone()
	clone2.Size = Vector3.new(0, 0.001, 0)
	clone2.SurfaceGui.Frame.BackgroundColor3 = v3
	clone2.SurfaceGui.Frame.BackgroundTransparency = 0.4
	clone2.SurfaceGui.Frame.UIStroke.Color = v3

	clone2.CFrame = CFrame.new(state.position + Vector3.new(0, 0.1, 0))
	clone2.SurfaceGui.ZOffset = 1
	clone2.SurfaceGui.Frame.UIStroke.Thickness = 4
	clone2.Parent = workspace.Trash
	state.maid:Mark(clone2)

	local attachment = Instance.new("Attachment")
	attachment.Parent = clone

	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment
	beam.Color = ColorSequence.new(color3, Color3.new(1, 1, 1))
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Width0 = radius * 0.6
	beam.Width1 = 0.8
	beam.Transparency = NumberSequence.new(1)
	beam.Parent = clone

	local superNovaIndicator = Instance.new("BillboardGui")
	superNovaIndicator.Name = "SuperNovaIndicator"
	superNovaIndicator.AlwaysOnTop = true
	superNovaIndicator.LightInfluence = 0
	superNovaIndicator.Size = UDim2.fromOffset(150, 52)
	superNovaIndicator.StudsOffsetWorldSpace = Vector3.new(0, 14, 0)
	superNovaIndicator.Adornee = clone
	superNovaIndicator.ResetOnSpawn = false
	superNovaIndicator.Parent = clone

	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.new(1, 0, 0, 36)
	textLabel.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy)
	textLabel.TextSize = 34
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Parent = superNovaIndicator
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 2
	uiStroke.Color = Color3.new(0, 0, 0)
	uiStroke.Parent = textLabel

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0, 1)
	frame.Position = UDim2.fromScale(0, 1)
	frame.Size = UDim2.new(1, 0, 0, 12)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 0.35
	frame.Parent = superNovaIndicator
	local uiCorner = Instance.new("UICorner")
	uiCorner.Parent = frame
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Thickness = 1.5
	uiStroke2.Color = Color3.new(0, 0, 0)
	uiStroke2.Parent = frame

	local frame2 = Instance.new("Frame")
	frame2.Size = UDim2.fromScale(0, 1)
	frame2.BackgroundColor3 = Color3.new(1, 1, 1)
	frame2.Parent = frame
	local uiCorner_2 = Instance.new("UICorner")
	uiCorner_2.Parent = frame2
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new(color3, color4)
	uiGradient.Parent = frame2

	return {
		ring = clone,
		ringFrame = clone.SurfaceGui.Frame,
		ringStroke = clone.SurfaceGui.Frame.UIStroke,
		fill = clone2,
		beam = beam,
		billboard = superNovaIndicator,
		timer = textLabel,
		barStroke = uiStroke2,
		barFill = frame2
	}
end

local function recolorColor(color5: Color3) -- 1 equivalent call inferred from this helper
	return UmbraEffects.recolorColor(color5, color)
end

local function recolor(color5) -- 2 equivalent calls inferred from this helper
	return UmbraEffects.recolor(color5, color)
end

local function createStreak(superNova)
	local descendants = {}
	local orb = MoonFlurryEffects.createOrb(0, 0, 0)

	if not orb then
		return nil, descendants
	end

	orb.part.Name = "SuperNovaStreak"
	orb.part.Color = recolorColor(orb.part.Color) -- inferred equivalent call

	for _, descendant in orb.part:GetDescendants() do
		if descendant:IsA("ParticleEmitter") then
			descendant.Color = recolor(descendant.Color) -- inferred equivalent call
		elseif descendant:IsA("Trail") then
			descendant.Color = recolor(descendant.Color) -- inferred equivalent call
			descendant.Enabled = false
			table.insert(descendants, descendant)
		elseif descendant:IsA("Light") then
			descendant.Color = color
		end
	end

	orb.part.Parent = superNova

	return orb, descendants
end

local function getSunCFrame(p, p2: number) -- 2 equivalent calls inferred from this helper
	local v2 = math.sin(p2 * 1.6 + p.index) * 0.6
	return CFrame.new(p.position + Vector3.new(0, 1, 0) * (v2 + 10)) * CFrame.Angles(0, p2 * 0.5 + p.index, 0)
end

local function playShockwave(position: Vector3, color5: Color3, p: number, p2: number)
	local umbraNovaExplosion = Instance.new("Part")
	umbraNovaExplosion.Name = "UmbraNovaExplosion"
	umbraNovaExplosion.Shape = Enum.PartType.Ball
	umbraNovaExplosion.Size = Vector3.new(1, 1, 1)
	umbraNovaExplosion.Position = position
	umbraNovaExplosion.Anchored = true
	umbraNovaExplosion.CanCollide = false
	umbraNovaExplosion.CanQuery = false
	umbraNovaExplosion.CanTouch = false
	umbraNovaExplosion.CastShadow = false
	umbraNovaExplosion.Material = Enum.Material.Neon
	umbraNovaExplosion.Color = color5
	umbraNovaExplosion.Transparency = 0.1
	umbraNovaExplosion.Parent = workspace.CurrentCamera

	local total = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt * math.max(GameState.TimeScale, 0.1)
		local v2 = math.clamp(total / p2, 0, 1)
		umbraNovaExplosion.Size = Vector3.new(1, 1, 1) * ((p - 1) * easeOut(v2) + 1) -- inferred equivalent call
		umbraNovaExplosion.Transparency = v2 * 0.9 + 0.1

		if v2 >= 1 then
			heartbeatConnection:Disconnect()
			umbraNovaExplosion:Destroy()
		end
	end)
end

local function playGroundWave(position: Vector3, color5: Color3, p: number, p2: number)
	local circle = createCircle(p, color5, 0.5) -- inferred equivalent call
	circle.CFrame = CFrame.new(position + Vector3.new(0, 0.15, 0))
	circle.Parent = workspace.Trash
	local frame = circle.SurfaceGui.Frame

	local total = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt * math.max(GameState.TimeScale, 0.1)
		local transparency = math.clamp(total / 0.6, 0, 1)
		local v2 = p + (p2 - p) * easeOut(transparency) -- inferred equivalent call
		circle.Size = Vector3.new(v2, 0.001, v2)
		frame.BackgroundTransparency = transparency * 0.5 + 0.5
		frame.UIStroke.Transparency = transparency

		if transparency >= 1 then
			heartbeatConnection:Disconnect()
			circle:Destroy()
		end
	end)
end

local function finish(p) -- 2 equivalent calls inferred from this helper
	if v[p.id] == p then
		v[p.id] = nil
	end

	p.maid:Sweep()
end

local function hideIndicator(p) -- 3 equivalent calls inferred from this helper
	if p.indicator then
		p.indicator.ring:Destroy()
		p.indicator.fill:Destroy()
	end
end

local function setState(p, state) -- 5 equivalent calls inferred from this helper
	p.state = state
	p.stateAt = p.elapsed
end

local function activate(state)
	setState(state, "active") -- inferred equivalent call
	state.indicator = createIndicator(state, state.radius)
	local sun = state.sun

	if sun then
		local attachment = Instance.new("Attachment")
		attachment.Parent = sun.part
		state.indicator.beam.Attachment1 = attachment
		flashLight(sun.light, color, 6, 30) -- inferred equivalent call
	end

	if state.index == 1 then
		playShockwave(state.position + Vector3.new(0, 10, 0), Color3.fromRGB(255, 220, 140), 22, 0.35)
		playGroundWave(state.position, color, state.radius, state.radius * 6)
		playGroundWave(state.position, color2, 2, state.radius * 3.5)

		if state.sun then
			flashLight(state.sun.light, color, 10, 45) -- inferred equivalent call
		end

		Shaker:Shake({ 6, 12, 0, 1.2 }, 0.02, 1)
	else
		playGroundWave(state.position, color, state.radius * 0.5, state.radius * 3)
		Shaker:Shake({ 3, 12, 0, 0.8 }, 0.05, 0.6)
	end
end

local function stepStreaks(state, total: number)
	for _, streak in state.streaks do
		if streak.arrived then
			continue
		end

		local v2 = (total - streak.launchAt) / streak.flightTime

		if v2 < 0 then
			continue
		end

		if not streak.launched then
			streak.launched = true
			MoonFlurryEffects.scaleOrb(streak.orb, 0.75)

			for _, trail in streak.trails do
				trail.Enabled = true
			end
		end

		local part = streak.orb.part
		part.Position = getBezierPoint(streak.points, math.min(v2, 1) ^ 1.4) -- inferred equivalent call

		if not (v2 >= 1) then
			continue
		end

		streak.arrived = true
		MoonFlurryEffects.retireOrb({ part = streak.orb.part })
		state.arrived += 1

		if state.sun then
			flashLight(state.sun.light, color, 3, 18) -- inferred equivalent call
		end

		Shaker:Shake({ 0.6, 18, 0, 0.25 }, 0.02, 0.2)
	end
end

local function stepIndicator(state, data, total: number, now: number)
	local indicator = state.indicator

	if not indicator then
		return
	end

	local v2 = total - state.activeAt
	local v3 = math.max(data.detonationTime - v2, 0)
	local v4 = v3 <= 10
	local v5 = os.clock() - state.lastDrainAt < 0.35
	state.shownProgress += (state.progress - state.shownProgress) * 0.25

	local v6 = backOut(v2 / 0.4) -- inferred equivalent call
	local v7 = data.radius * 2 * v6
	indicator.ring.Size = Vector3.new(v7, 0.001, v7)
	local v8 = v7 * state.shownProgress
	indicator.fill.Size = Vector3.new(v8, 0.001, v8)
	indicator.fill.SurfaceGui.Enabled = state.shownProgress > 0.01

	local v9 = not v4 and 3 or (10 - v3) * 0.5 + 4
	state.pulsePhase += math.min(now - state.pulseAt, 0.1) * v9
	state.pulseAt = now
	local v10 = math.sin(state.pulsePhase) * 0.5 + 0.5
	local v11

	if v5 then
		v11 = color3
	elseif v4 then
		v11 = color:Lerp(color2, v10)
	else
		v11 = color
	end

	indicator.ringFrame.BackgroundColor3 = v11
	indicator.ringStroke.Color = v11
	indicator.ringFrame.BackgroundTransparency = v5 and 0.6 or v10 * 0.1 + 0.75
	indicator.ringStroke.Thickness = not v5 and 8 or v10 * 6 + 10

	local v12 = not v5 and 1 or v10 * 0.3 + 0.25
	indicator.beam.Transparency = NumberSequence.new(v12, (math.min(v12 + 0.4, 1)))

	local lastSecond = math.ceil(v3)

	if lastSecond ~= state.lastSecond then
		state.lastSecond = lastSecond
		state.tickAt = now

		if v4 and lastSecond > 0 then
			playGroundWave(state.position, color2, state.radius * 4, state.radius * 0.5)
			Shaker:Shake({
				state.buildup * 2.2 + 0.4,
				16,
				0,
				0.3
			}, 0.02, 0.25)
		end
	end

	local v13 = 1 - easeOut((now - state.tickAt) / 0.25) -- inferred equivalent call

	indicator.timer.Text = tostring(lastSecond)
	indicator.timer.TextColor3 = Color3.new(1, 1, 1):Lerp(color2, not v4 and 0 or v10)
	indicator.timer.TextSize = v13 * 10 * (v4 and 1.5 or 1) + 34

	local barStroke = indicator.barStroke
	local color5

	if v5 then
		color5 = color3
	else
		color5 = Color3.new(0, 0, 0)
	end

	barStroke.Color = color5
	indicator.barStroke.Thickness = not v5 and 1.5 or v10 * 1.5 + 2
	indicator.barFill.Size = UDim2.fromScale(state.shownProgress, 1)
end

local function stepSun(state, total: number, now: number)
	local sun = state.sun

	if not sun then
		return
	end

	local v2 = total - state.stateAt
	local sunCFrame = getSunCFrame(state, now) -- inferred equivalent call
	local v3 = os.clock() - state.lastDrainAt < 0.35
	local v4 = 1 - state.shownProgress * 0.55
	local v5 = 2
	local v6 = 20
	local v7 = 0
	local v8 = 0

	if state.state == "forming" then
		state.scale = state.arrived * 0.7 / math.max(#state.streaks, 1)
	elseif state.state == "active" then
		local v9

		if state.index == 1 then
			v9 = (1 - easeOut(v2 / 0.6)) * 0.3999999999999999 + 1 -- inferred equivalent call
		else
			v9 = backOut(v2 / 0.5) * 0.30000000000000004 + 0.7 -- inferred equivalent call
		end

		local buildup = math.clamp(1 - (state.detonateAt - total) / 10, 0, 1) ^ 2
		state.buildup = buildup
		state.scale = v9 * v4 * (buildup * 0.3 + 1)
		v8 = buildup * 0.9 + (v3 and 0.3 or 0)
		v7 = buildup * 0.8
		v5 = (v3 and 4 or 2) + buildup * 8
		v6 = buildup * 25 + 20
	elseif state.state == "defused" then
		state.scale = v4 * (1 - backIn(v2 / 0.45)) -- inferred equivalent call
		v5 = 0
	elseif state.state == "detonated" then
		state.scale = 0
		v5 = 0
	elseif state.state == "fading" then
		state.scale = v4 * (1 - easeOut(v2 / 0.5)) -- inferred equivalent call
		v5 = 0
	end

	if v8 > 0 then
		sunCFrame *= CFrame.new((math.random() - 0.5) * v8, (math.random() - 0.5) * v8, (math.random() - 0.5) * v8)
	end

	sun.part.CFrame = sunCFrame
	sun.part.Color = sun.color:Lerp(color2, v7)
	local v9 = state.state ~= "active" and 1 or (v4 * 0.6 + 0.4) * (state.buildup * 1.5 + 1)

	scaleSun(sun, state.scale, v9)

	local light = sun.light
	light.Brightness += (v5 - light.Brightness) * 0.12
	light.Range += (v6 - light.Range) * 0.08
	local v10

	if v3 then
		v10 = color3
	else
		v10 = color:Lerp(color2, v7)
	end

	light.Color = light.Color:Lerp(v10, 0.15)
end

local function playExplosionEffect(state)
	local clone = UmbraEffects.clone("Nova", "SuperNovaExplosion")

	if clone and clone:IsA("Model") then
		clone:PivotTo(CFrame.new(state.position + Vector3.new(0, 10, 0)))
		clone:ScaleTo(state.radius)
		clone.Parent = workspace.Trash
		state.explosion = clone
		EmitterManager.manualEmit(clone)
		UmbraEffects.playSound("SuperNovaOrbExplosion", clone, 1.2)
		task.delay(8, function()
			clone:Destroy()
		end)
	elseif clone then
		clone:Destroy()
	end
end

local function cancelExplosionEffect(p) -- 2 equivalent calls inferred from this helper
	if p.explosion then
		p.explosion:Destroy()
		p.explosion = nil
	end
end

local function createCharge(data, object, data2)
	local head = data.Model:FindFirstChild("Head", true)
	local function getChargePosition() -- 1 equivalent call inferred from this helper
		local v2

		if head and head:IsA("Bone") then
			v2 = head.WorldPosition
		elseif head and head:IsA("BasePart") then
			v2 = head.Position
		else
			v2 = data.Model:GetPivot().Position + Vector3.new(0, 4, 0)
		end

		return v2 + Vector3.new(0, 5, 0)
	end

	local superNovaCharge = Instance.new("Folder")
	superNovaCharge.Name = "SuperNovaCharge"
	superNovaCharge.Parent = workspace.Trash
	object:Mark(superNovaCharge)

	local sun = createSun(superNovaCharge)

	if not sun then
		return function(): boolean
			return true
		end
	end

	scaleSun(sun, 0)

	local nova = data2.novas[1]
	local v2 = nova and nova.position + Vector3.new(0, 10, 0)
	local v3 = nil
	local v4 = UmbraEffects.addOrbTrails(sun.part, 1.4, color)

	return function(p: number, p2: number): boolean
		if not sun.part.Parent then
			return true
		end

		local cframe = CFrame.Angles(0, p2 * 3, 0)

		if p < data2.releaseTime then
			local v5 = easeOut(p / data2.releaseTime) -- inferred equivalent call
			local part = sun.part
			part.CFrame = CFrame.new(getChargePosition()) * cframe -- inferred equivalent call
			scaleSun(sun, v5 * 0.6 * (math.sin(p2 * 14) * 0.04 + 1))
			sun.light.Brightness = v5 * 4
			sun.light.Range = v5 * 14 + 8
			return false
		elseif v2 then
			if not v3 then
				local position = sun.part.Position
				local v5 = (v2 - position) * Vector3.new(1, 0, 1)
				v3 = {
					position,
					position - (not (v5.Magnitude > 0.01) and Vector3.new(0, 0, 1) or v5.Unit) * 10 + Vector3.new(0, 34, 0),
					v2 + Vector3.new(0, 55, 0),
					v2
				}

				for _, v6 in v4 do
					v6.Enabled = true
				end

				Shaker:Shake({ 1.5, 16, 0, 0.4 }, 0.02, 0.3)
			end

			local v5 = math.clamp((p - data2.releaseTime) / math.max(data2.launchTime, 0.01), 0, 1)
			local v6 = v5 ^ 2.8
			local part = sun.part
			part.CFrame = CFrame.new(getBezierPoint(v3, v6)) * CFrame.Angles(v6 * 14, p2 * 3, 0) -- inferred equivalent call
			scaleSun(sun, easeOut(v5) * 0.4 + 0.6) -- inferred equivalent call
			sun.light.Brightness = v6 * 4 + 4

			if v5 >= 1 then
				superNovaCharge:Destroy()
				return true
			end

			return false
		else
			local v5 = (p - data2.releaseTime) / 0.15
			scaleSun(sun, (1 - backIn(v5)) * 0.6) -- inferred equivalent call

			if v5 >= 1 then
				superNovaCharge:Destroy()
				return true
			end

			return false
		end
	end
end

local SuperNovaEffects = {}

function SuperNovaEffects.play(data, data2)
	local v2 = Maid.new()
	data.Maid:Mark(v2)
	UmbraEffects.playSound("SuperNovaIntro", data.Model)

	local superNova = Instance.new("Folder")
	superNova.Name = "SuperNova"
	superNova.Parent = workspace.Trash
	v2:Mark(superNova)

	local v3 = {}

	for k, nova in data2.novas do
		local v4 = {
			id = nova.id,
			index = k,
			position = nova.position,
			radius = data2.radius,
			activeAt = nova.activeAt,
			detonateAt = nova.activeAt + data2.detonationTime,
			explosion = nil,
			buildup = 0,
			formAt = 0,
			elapsed = 0,
			sun = nil,
			indicator = nil,
			streaks = 0,
			arrived = 0,
			state = "waiting",
			stateAt = 0,
			scale = 0,
			progress = 0,
			shownProgress = 0,
			lastDrainAt = -1e999,
			lastSecond = -1,
			pulsePhase = 0,
			pulseAt = 0,
			tickAt = -1e999,
			maid = 0
		}
		local formAt

		if k == 1 then
			formAt = nova.activeAt
		else
			formAt = nova.activeAt - data2.formTime
		end

		v4.formAt = formAt

		v4.streaks = {}

		v4.pulseAt = os.clock()

		v4.maid = Maid.new()

		v2:Mark(v4.maid)
		v[v4.id] = v4
		v4.maid:Mark(function()
			if v[v4.id] == v4 then
				v[v4.id] = nil
			end
		end)

		v4.maid:Mark(data.Replicator:GetStateChangedSignal(v4.id):Connect(function(progress)
			if typeof(progress) == "number" then
				if v4.progress < progress then
					v4.lastDrainAt = os.clock()
				end

				v4.progress = progress
			elseif v4.state == "active" or v4.state == "detonated" then
				task.delay(0.5, function()
					local v5 = v4.state == "active" or v4.state == "detonated"

					if v[v4.id] == v4 and v5 then
						hideIndicator(v4) -- inferred equivalent call
						cancelExplosionEffect(v4) -- inferred equivalent call
						setState(v4, "fading") -- inferred equivalent call
					end
				end)
			end
		end))

		table.insert(v3, v4)
	end

	local charge = createCharge(data, v2, data2)
	local v4 = false
	local total = 0

	v2:Mark(RunService.Heartbeat:Connect(function(dt)
		total += dt * GameState.TimeScale
		local now = os.clock()

		if not v4 then
			v4 = charge(total, now)
		end

		local v5 = false

		for _, v6 in v3 do
			if v[v6.id] ~= v6 then
				continue
			end

			v5 = true
			v6.elapsed = total

			if v6.state == "waiting" and total >= v6.formAt then
				v6.sun = createSun(superNova)

				if v6.sun then
					v6.maid:Mark(v6.sun.part)
					local v7 = UmbraEffects.playSound("SuperNovaOrbLoop", v6.sun.part)
					v6.maid:Mark(function()
						UmbraEffects.stopSound(v7)
					end)
					scaleSun(v6.sun, 0)
					local part = v6.sun.part
					part.CFrame = getSunCFrame(v6, now) -- inferred equivalent call
				end

				if v6.index > 1 then
					local v7 = v6.position + Vector3.new(0, 10, 0)

					for i = 1, 6 do
						local v8 = math.random() * 3.141592653589793 * 2
						local vector3 = Vector3.new(math.cos(v8), 0, (math.sin(v8)))
						local v9 = vector3:Cross(Vector3.new(0, 1, 0)) * 25 * (math.random() < 0.5 and -1 or 1)
						local v10 = numberRange.Min + math.random() * (numberRange.Max - numberRange.Min)
						local v11 = numberRange2.Min + math.random() * (numberRange2.Max - numberRange2.Min)
						local v12 = v7 + vector3 * v10 + Vector3.new(0, 1, 0) * v11
						local streak, trails = createStreak(superNova)

						if not streak then
							continue
						end

						v6.maid:Mark(streak.part)
						table.insert(v6.streaks, {
							orb = streak,
							trails = trails,
							launched = false,
							points = {
								v12,
								v12 + v9 + Vector3.new(0, 1, 0) * v11 * 0.2,
								v7 + vector3 * v10 * 0.25 + v9 * 0.4 + Vector3.new(0, 1, 0) * v11 * 0.5,
								v7
							},
							launchAt = v6.formAt + data2.formTime * 0.4 * (i - 1) / 6,
							flightTime = data2.formTime * 0.6,
							arrived = false
						})
					end

					setState(v6, "forming") -- inferred equivalent call
				else
					activate(v6)
				end
			end

			if v6.state == "forming" then
				stepStreaks(v6, total)

				if total >= v6.activeAt then
					activate(v6)
				end
			end

			if v6.state == "active" then
				stepIndicator(v6, data2, total, now)

				if not v6.explosion and total >= v6.detonateAt - 1.2 and v6.progress < 1 then
					playExplosionEffect(v6)
				end

				if total >= v6.detonateAt + 0.1 and v6.progress < 1 then
					hideIndicator(v6) -- inferred equivalent call
					setState(v6, "detonated") -- inferred equivalent call
				end
			end

			stepSun(v6, total, now)

			local v7 = total - v6.stateAt

			if v6.state == "defused" and v7 >= 0.45 or v6.state == "fading" and v7 >= 0.5 then
				finish(v6) -- inferred equivalent call
			end
		end

		if v4 and not v5 then
			v2:Sweep()
			data.Maid:Unmark(v2)
		end
	end))
end

function SuperNovaEffects.defuse(p: string)
	local v2 = v[p]

	if not v2 then
		return
	end

	hideIndicator(v2) -- inferred equivalent call
	cancelExplosionEffect(v2) -- inferred equivalent call
	setState(v2, "defused") -- inferred equivalent call
	playGroundWave(v2.position, color3, v2.radius * 2, v2.radius * 5)
	playShockwave(v2.position + Vector3.new(0, 10, 0), color3, 14, 0.4)
	Shaker:Shake({ 1.5, 12, 0, 0.5 }, 0.05, 0.4)
end

function SuperNovaEffects.explode(p: string?)
	Shaker:Shake({ 6, 14, 0, 1.6 }, 0.03, 1.4)
	local v2 = p and v[p]

	if v2 then
		task.delay(0.1, function()
			if v[v2.id] == v2 then
				finish(v2) -- inferred equivalent call
			end
		end)
	end
end

return SuperNovaEffects