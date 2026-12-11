local BubbleSetup = {}

local v = { "Apex", "ApexFlare" }

local frozen = table.freeze({
	Ground = "rings",
	Generator = "tip",
	Pivot = "column",
	Col = "column",
	Spread = "streaks"
})

local frozen2 = table.freeze({
	RiseRing = 0.8,
	FallSparks = 0.3,
	Motes = 0.35,
	FeedBeam = 1.55,
	FeedCore = 1.55,
	FeedHalo = 1.4,
	Generator = 0.85,
	ApexFlare = 0.8
})

local frozen3 = table.freeze({ none = 0, linear = 1, sub = 1.4, area = 2 })

local v2 = {
	0,
	0.7,
	0.1,
	0.45,
	0.22,
	0.3,
	0.4,
	0.25,
	0.6,
	0.5,
	0.8,
	0.78,
	0.92,
	0.92,
	1,
	1
}

function BubbleSetup.clamp01(value: number)
	return (math.clamp(value, 0, 1))
end

local clamp01 = BubbleSetup.clamp01

function BubbleSetup.smoothstep(p: number, p2: number, p3: number)
	local v3 = clamp01((p3 - p) / (p2 - p))
	return v3 * v3 * (3 - 2 * v3)
end

local smoothstep = BubbleSetup.smoothstep
local lerp = math.lerp

local v3 = {
	scale = setmetatable({}, { __mode = "k" }),
	lift = setmetatable({}, { __mode = "k" })
}
local v4 = {}

local function remap(p: string, sequence, p2: number)
	local v5 = {}

	for k, keypoint in sequence.Keypoints do
		local v6

		if p == "scale" then
			v6 = NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * p2, keypoint.Envelope * p2)
		else
			v6 = NumberSequenceKeypoint.new(keypoint.Time, 1 - (1 - keypoint.Value) * p2, keypoint.Envelope * p2)
		end

		v5[k] = v6
	end

	return NumberSequence.new(v5)
end

function BubbleSetup.seq(p: string, p2, p3: number, flag: boolean?)
	if p3 == 1 then
		return p2
	end

	if flag then
		return remap(p, p2, p3)
	end

	local v5 = math.round(p3 * 256)
	local v6 = v3[p][p2]

	if not v6 then
		v6 = {}
		v3[p][p2] = v6
	end

	local v7 = v6[v5]

	if not v7 then
		v7 = remap(p, p2, v5 / 256)
		v6[v5] = v7
	end

	return v7
end

function BubbleSetup.range(p: number, flag: boolean?)
	if flag then
		return NumberRange.new(p)
	end

	local v5 = math.round(p * 256)
	local v6 = v4[v5]

	if not v6 then
		v6 = NumberRange.new(v5 / 256)
		v4[v5] = v6
	end

	return v6
end

local function streakT(p: number)
	for i = 3, #v2, 2 do
		if p <= v2[i] then
			local v5 = v2[i - 2]
			local v6 = v2[i - 1]
			return v6 + (v2[i + 1] - v6) * (p - v5) / (v2[i] - v5)
		end
	end

	return 1
end

local function segment(p: number, p2: number, p3: number?)
	local numberSequenceKeypoints = {}

	for i = 0, 10 do
		local v5 = p + (p2 - p) * i / 10
		local v6 = streakT(v5)

		if p3 then
			v6 *= 1 - math.exp(-((v5 - p3) / 0.16) ^ 2) * 0.95 * smoothstep(0.08, 0.24, v5)
		end

		numberSequenceKeypoints[i + 1] = NumberSequenceKeypoint.new(i / 10, clamp01(v6))
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local v5 = {}
local function half(x0: number, x1: number)
	local formatted = `{x0}:{x1}`

	if not v5[formatted] then
		v5[formatted] = { x0 = x0, x1 = x1, base = segment(x0, x1, nil), byQ = {} }
	end

	return v5[formatted]
end

function BubbleSetup.streak(data, p: number?)
	if not p then
		return data.base
	end

	local v6 = math.round(p * 256)
	local v7 = data.byQ[v6]

	if not v7 then
		v7 = segment(data.x0, data.x1, v6 / 256)
		data.byQ[v6] = v7
	end

	return v7
end

