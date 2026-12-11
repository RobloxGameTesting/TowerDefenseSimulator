local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)

local v = {
	changingPhases = 100702141596079,
	moonCorrect = 101469786062464,
	alert = 76419331678813,
	completed = 134979648507262
}

local v2 = {
	glow = "rbxassetid://100527775569539",
	sunburst = "rbxassetid://106234180108460",
	sparkle = "rbxassetid://115411021659526"
}

local color = Color3.fromRGB(206, 150, 255)
local color2 = Color3.fromRGB(244, 226, 255)
local color3 = Color3.fromRGB(255, 214, 64)
local color4 = Color3.fromRGB(80, 255, 120)
local color5 = Color3.fromRGB(105, 112, 140)

local v3 = { 15, 60, 105, 150, 195, 240, 285, 330 }

local function clamp01(value: number) -- 20 equivalent calls inferred from this helper
	return (math.clamp(value, 0, 1))
end

local function lerp(p: number, p2: number, p3: number)
	return p + (p2 - p) * p3
end

local function approach(p: number, p2: number, p3: number, p4: number) -- 3 equivalent calls inferred from this helper
	return p + (p2 - p) * math.min(p4 * p3, 1)
end

local function easeOutQuad(value: number) -- 9 equivalent calls inferred from this helper
	local v4 = clamp01(value) -- inferred equivalent call
	return 1 - (1 - v4) * (1 - v4)
end

local function easeOutCubic(value: number) -- 5 equivalent calls inferred from this helper
	return 1 - (1 - clamp01(value)) ^ 3 -- inferred equivalent call
end

local function easeInCubic(value: number) -- 3 equivalent calls inferred from this helper
	local v4 = clamp01(value) -- inferred equivalent call
	return v4 * v4 * v4
end

local function easeInOutSine(value: number) -- 3 equivalent calls inferred from this helper
	return (1 - math.cos(clamp01(value) * 3.141592653589793)) / 2 -- inferred equivalent call
end

local function easeInBack(value: number) -- 2 equivalent calls inferred from this helper
	local v4 = clamp01(value) -- inferred equivalent call
	return v4 * 2.70158 * v4 * v4 - v4 * 1.70158 * v4
end

local function spring(p: number, p2: number, p3: number)
	if p <= 0 then
		return 0
	end

	local v4 = p3 * p2
	local v5 = p2 * math.sqrt(1 - p3 * p3)
	local v6 = math.cos(v5 * p) + v4 / v5 * math.sin(v5 * p)

	return 1 - math.exp(-v4 * p) * v6
end

local function bezier(home: Vector3, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p: number) -- 1 equivalent call inferred from this helper
	local v4 = 1 - p
	return home * (v4 * v4 * v4) + vector3 * (v4 * 3 * v4 * p) + vector3_2 * (v4 * 3 * p * p) + vector3_3 * (p * p * p)
end

local function wrapPhase(p: number) -- 1 equivalent call inferred from this helper
	return (p - 1) % 5 + 1
end

local function phaseAt(value, k: number) -- 2 equivalent calls inferred from this helper
	if type(value) == "string" then
		return (tonumber((string.sub(value, k, k))))
	end

	return nil
end

local function studs(p: number) -- 5 equivalent calls inferred from this helper
	local v4 = p / 30
	return UDim2.fromScale(v4, v4)
end

local function newFxState() -- 4 equivalent calls inferred from this helper
	return {
		glow = 0,
		glowSize = 4,
		burst = 0,
		burstSize = 0,
		burstSpin = 0,
		sparkle = 0,
		sparkleRadius = 5,
		sparkleSize = 1.2,
		ting = 0,
		tingSize = 4,
		light = 0,
		lightColor = color
	}
end

local function addLight(fxState, light: number, color6: Color3) -- 5 equivalent calls inferred from this helper
	if fxState.light < light then
		fxState.light = light
		fxState.lightColor = color6
	end
end

local function addTint(p, tintAmount: number, color6: Color3) -- 2 equivalent calls inferred from this helper
	if p.tintAmount < tintAmount then
		p.tint = color6
		p.tintAmount = tintAmount
	end
end