function BubbleSetup.zoneBaseline(p: number, p2: number, p3: number, p4: number, value: number?, value2: number?)
	local v6 = p2 / 8
	local v7 = clamp01((p2 - 8) / 17)
	local v8 = math.exp(-((p - 62) / 14) ^ 2)
	local v9 = 1 - smoothstep(45, 60, p)
	return
		(1 + 0.2 * (1 - smoothstep(37, 47, p)) + 0.45 * smoothstep(72, 88, p)) * (1 - (value or 0.5) * v7 * v8) * v6 ^ (-0.3 * v7) * (1 + p4 * v7 * v9),
		(math.clamp(p3 + v7 * (0.12 + (value2 or 0.3) * v8) - p4 * 0.6 * v7 * v9, 0, 0.95))
end

function BubbleSetup.minorTickAlpha(p: number)
	return 1 - smoothstep(8, 16, p)
end

function BubbleSetup.groundPosition(instance)
	return instance.PrimaryPart:FindFirstChild("HeightOffset").WorldPosition
end

function BubbleSetup.tierFor(object, p: number)
	for _, v6 in object:QueryDescendants("> #Hex > Model[$UseFromRadius]") do
		if v6:GetAttribute("UseFromRadius") < p and p <= (v6:GetAttribute("UseToRadius") or 1e999) then
			return v6
		end
	end

	return nil
end

function BubbleSetup.new(instance, configs, pivotCF: CFrame)
	local core = instance:FindFirstChild("Core")
	local timeDilatorBubble = core:Clone()
	timeDilatorBubble.Name = "TimeDilatorBubble"
	local cframe = core:FindFirstChild("Pivot").CFrame
	local v6 = {
		model = timeDilatorBubble,
		rig = instance,
		configs = configs,
		origin = cframe,
		pivotCF = pivotCF,
		parts = {},
		atts = {},
		helix = {},
		sets = {},
		zoneSets = {},
		outgoing = {}
	}

	for _, part in timeDilatorBubble:QueryDescendants("> BasePart") do
		local objectSpace = cframe:ToObjectSpace(part.CFrame)
		v6.parts[part.Name] = {
			part = part,
			pos = objectSpace.Position,
			rot = objectSpace.Rotation,
			size = part.Size
		}
	end

	for _, att in timeDilatorBubble:QueryDescendants("#Pivot > Attachment") do
		v6.atts[att.Name] = { att = att, pos = att.Position }
	end

	for _, att in timeDilatorBubble:QueryDescendants("#Col > Attachment") do
		local v7, v8 = string.match(att.Name, "^H(%d)_(%d)$")

		if v7 and v8 then
			table.insert(v6.helix, { att = att, s = tonumber(v7), j = tonumber(v8) })
		end
	end

	v6.spreadTemplate = v6.parts.Spread.part:Clone()
	return v6
end

local function register(data, clone, beam, name: string)
	local role = frozen[name] or "inner"
	table.insert(data.all, clone)
	data.named[clone.Name] = clone

	if clone:IsA("ParticleEmitter") then
		local rateScale = clone:GetAttribute("RateScale")
		local rateReferenceRadius = clone:GetAttribute("RateReferenceRadius")

		table.insert(data.emitters, {
			inst = clone,
			src = beam,
			size0 = beam.Size,
			t0 = beam.Transparency,
			lifeMax = beam.Lifetime.Max,
			windowed = (clone:GetAttribute("EmitDuration") or 0) > 0,
			role = role,
			growth = frozen2[clone.Name] or frozen2[name] or 0,
			scaled = clone:GetAttribute("SizeScale") ~= "none",
			baseRate = clone:GetAttribute("BaseRate") or beam.Rate,
			rateExp = rateScale and rateReferenceRadius and rateReferenceRadius > 0 and (clone:GetAttribute("RateExponent") or frozen3[rateScale] or 0) or nil,
			ref = rateReferenceRadius
		})
	elseif clone:IsA("Beam") then
		table.insert(data.column, {
			inst = clone,
			src = beam,
			growth = frozen2[clone.Name] or 0.6
		})
	elseif clone:IsA("Light") then
		table.insert(data.lights, { inst = clone, src = beam })
	end
end

local function findAttachment(instance, childName) -- 3 equivalent calls inferred from this helper
	local attachment

	if type(childName) == "string" then
		attachment = instance:FindFirstChild(childName, true)
	end

	if attachment and attachment:IsA("Attachment") then
		return attachment
	end

	return nil
end

local function attachJobs(state, state2, child, list)
	local name = child.Name
	local child2 = state.model:FindFirstChild(name, true)

	for _, beam in child:GetChildren() do
		if beam:IsA("Beam") and name == "Col" then
			local segmentTransparency = beam:GetAttribute("SegmentTransparency")

			for i = 1, 3 do
				local v6 = i
				table.insert(list, function()
					for _, v7 in state.helix do
						if not (v7.s == v6 and v7.j > 0) then
							continue
						end

						local clone = beam:Clone()
						clone.Name = `HB{v7.s}_{v7.j}`
						clone:SetAttribute("SegmentTransparency", nil)
						clone.Attachment0 = findAttachment(child2, `H{v7.s}_{v7.j - 1}`) -- inferred equivalent call
						clone.Attachment1 = v7.att
						local v8

						if typeof(segmentTransparency) == "NumberSequence" then
							v8 = segmentTransparency.Keypoints[v7.j]
						end

						if v8 then
							clone.Transparency = NumberSequence.new(v8.Value)
						end

						clone.Parent = child2
						register(state2, clone, beam, name)
					end
				end)
			end
		elseif beam:IsA("Beam") and name == "Spread" then
			local spread

			if state.spreadTaken then
				spread = state.spreadTemplate:Clone()
			else
				spread = child2
			end

			state.spreadTaken = true
			spread.Parent = state.model
			local attributes = child:GetAttributes()
			state2.spread = spread
			state2.spreadCfg = attributes
			local count = state2.spreadCfg.Count or 0
			local midFraction = state2.spreadCfg.MidFraction or 0.5

			for i = 1, count do
				local v6 = i
				local parent = spread
				table.insert(list, function()
					local v7 = {}

					for k, v8 in { "A0_", "AM_", "A1_" } do
						local attachment = Instance.new("Attachment")
						attachment.Name = v8 .. v6
						attachment.Parent = parent
						v7[k] = attachment
					end

					state2.spreadAtts[v6] = v7

					for k, v8 in { "Streak_", "StreakB_" } do
						local clone = beam:Clone()
						clone.Name = v8 .. v6
						local attachment = v7[k]
						local attachment2 = v7[k + 1]
						clone.Attachment0 = attachment
						clone.Attachment1 = attachment2
						clone.Parent = parent
						table.insert(state2.all, clone)
						local streaks = state2.streaks
						local v9 = {
							inst = clone,
							src = beam,
							bright = beam.Brightness,
							second = k == 2,
							phi = 6.283185307179586 * (v6 - 1) / count,
							half = 0
						}
						local half2

						if k == 2 then
							half2 = half(midFraction, 1)
						else
							half2 = half(0, midFraction)
						end

						v9.half = half2
						table.insert(streaks, v9)
					end
				end)
			end
		else
			table.insert(list, function()
				local clone = beam:Clone()

				if clone:IsA("Beam") then
					clone.Attachment0 = findAttachment(state.model, clone:GetAttribute("Attachment0")) -- inferred equivalent call
					clone.Attachment1 = findAttachment(state.model, clone:GetAttribute("Attachment1")) -- inferred equivalent call
					clone:SetAttribute("Attachment0", nil)
					clone:SetAttribute("Attachment1", nil)
				end

				clone.Parent = child2
				register(state2, clone, beam, name)
			end)
		end
	end
end

function BubbleSetup:addSet(mode: string)
	local config = self.configs[mode]
	local hex = config:FindFirstChild("Hex")
	local v6 = {
		mode = mode,
		cfg = config:GetAttributes(),
		hex = hex,
		zoneColor = hex:GetAttribute("ZoneColor"),
		all = {},
		named = {},
		emitters = {},
		column = {},
		streaks = {},
		lights = {},
		spreadAtts = {},
		alpha = {
			tip = 0,
			column = 0,
			streaks = 0,
			rings = 0,
			inner = 0,
			lights = 0
		},
		rate = { inner = 1 },
		pulses = {},
		nextPulse = 0,
		emitPulses = true,
		spin = 0,
		flash = 0
	}

	self.sets[mode] = v6
	local v7 = {}

	for _, child in config:GetChildren() do
		if child ~= hex then
			attachJobs(self, v6, child, v7)
		end
	end

	table.insert(v7, function()
		v6.ready = true
		self.rulesR = nil
	end)
	return v6, v7