local function preloadAssets(object)
	local v4 = {}

	for _, v5 in v2 do
		table.insert(v4, v5)
	end

	for k, v5 in v do
		local create = Create("Sound", { Name = k, SoundId = `rbxassetid://{v5}` })
		object:Mark(create)
		table.insert(v4, create)
	end

	task.spawn(pcall, ContentProvider.PreloadAsync, ContentProvider, v4)
end

local function createFx(object)
	local v4 = Create("Attachment", { Name = "MoonPhasesFx", Parent = workspace.Terrain })

	object:Mark(v4)

	local function billboard(name: string) -- 2 equivalent calls inferred from this helper
		return Create("BillboardGui", {
			Name = name,
			Size = UDim2.fromScale(30, 30),
			LightInfluence = 0,
			Brightness = 1.6,
			MaxDistance = 300,
			Parent = v4
		})
	end

	local function image(parent, image2: string, imageColor: Color3, zIndex: number)
		return Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0, 0),
			BackgroundTransparency = 1,
			Image = image2,
			ImageColor3 = imageColor,
			ImageTransparency = 1,
			ZIndex = zIndex,
			Parent = parent
		})
	end

	local back = billboard("Back") -- inferred equivalent call
	local front = billboard("Front") -- inferred equivalent call
	local sparkles = {}

	for k in v3 do
		local v5 = if k % 2 == 0 then color else color2
		sparkles[k] = image(front, v2.sparkle, v5, 3)
	end

	return {
		attachment = v4,
		back = back,
		front = front,
		burstBack = image(back, v2.sunburst, Color3.fromRGB(255, 170, 240), 1),
		burst = image(back, v2.sunburst, color, 2),
		glow = image(front, v2.glow, Color3.new(1, 1, 1), 1),
		ting = image(front, v2.sparkle, Color3.new(1, 1, 1), 4),
		sparkles = sparkles,
		light = Create("PointLight", { Color = color, Brightness = 0, Range = 14, Parent = v4 }),
		particles = Create("ParticleEmitter", {
			Texture = v2.sparkle,
			Color = ColorSequence.new(color2, color),
			LightEmission = 1,
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.9),
				NumberSequenceKeypoint.new(0.4, 0.6),
				NumberSequenceKeypoint.new(1, 0)
			}),
			Transparency = NumberSequence.new(0, 1),
			Lifetime = NumberRange.new(0.7, 1.4),
			Speed = NumberRange.new(6, 16),
			SpreadAngle = Vector2.new(180, 180),
			Drag = 4,
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-220, 220),
			Rate = 0,
			Enabled = false,
			Parent = v4
		})
	}
end

local function applyFx(fx, data, worldCFrame: CFrame, p: number)
	fx.attachment.WorldCFrame = worldCFrame
	fx.front.StudsOffsetWorldSpace = worldCFrame.LookVector * 0.6
	fx.back.StudsOffsetWorldSpace = worldCFrame.LookVector * -0.6

	local glow = fx.glow
	glow.Size = studs(data.glowSize) -- inferred equivalent call
	fx.glow.ImageTransparency = 1 - clamp01(data.glow) -- inferred equivalent call

	local rotation = p * 20 + data.burstSpin
	local burst = fx.burst
	burst.Size = studs(data.burstSize) -- inferred equivalent call
	fx.burst.Rotation = rotation
	fx.burst.ImageTransparency = 1 - clamp01(data.burst) -- inferred equivalent call
	local burstBack = fx.burstBack
	burstBack.Size = studs(data.burstSize * 1.3) -- inferred equivalent call
	fx.burstBack.Rotation = 22.5 - rotation * 0.7
	fx.burstBack.ImageTransparency = 1 - clamp01(data.burst) * 0.55 -- inferred equivalent call

	local sparkle = data.sparkle
	local v4

	if sparkle > 0 then
		v4 = sparkle < 1
	else
		v4 = false
	end

	local sparkleRadius = data.sparkleRadius
	local v5 = easeOutQuad(sparkle) -- inferred equivalent call
	local v6 = ((sparkleRadius - 0.6) * v5 + 0.6) / 30

	for k, sparkle2 in fx.sparkles do
		local v7 = math.rad(v3[k])
		sparkle2.Position = UDim2.fromScale(math.cos(v7) * v6 + 0.5, 0.5 - math.sin(v7) * v6)

		sparkle2.Size = studs(data.sparkleSize * math.sin(sparkle * 3.141592653589793) ^ 0.6) -- inferred equivalent call
		sparkle2.Rotation = sparkle * (k % 2 == 0 and 180 or -180)
		sparkle2.ImageTransparency = not v4 and 1 or sparkle * 0.4
	end

	local ting = data.ting
	local ting2 = fx.ting
	ting2.Size = studs(data.tingSize * math.sin(ting * 3.141592653589793)) -- inferred equivalent call
	fx.ting.Rotation = ting * 120
	fx.ting.ImageTransparency = not (ting > 0 and ting < 1) and 1 or ting * 0.3

	fx.light.Brightness = data.light
	fx.light.Color = data.lightColor