end

function BubbleSetup.ringTexture(p, p2: string, childName: string)
	local child = p.hex:FindFirstChild(childName)

	if p2 == "ClockRing" then
		return child:GetAttribute("ClockRingTexture")
	end

	if p2 == "ContactRing" or p2 == "PulseRing" then
		return child:GetAttribute("ContactRingTexture")
	end

	return nil
end

function BubbleSetup.ringTextures(p, p2: string)
	for _, emitter in p.emitters do
		local ringTexture = BubbleSetup.ringTexture(p, emitter.inst.Name, p2)

		if ringTexture then
			emitter.inst.Texture = ringTexture
		end
	end
end

local function placeZone(p, data, callback, p2: number) -- 2 equivalent calls inferred from this helper
	data.part.CFrame = p.pivotCF * CFrame.new(callback(data.pos)) * data.rot
	data.part.Size = data.size * p.R * p2
end

function BubbleSetup.addTier(data, name: string, p: string)
	local child = data.rig:FindFirstChild("Hex"):FindFirstChild(name)
	local set = data.sets[p]
	local child2 = set.hex:FindFirstChild(name)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = data.model
	local v6 = { model = model, name = name, zones = {}, dead = false }
	table.insert(data.zoneSets, v6)
	local result = {}

	for _, v7 in child:QueryDescendants("> MeshPart") do
		table.insert(result, function()
			if v6.dead then
				return
			end

			local clone = v7:Clone()
			clone.Transparency = 1

			if typeof(set.zoneColor) == "Color3" then
				clone.Color = set.zoneColor
			end

			local clone2 = child2:FindFirstChildOfClass("SurfaceAppearance"):Clone()
			clone2.Parent = clone
			local objectSpace = data.origin:ToObjectSpace(v7.CFrame)
			local v8 = {
				part = clone,
				sa = clone2,
				theta = ((v7:GetAttribute("ThetaTopDeg") or 30) + (v7:GetAttribute("ThetaBottomDeg") or 35)) / 2,
				pos = objectSpace.Position,
				rot = objectSpace.Rotation,
				size = v7.Size,
				base = {},
				lastE = -1,
				lastT = -1
			}

			local vector3 = Vector3.new(0, data.tip, 0)
			local function fn(p2)
				return vector3 + (p2 * data.R - vector3) * data.p
			end
			placeZone(data, v8, fn, math.max(data.p, 0.001)) -- inferred equivalent call
			clone.Parent = model
			table.insert(v6.zones, v8)
		end)
	end

	table.insert(result, function()
		v6.ready = true
	end)
	return v6, result
end