end

local function showMoon(data, cframe: CFrame, p: number, fade: number?) -- 2 equivalent calls inferred from this helper
	data.part.Size = data.size * p
	data.part.CFrame = cframe * CFrame.new(data.offset.Position * p) * data.offset.Rotation
	data.part.Transparency = fade or 0
end

local function MoonPhasesInitialize(instance, _, object)
	local v4 = Maid.new()

	preloadAssets(v4)

	local points = instance:WaitForChild("Points")
	local moons = instance:WaitForChild("Moons")

	local parent2 = Create("Model", { Name = "MoonPhasesVisuals", Parent = workspace })

	v4:Mark(parent2)

	local function playSound(name: string, parent, options)
		local create = Create("Sound", { Name = name, SoundId = `rbxassetid://{v[name]}` })

		for k, v5 in options or {} do
			create[k] = v5
		end

		create.Volume = options and options.Volume or 1.25
		create.Parent = parent
		v4:Mark(create)
		create.Ended:Once(function()
			v4:Unmark(create)
			create:Destroy()
		end)
		create:Play()
	end

	local function getTemplate(i: number) -- 3 equivalent calls inferred from this helper
		return (points:FindFirstChild((tostring(i))))
	end

	local function createMoon(template)
		local motor6D = template:FindFirstChildOfClass("Motor6D")
		local v5

		if motor6D and motor6D.Part1 then
			v5 = motor6D.Part1
		else
			v5 = template:FindFirstChildWhichIsA("MeshPart")
		end

		local v6 = v5 or template
		local offset

		if motor6D then
			offset = motor6D.C0
		else
			offset = template.CFrame:ToObjectSpace(v6.CFrame)
		end

		local clone = v6:Clone()

		for _, surfaceAppearance in clone:GetChildren() do
			if not surfaceAppearance:IsA("SurfaceAppearance") then
				surfaceAppearance:Destroy()
			end
		end

		clone.Anchored = true
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CanTouch = false
		clone.CastShadow = false
		clone.Transparency = 1
		clone.Parent = parent2

		local surfaceAppearance = clone:FindFirstChildOfClass("SurfaceAppearance")
		local moon = {
			part = clone,
			offset = offset,
			size = v6.Size,
			appearance = surfaceAppearance,
			color = 0
		}
		local color6

		if surfaceAppearance then
			color6 = surfaceAppearance.Color
		else
			color6 = Color3.new(1, 1, 1)
		end

		moon.color = color6
		return moon
	end

	local function createSlot(i: number, child)
		local moons2 = {}

		for j = 1, 5 do
			local template = getTemplate(j) -- inferred equivalent call

			if template then
				moons2[j] = createMoon(template)
			end
		end

		return {
			index = i,
			part = child,
			home = child.Position,
			moons = moons2,
			shown = 0,
			correct = false,
			hidden = false,
			merging = false,
			idleBlend = 0,
			scale = 0.8,
			solvedBlend = 0,
			flip = 0,
			flipVelocity = 0,
			flipTarget = 0,
			pendingPhases = {},
			hop = 0,
			hopVelocity = 0,
			landedAt = -1e999,
			spin = 0,
			pop = 1,
			position = nil,
			tint = Color3.new(1, 1, 1),
			tintAmount = 0,
			fade = 0,
			fxState = newFxState(), -- inferred equivalent call
			fx = createFx(v4),
			effect = nil
		}
	end

	local v5 = {}
	local class = {}

	for i = 1, 5 do
		local child = moons:FindFirstChild((tostring(i)))

		if child then
			v5[i] = createSlot(i, child)
		end
	end

	local function getSlot(p: string) -- 2 equivalent calls inferred from this helper
		local v6 = tonumber(p)

		if v6 then
			return v5[v6]
		end

		return nil
	end

	local template = getTemplate(1) -- inferred equivalent call
	local v6

	if template then
		v6 = template.CFrame.Rotation
	else
		v6 = CFrame.identity
	end

	local v7 = Vector3.new(0, 0, 0)
	local count = 0

	for _, v8 in v5 do
		v7 += v8.home
		count += 1
	end

	if count > 0 then
		v7 = v7 / count + Vector3.new(0, 4.2, 0)
	end

	local fx = createFx(v4)
	local fxState2 = newFxState() -- inferred equivalent call
	local template2 = getTemplate(3) -- inferred equivalent call
	local v8

	if template2 then
		v8 = createMoon(template2)
	else
		v8 = nil
	end

	local v9 = {}

	local function play(duration: number, fn, fn2) -- 3 equivalent calls inferred from this helper
		local v10 = { start = os.clock(), duration = duration, step = fn, finish = fn2 }
		table.insert(v9, v10)
		return v10
	end

	local function cancel(p) -- 6 equivalent calls inferred from this helper
		local index = p and table.find(v9, p)

		if index then
			table.remove(v9, index)
		end
	end

	local function stepEffects(now: number)
		for _, v10 in table.clone(v9) do
			local v11 = now - v10.start
			v10.step((math.min(v11, v10.duration)))

			if not (v10.duration <= v11) then
				continue
			end

			cancel(v10) -- inferred equivalent call

			if v10.finish then
				v10.finish()
			end
		end
	end

	local v10 = {}
	local v11 = 0
	local v12 = 0
	local flag = false
	local v13 = false
	local flag2 = false

	for _, adornee in { instance, parent2 } do
		table.insert(v10, Create("Highlight", {
			Adornee = adornee,
			Enabled = false,
			FillColor = color,
			OutlineColor = color2,
			FillTransparency = 1,
			OutlineTransparency = 1,
			DepthMode = Enum.HighlightDepthMode.Occluded,
			Parent = parent2
		}))
	end

	local v14 = nil
	local function flashHighlights()
		cancel(v14) -- inferred equivalent call

		for _, v15 in v10 do
			v15.Enabled = true
		end

		local function fn(p)
			local v15 = p / 3.2
			local v16 = math.sin(v15 * 4 * 3.141592653589793) ^ 2 * (1 - v15 ^ 4)

			for _, v17 in v10 do
				v17.FillTransparency = 1 - 0.6 * v16
				v17.OutlineTransparency = 1 - v16
			end
		end
		local function fn2()
			for _, v15 in v10 do
				v15.Enabled = false
			end
		end

		v14 = play(3.2, fn, fn2) -- inferred equivalent call
	end

	local function setPhase(p, shown: number) -- 4 equivalent calls inferred from this helper
		p.shown = shown
		p.correct = shown == p.index
	end

	local function shuffle(state, shown: number, p: number)
		cancel(state.effect) -- inferred equivalent call

		state.hidden = false
		state.merging = false
		state.correct = false
		table.clear(state.pendingPhases)
		state.hop = 0
		state.hopVelocity = 0
		local duration = p + 0.9 + 0.6
		local function fn(p2)
			local v15 = p2 - p

			if v15 < 0 then
				return
			end

			local fxState = state.fxState

			if v15 < 0.9 then
				state.shown = wrapPhase(shown - (14 - math.floor(14 * (v15 / 0.9) ^ 0.55))) -- inferred equivalent call
				state.spin += easeOutCubic(v15 / 0.9) * 720 -- inferred equivalent call
				state.pop *= 0.85
				fxState.glow = math.max(fxState.glow, 0.25)
			else
				local v16 = v15 - 0.9
				state.shown = shown
				local v17 = state
				local pop = v17.pop
				local v18

				if v16 <= 0 then
					v18 = 0
				else
					local v19 = math.cos(v16 * 17.053515766550895) + math.sin(v16 * 17.053515766550895) * 0.33776026473659926

					v18 = 1 - math.exp(v16 * -5.76) * v19
				end

				v17.pop = pop * (v18 * 0.15000000000000002 + 0.85)
				local glow = fxState.glow
				fxState.glow = math.max(glow, (1 - easeOutQuad(v16 / 0.45)) * 0.85) -- inferred equivalent call
				addLight(fxState, (1 - clamp01(v16 / 0.45)) * 4, color) -- inferred equivalent call
			end
		end

		local effect = {
			start = os.clock(),
			duration = duration,
			step = fn,
			finish = function()
				setPhase(state, shown) -- inferred equivalent call
			end
		}
		table.insert(v9, effect)

		state.effect = effect
	end

	local function changePhase(slot, phase: number)
		cancel(slot.effect) -- inferred equivalent call
		slot.effect = nil

		slot.flipTarget += 180
		slot.hopVelocity = math.max(slot.hopVelocity, 0) + (slot.hop > 0 and 0.6 or 1) * 15.874507866387544
		table.insert(slot.pendingPhases, {
			phase = phase,
			at = slot.flipTarget - 90
		})
	end

	local function celebrate(slot) -- 1 equivalent call inferred from this helper
		local v15 = false
		local function fn(p)
			local v16 = p - 0.18

			if v16 < 0 then
				return
			end

			if not v15 then
				v15 = true
				slot.fx.particles:Emit(24)
			end

			local fxState = slot.fxState
			slot.pop *= math.sin(clamp01(v16 / 0.35) * 3.141592653589793) * 0.3 + 1 -- inferred equivalent call
			local burst = fxState.burst
			fxState.burst = math.max(burst, 1 - easeOutQuad(v16 / 1.3)) -- inferred equivalent call
			local burstSize = fxState.burstSize
			local v17

			if v16 <= 0 then
				v17 = 0
			else
				local v18 = math.cos(v16 * 8.167716939267667) + math.sin(v16 * 8.167716939267667) * 0.46279762485732295

				v17 = 1 - math.exp(v16 * -3.78) * v18
			end

			fxState.burstSize = math.max(burstSize, v17 * 11)
			fxState.burstSpin += easeOutCubic(v16 / 1.3) * 140 -- inferred equivalent call

			if v16 < 0.85 then
				fxState.sparkle = v16 / 0.85
				fxState.sparkleRadius = 6
				fxState.sparkleSize = 1.6
			end

			if v16 > 0.05 and v16 < 0.55 then
				fxState.ting = (v16 - 0.05) / 0.5
				fxState.tingSize = 7
			end

			local glow = fxState.glow
			fxState.glow = math.max(glow, 1 - easeOutQuad(v16 / 0.7)) -- inferred equivalent call
			local glowSize = fxState.glowSize
			fxState.glowSize = math.max(glowSize, easeOutQuad(v16 / 0.7) * 3 + 4) -- inferred equivalent call
			addLight(fxState, (1 - clamp01(v16 / 0.9)) * 12, color4) -- inferred equivalent call
			addTint(slot, 1 - easeOutQuad(v16 / 0.9), color4) -- inferred equivalent call
		end

		play(1.6, fn) -- inferred equivalent call
	end

	local function dismiss()
		for k, v15 in v5 do
			if v15.hidden or v15.merging then
				continue
			end

			cancel(v15.effect) -- inferred equivalent call
			table.clear(v15.pendingPhases)

			local v16 = (k - 1) * 0.06
			local v17 = false
			local duration = v16 + 0.75
			local function fn(p)
				local v18 = p - v16

				if v18 < 0 then
					return
				end

				if not v17 then
					v17 = true
					v15.fx.particles:Emit(10)
				end

				local v19 = clamp01(v18 / 0.75) -- inferred equivalent call
				local fxState = v15.fxState
				v15.position = v15.home + Vector3.new(0, 1.5, 0) * easeOutQuad(v19) -- inferred equivalent call
				v15.pop *= 1 - easeInBack(v19) -- inferred equivalent call
				v15.fade = easeInCubic(v19) -- inferred equivalent call
				fxState.glow = math.max(fxState.glow, math.sin(v19 * 3.141592653589793) * 0.6)
				addLight(fxState, (1 - v19) * 3, color) -- inferred equivalent call
			end

			local effect = {
				start = os.clock(),
				duration = duration,
				step = fn,
				finish = function()
					v15.hidden = true
				end
			}
			table.insert(v9, effect)

			v15.effect = effect
		end
	end

	local function chargeCenter(p: number) -- 1 equivalent call inferred from this helper
		local v15 = p * p
		fxState2.glow = v15 * 0.8 * v15
		fxState2.glowSize = v15 * 5 + 3
		fxState2.burst = v15 * 0.35
		fxState2.burstSize = v15 * 7
		fxState2.burstSpin = p * -240
		fxState2.light = v15 * 6
		fxState2.lightColor = color2
	end

	local function holdMerged(p: number)
		local v15

		if p <= 0 then
			v15 = 0
		else
			local v16 = math.cos(p * 10.174851350265516) + math.sin(p * 10.174851350265516) * 0.41081681256119

			v15 = 1 - math.exp(p * -4.18) * v16
		end

		v11 = v15 * 1.9 * (math.sin(p * 12) * 0.05 + 1)
		v12 = p * 40
		fxState2.glow = math.max(1 - easeOutQuad(p / 0.5), 0.3) -- inferred equivalent call
		fxState2.glowSize = v11 * 4 + 2
		fxState2.burst = 0.7
		local v16 = fxState2
		local v17

		if p <= 0 then
			v17 = 0
		else
			local v18 = math.cos(p * 6.06217782649107) + math.sin(p * 6.06217782649107) * 0.5773502691896257

			v17 = 1 - math.exp(p * -3.5) * v18
		end

		v16.burstSize = v17 * 15
		fxState2.burstSpin = p * 90
		fxState2.light = 8
		fxState2.lightColor = color2
		fxState2.sparkle = p % 0.45 / 0.45
		fxState2.sparkleRadius = 7
		fxState2.sparkleSize = 1.4
	end

	local function poofMerged(p: number)
		v11 = (math.sin(clamp01(p / 0.12) * 3.141592653589793 / 2) * 0.35 + 1) * 1.9 * (1 - easeInBack((p - 0.12) / 0.35)) -- inferred equivalent call
		v12 = easeInCubic(p / 0.47) * 400 + 36 -- inferred equivalent call
		local v15 = fxState2
		local glow

		if p < 0.2 then
			glow = 1
		else
			glow = 1 - easeOutQuad((p - 0.2) / 0.45) -- inferred equivalent call
		end

		v15.glow = glow
		fxState2.glowSize = easeOutCubic(p / 0.5) * 8 + 10 -- inferred equivalent call
		fxState2.burst = 1 - clamp01(p / 0.65) -- inferred equivalent call
		fxState2.burstSize = easeOutCubic(p / 0.6) * 26 -- inferred equivalent call
		fxState2.burstSpin = easeOutCubic(p / 0.65) * 200 -- inferred equivalent call
		fxState2.sparkle = clamp01(p / 0.65) -- inferred equivalent call
		fxState2.sparkleRadius = 13
		fxState2.sparkleSize = 2.6
		fxState2.ting = not (p > 0.12 and p < 0.6) and 0 or (p - 0.12) / 0.48
		fxState2.tingSize = 14
		fxState2.light = (1 - clamp01(p / 0.6)) * 14 -- inferred equivalent call
		fxState2.lightColor = color2
	end

	local function complete()
		local rightVector = v6.RightVector
		local upVector = v6.UpVector
		local function ringPoint(p: number, p2: number) -- 1 equivalent call inferred from this helper
			local v15 = math.rad(p)
			return v7 + (rightVector * math.cos(v15) + upVector * math.sin(v15)) * p2
		end

		local count2 = #v5
		local v15 = {}

		for k, v16 in v5 do
			v15[k] = {
				angle = 90 - (k - (count2 + 1) / 2) * (360 / count2),
				lift = 1.5 + (v16.home - v7).Magnitude * 0.15,
				nextTrail = 0
			}
		end

		local set = {}
		local function cue(p: string, p2: number, p3: number): boolean -- 2 equivalent calls inferred from this helper
			if p2 <= p3 and not set[p] then
				set[p] = true
				return true
			end

			return false
		end

		local function gatherSlots(p: number, p2: number)
			local v16 = clamp01(p / 1.6) ^ 2 * 540 -- inferred equivalent call
			local v17 = (1 - easeInCubic(math.clamp((p - 0.3) / 1.3, 0, 1))) * 3.8 -- inferred equivalent call
			local v18 = easeInOutSine(p / 0.6) -- inferred equivalent call

			for k, v19 in v5 do
				if p >= 1.6 then
					v19.hidden = true
				else
					local v20 = v15[k]
					local fxState = v19.fxState
					local v21 = ringPoint(v20.angle + v16, v17) -- inferred equivalent call
					local v22 = (v19.home + v21) / 2 + Vector3.new(0, 1, 0) * v20.lift
					v19.position = bezier(v19.home, v22, v22, v21, v18) -- inferred equivalent call
					v19.spin += v16
					v19.pop *= p2 * p2 * -0.85 + 1
					fxState.glow = math.max(fxState.glow, clamp01((p2 - 0.85) / 0.15) * 0.8) -- inferred equivalent call
					addLight(fxState, p2 * 1.5 + 0.5, color2) -- inferred equivalent call

					if v20.nextTrail <= p then
						v20.nextTrail = p + 0.04
						v19.fx.particles:Emit(1)
					end
				end
			end
		end

		for _, v16 in v5 do
			cancel(v16.effect) -- inferred equivalent call
			v16.effect = nil
			table.clear(v16.pendingPhases)
			setPhase(v16, v16.index) -- inferred equivalent call
			v16.merging = true
		end

		flag = true
		VignetteStore.setAnimationData({
			transparency = 0.25,
			tweenInfo = TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			color = Color3.fromRGB(36, 8, 66)
		})

		local function fn(p)
			if cue("merge", 1.6, p) then -- inferred equivalent call
				Shaker:Shake({ 2.5, 7, 0, 0.6 }, 0.3, 0.6)
			end

			if cue("poof", 2.5, p) then -- inferred equivalent call
				Shaker:Shake({ 5, 10, 0, 1.2 }, 0.35, 1)
				fx.particles:Emit(80)
				flag = false
				VignetteStore.setAnimationData({
					transparency = 1,
					tweenInfo = TweenInfo.new(1.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				})
			end

			local v16 = easeInOutSine(math.clamp(p / 1.6, 0, 1)) -- inferred equivalent call
			gatherSlots(p, v16)

			if p < 1.6 then
				chargeCenter(v16) -- inferred equivalent call
			elseif p < 2.5 then
				holdMerged(p - 1.6)
			else
				poofMerged(p - 2.5)
			end
		end
		local function fn2()
			v11 = 0
			fxState2 = newFxState() -- inferred equivalent call
		end

		play(3.2, fn, fn2) -- inferred equivalent call
	end

	local function stepFlip(state, p: number)
		local v15 = math.min(p, 0.1)

		while v15 > 0 do
			local v16 = math.min(v15, 1 / 240)
			v15 -= v16

			local v17 = (state.flipTarget - state.flip) * 81 - state.flipVelocity * 12.959999999999999
			state.flipVelocity += v17 * v16
			state.flip += state.flipVelocity * v16
		end

		local pendingPhases = state.pendingPhases

		while pendingPhases[1] and state.flip >= pendingPhases[1].at do
			local pendingPhas = pendingPhases[1]
			table.remove(pendingPhases, 1)
			setPhase(state, pendingPhas.phase) -- inferred equivalent call
		end

		local tintAmount = easeInOutSine(math.abs(state.flipVelocity) / 700) -- inferred equivalent call
		state.pop *= 1 - tintAmount * 0.1
		addLight(state.fxState, tintAmount * 4, color3) -- inferred equivalent call
		addTint(state, tintAmount, color3) -- inferred equivalent call
	end

	local function stepHop(state, p: number)
		if state.hop > 0 or state.hopVelocity > 0 then
			state.hopVelocity -= p * 70
			state.hop += state.hopVelocity * p

			if state.hop <= 0 then
				state.hop = 0
				state.hopVelocity = 0
				state.landedAt = os.clock()
				state.fx.particles:Emit(8)
			end
		end

		state.pop *= clamp01(state.hop / 1.8) * 0.12 + 1 -- inferred equivalent call

		local v15 = os.clock() - state.landedAt

		if v15 < 0.6 then
			state.pop *= 1 - math.exp(-v15 * 7) * 0.2 * math.sin(v15 * 22)
		end
	end

	local function renderSlot(state, now: number, dt: number)
		stepFlip(state, dt)
		stepHop(state, dt)

		local v15 = not state.hidden
		local v16 = state.correct and v15 and not state.merging
		state.idleBlend = approach(state.idleBlend, v16 and 1 or 0, 5, dt) -- inferred equivalent call
		state.scale = approach(state.scale, state.correct and 1 or 0.8, 6, dt) -- inferred equivalent call
		state.solvedBlend = approach(state.solvedBlend, state.correct and 1 or 0, 4, dt) -- inferred equivalent call

		local v17 = math.sin(now * 2.4 + state.index) * 0.4 * state.idleBlend
		local v18 = (state.position or state.home) + Vector3.new(0, 1, 0) * (state.hop + v17)
		local worldCFrame = CFrame.new(v18) * v6
		local v19 = (state.flip + 90) % 180 - 90

		local v20 = worldCFrame * CFrame.Angles(0, math.rad(v19), 0) * CFrame.Angles(0, 0, (math.rad(state.spin)))

		local v21 = state.pop * state.scale

		for k, moon in state.moons do
			if v15 and k == state.shown and v21 > 0.01 then
				showMoon(moon, v20, v21, state.fade) -- inferred equivalent call

				if moon.appearance then
					local lerped = color5:Lerp(moon.color, state.solvedBlend)
					moon.appearance.Color = lerped:Lerp(state.tint, clamp01(state.tintAmount)) -- inferred equivalent call
				end
			else
				moon.part.Transparency = 1
			end
		end

		local fxState = state.fxState
		fxState.burst = math.max(fxState.burst, state.idleBlend * 0.3)
		fxState.burstSize = math.max(fxState.burstSize, state.idleBlend * 6.5)

		if not v15 then
			fxState.glow = 0
			fxState.burst = 0
			fxState.light = 0
		end

		applyFx(state.fx, fxState, worldCFrame, now)
	end

	local function renderCenter(now: number)
		local worldCFrame = CFrame.new(v7) * v6

		if v8 then
			if v11 > 0.01 then
				showMoon(v8, worldCFrame * CFrame.Angles(0, 0, (math.rad(v12))), v11) -- inferred equivalent call
			else
				v8.part.Transparency = 1
			end
		end

		applyFx(fx, fxState2, worldCFrame, now)
	end

	v4:Mark(RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()

		for _, v15 in v5 do
			v15.spin = 0
			v15.pop = 1
			v15.position = nil
			v15.tintAmount = 0
			v15.fade = 0
			v15.fxState = newFxState() -- inferred equivalent call
		end

		stepEffects(now)

		for _, v15 in v5 do
			renderSlot(v15, now, dt)
		end

		renderCenter(now)
	end))

	local phases = object:Get("Phases")

	for k, v15 in v5 do
		local v16 = phaseAt(phases, k) -- inferred equivalent call

		if v16 then
			if not (v16 > 0) then
				v16 = k
			end
		else
			v16 = k
		end

		setPhase(v15, v16) -- inferred equivalent call
	end

	class.Executables = {
		PhaseChanged = function(p: string, phase: number)
			local slot = getSlot(p) -- inferred equivalent call

			if slot then
				playSound("changingPhases", slot.part)
				changePhase(slot, phase)
			end
		end,
		MoonCorrect = function(p: string)
			local slot = getSlot(p) -- inferred equivalent call

			if slot then
				playSound("moonCorrect", slot.part)
				celebrate(slot) -- inferred equivalent call
			end
		end,
		Completed = function()
			v13 = true
			playSound("completed", SoundService)
			local v15 = {
				start = os.clock(),
				duration = 0.6,
				step = function() end,
				finish = complete
			}
			table.insert(v9, v15)
		end,
		Shuffled = function(value: string?)
			v13 = false

			for k, v15 in v5 do
				local shown = phaseAt(value, k) -- inferred equivalent call

				if shown then
					shuffle(v15, shown, (k - 1) * 0.07)
				end
			end
		end,
		Toggled = function(flag3: boolean)
			if flag3 then
				flag2 = true
				playSound("alert", fx.attachment, {
					RollOffMode = Enum.RollOffMode.InverseTapered,
					RollOffMinDistance = 80,
					RollOffMaxDistance = 800
				})

				flashHighlights()
			elseif flag2 then
				flag2 = false

				if not v13 then
					dismiss()
				end
			end
		end
	}

	function class:Destroy()
		table.clear(v9)

		if flag then
			VignetteStore.setAnimationData({ transparency = 1 })
		end

		v4:Sweep()
	end

	v4:Mark(instance.AncestryChanged:Connect(function()
		if not instance:IsDescendantOf(game) then
			class:Destroy()
		end
	end))

	return class
end

return { new = MoonPhasesInitialize }