function BubbleSetup:apply(flag: boolean)
	local r = self.R
	local tip = self.tip
	local p = self.p
	local v6 = r / 8
	local v7 = clamp01((r - 8) / 17)
	local v8 = math.max(p, 0.001)
	local pivotCF = self.pivotCF
	local vector3 = Vector3.new(0, tip, 0)
	local function place(pos: Vector3) -- 3 equivalent calls inferred from this helper
		return vector3 + (pos * r - vector3) * p
	end

	self.model.WorldPivot = pivotCF

	for k, part in self.parts do
		local v9 = k == "Emit" or k == "SparkShell"
		local part2 = part.part
		local v10

		if v9 then
			v10 = place(part.pos) -- inferred equivalent call
		else
			v10 = part.pos * r
		end

		part2.CFrame = pivotCF * CFrame.new(v10) * part.rot
		part.part.Size = part.size * r * (not v9 and 1 or v8)
	end

	local atts = self.atts
	atts.Generator.att.Position = vector3
	local v9 = place(atts.Ground.pos) -- inferred equivalent call
	atts.Ground.att.Position = Vector3.new(v9.X, math.max(v9.Y, atts.Ground.pos.Y * r), v9.Z)

	for _, v10 in v do
		if atts[v10] then
			atts[v10].att.Position = place(atts[v10].pos) -- inferred equivalent call
		end
	end

	local feedTop = atts.FeedTop or atts.Apex
	local v10 = feedTop.pos.Y * r - tip
	local position = vector3 + (feedTop.pos * r - vector3) * math.min(self.colP, p)
	feedTop.att.Position = position
	local v11 = math.max(position.Y - tip, 0.05)
	local v12 = 0.7 * v6 ^ 0.6
	self.parts.Col.part.Size = Vector3.new(v12, v11, v12)
	self.colBase = pivotCF * CFrame.new(0, tip + v11 / 2, 0)
	self.spreadBase = pivotCF * CFrame.new(vector3 * (1 - p))
	local v13 = 0.3 * v6 ^ 0.6

	for _, v14 in self.helix do
		local v15 = v10 * v14.j / 8
		local v16 = 6.283185307179586 * (v14.s - 1) / 3 + 6.283185307179586 * v15 / 5
		v14.att.Position = Vector3.new(v13 * math.cos(v16), (v15 - v10 / 2) * v11 / v10, v13 * math.sin(v16))
	end

	local part = self.parts.WispVolume.part
	part.Size = Vector3.new(v12 * 0.8, math.max(v10 * 0.8 * v11 / v10, 0.05), v12 * 0.8)
	part.CFrame = pivotCF * CFrame.new(0, tip + v11 * 0.4, 0)

	local v14 = flag or r ~= self.rulesR or tip ~= self.rulesTip
	self.rulesR = r
	self.rulesTip = tip
	local v15 = 1 - smoothstep(8, 18, r)

	for _, set in self.sets do
		if not (set.ready and (set.enabled or set.mode == self.mode)) then
			continue
		end

		local cfg = set.cfg

		for _, emitter in set.emitters do
			local src = emitter.src
			local inst = emitter.inst

			if emitter.scaled then
				emitter.size = BubbleSetup.seq("scale", emitter.size0, r * (emitter.role ~= "rings" and 1 or v8), flag)

				if flag then
					inst.Speed = NumberRange.new(src.Speed.Min * r, src.Speed.Max * r)
					inst.Acceleration = src.Acceleration * r
				end
			elseif emitter.growth > 0 and v14 then
				emitter.size = BubbleSetup.seq("scale", emitter.size0, v6 ^ emitter.growth, flag)
			end

			if emitter.size and emitter.size ~= emitter.lastSize then
				inst.Size = emitter.size
				emitter.lastSize = emitter.size
			end

			if inst.Name == "RiseRing" then
				inst.Speed = BubbleSetup.range(v11 * 0.92 / emitter.lifeMax, flag)
			end

			if not v14 then
				continue
			end

			emitter.bright = src.Brightness * (emitter.role ~= "rings" and 1 or v6 ^ (-0.75))
			local rate

			if emitter.rateExp then
				rate = emitter.baseRate * (r / emitter.ref) ^ emitter.rateExp
			else
				rate = src.Rate
			end

			emitter.rate = rate
			emitter.tBase = emitter.t0

			if inst.Name == "Wisps" then
				emitter.rate = src.Rate * v10 / 5
			elseif inst.Name == "ClockTicksMinor" then
				emitter.tBase = BubbleSetup.seq("lift", emitter.t0, BubbleSetup.minorTickAlpha(r), flag)
			end
		end

		if v14 then
			for _, v16 in set.column do
				local src = v16.src
				local inst = v16.inst
				local v17 = v6 ^ v16.growth
				local width = src.Width0 * v17
				local width2 = src.Width1 * v17
				inst.Width0 = width
				inst.Width1 = width2
				local curveSize = src.CurveSize0 * r
				local curveSize2 = src.CurveSize1 * r
				inst.CurveSize0 = curveSize
				inst.CurveSize1 = curveSize2

				if src.TextureMode ~= Enum.TextureMode.Stretch then
					inst.TextureLength = src.TextureLength * r
				end
			end
		end

		local spreadCfg = set.spreadCfg
		local v16 = math.rad(40 + 10 * v7)
		local v17 = v16 * (spreadCfg.MidFraction or 0.5)
		local v18 = 0.99 * r
		local v19 = math.tan(v17 / 4) * (4 / 3) * v18
		local v20 = math.tan((v16 - v17) / 4) * (4 / 3) * v18
		local v21 = v6 ^ 0.75
		local v22 = { spreadCfg.Width0At8 * v21, spreadCfg.WidthMidAt8 * v21, spreadCfg.Width1At8 * v21 }
		local v23 = math.max(p, 0.25)
		set.spread.Size = self.parts.Spread.size * r
		local v24 = { 0, v17, v16 }

		for k, spreadAtt in set.spreadAtts do
			local v25 = 6.283185307179586 * (k - 1) / #set.spreadAtts
			local vector3_2 = Vector3.new(-math.sin(v25), 0, (math.cos(v25)))

			for k2, v26 in v24 do
				local vector3_3 = Vector3.new(
					math.sin(v26) * math.cos(v25),
					math.cos(v26),
					math.sin(v26) * math.sin(v25)
				)

				local vector3_4 = Vector3.new(
					math.cos(v26) * math.cos(v25),
					-math.sin(v26),
					math.cos(v26) * math.sin(v25)
				)

				spreadAtt[k2].CFrame = CFrame.fromMatrix(vector3_3 * v18 * v8, vector3_4, vector3_2)
			end
		end

		for _, streak in set.streaks do
			local inst = streak.inst
			local v25 = if streak.second then v20 else v19
			local curveSize = v25 * v8
			inst.CurveSize0 = curveSize
			inst.CurveSize1 = curveSize
			local v26 = v22[streak.second and 2 or 1]
			local v27 = v22[streak.second and 3 or 2]
			local width = v26 * v23
			local width2 = v27 * v23
			inst.Width0 = width
			inst.Width1 = width2
			inst.TextureLength = v16 * v18 / 2
		end

		if not v14 then
			continue
		end

		set.peakE = cfg.WavePeakEmissive * (1 + cfg.WaveSmallRGain * (1 - v7))
		set.sigma = lerp(cfg.WaveSigmaDeg, cfg.WaveSmallRSigmaDeg, v15)
		set.baseK = lerp(1, cfg.WaveSmallRBaseScale, v15)

		for _, zoneSet in self.zoneSets do
			if not zoneSet.shown then
				continue
			end

			local child = set.hex:FindFirstChild(zoneSet.name)
			local surfaceAppearance = child:FindFirstChildOfClass("SurfaceAppearance")
			local baseTransparency = child:GetAttribute("BaseTransparency") or 0.1

			for _, zone in zoneSet.zones do
				local zoneBaseline, tr = BubbleSetup.zoneBaseline(
					zone.theta,
					r,
					baseTransparency,
					cfg.UpperLift or 0,
					cfg.MidDim,
					cfg.MidClear
				)

				local v25 = smoothstep(50, 66, zone.theta)

				local v26 = 1 - smoothstep(45, 62, zone.theta)
				local color = surfaceAppearance.Color
				local emissiveTint = surfaceAppearance.EmissiveTint

				if cfg.LargeTint then
					local v27 = 0.3 * v7 * (1 - v26)
					color = color:Lerp(cfg.LargeTint, v27)
					emissiveTint = emissiveTint:Lerp(cfg.LargeTint, v27)
				end

				if cfg.UpperTint and (cfg.UpperTintMix or 0) > 0 then
					local v27 = cfg.UpperTintMix * v7 * v26
					color = color:Lerp(cfg.UpperTint, v27)
					emissiveTint = emissiveTint:Lerp(cfg.UpperTint, v27)
				end

				local v27 = zone.base[set.mode] or { colors = {}, tints = {} }
				zone.base[set.mode] = v27
				v27.mul = zoneBaseline * lerp(1, lerp(cfg.WaveSmallRUpperBaseScale, 1, v25), v15)
				v27.tr = tr
				v27.peakK = lerp(1, lerp(1, cfg.WaveSmallRLowGain, v25), v15)
				v27.color = color
				v27.tint = emissiveTint
				table.clear(v27.colors)
				table.clear(v27.tints)
			end
		end
	end

	for _, zoneSet in self.zoneSets do
		if not zoneSet.shown then
			continue
		end

		zoneSet.model.WorldPivot = pivotCF

		for _, zone in zoneSet.zones do
			placeZone(self, zone, place, v8) -- inferred equivalent call
		end
	end

	for _, v16 in self.outgoing do
		v16.inst.Size = v16.e.size
	end
end

return BubbleSetup