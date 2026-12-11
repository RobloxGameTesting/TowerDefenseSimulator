local BubbleSetup = require(script.Parent.BubbleSetup)

local BubbleDriver = {}
BubbleDriver.__index = BubbleDriver

local v = { 0.08, 1, 0.08, 0.8, 0.08, 0.6 }

local v2 = { "tip", "column", "streaks", "lights" }

local clamp01 = BubbleSetup.clamp01
local smoothstep = BubbleSetup.smoothstep
local lerp = math.lerp

local function easeOutBack(p: number) -- 1 equivalent call inferred from this helper
	local v3 = p - 1
	return v3 * 1.9 * v3 * v3 + 1 + v3 * 0.9 * v3
end

local function wipe(p: number, p2: number, theta: number) -- 3 equivalent calls inferred from this helper
	return 1 - smoothstep(p - p2, p + p2, theta)
end

local function run(items) -- 2 equivalent calls inferred from this helper
	for _, item in items do
		item()
	end
end

local function enable(from, enabled: boolean) -- 2 equivalent calls inferred from this helper
	from.enabled = enabled

	for _, streak in from.streaks do
		streak.inst.Brightness = 0
		streak.lastBright = 0
	end

	for _, emitter in from.all do
		emitter.Enabled = enabled

		if enabled or not emitter:IsA("ParticleEmitter") then
			continue
		end

		emitter:Clear()
	end
end

local function prime(p, flag: boolean)
	for _, emitter in p.emitters do
		if not (emitter.rate > 0) or emitter.windowed or (emitter.role == "rings") ~= flag then
			continue
		end

		local midpoint = (emitter.inst.Lifetime.Min + emitter.inst.Lifetime.Max) / 2
		emitter.inst:Emit((math.clamp(math.floor(emitter.rate * midpoint * 0.6 + 0.5), 1, 40)))
	end
end

function BubbleDriver.new(opts)
	local object = setmetatable(BubbleSetup.new(opts.rig, opts.configs, opts.ground), BubbleDriver)
	object.opts = opts
	object.mode = opts.mode
	local radius = opts.radius
	local radius2 = opts.radius
	object.R = radius
	object.target = radius2
	local tipHeight = opts.tipHeight
	local tipHeight2 = opts.tipHeight
	object.tip = tipHeight
	object.tipTarget = tipHeight2
	object.p = 1
	object.colP = 1
	object.popAlpha = 1
	object.tipAlpha = 1
	object.t = 0
	object.colAngle = 0
	object.lastTimeScale = 1
	object.jobs = {}
	object.delayed = {}
	object.streams = {}
	local v3, v4 = BubbleSetup.addSet(object, opts.mode)
	run(v4) -- inferred equivalent call
	local tierFor = BubbleSetup.tierFor(opts.rig, opts.tierRadius or opts.radius)
	assert(tierFor, "no hex tier for radius")
	local zones, v5 = BubbleSetup.addTier(object, tierFor.Name, opts.mode)
	run(v5) -- inferred equivalent call
	zones.shown = true
	object.zones = zones
	BubbleSetup.ringTextures(v3, zones.name)

	for k in v3.alpha do
		v3.alpha[k] = 1
	end

	BubbleSetup.apply(object, true)
	object:_fx()
	enable(v3, true) -- inferred equivalent call
	object.model.Parent = opts.parent

	for _, v6 in { "Slow", "Fast" } do
		if v6 ~= opts.mode and opts.configs[v6] then
			object:_queue(select(2, BubbleSetup.addSet(object, v6)))
		end
	end

	return object
end

function BubbleDriver:_queue(list)
	table.move(list, 1, #list, #self.jobs + 1, self.jobs)
end

function BubbleDriver:_set(p: string)
	local set = self.sets[p]

	while not set.ready and #self.jobs > 0 do
		table.remove(self.jobs, 1)()
	end

	return set
end

function BubbleDriver:Prepare(afterSwap: number?)
	if self.swapPending then
		self.afterSwap = afterSwap
	else
		self:_prepare(afterSwap)
	end
end

function BubbleDriver:_prepare(p: number?)
	local v3 = p and BubbleSetup.tierFor(self.rig, p)

	if
		not v3
		or v3.Name == self.zones.name
		or self.next and self.next.name == v3.Name
		or self.swap and self.swap.to.name == v3.Name
	then
		return
	end

	if self.next then
		self.next.dead = true
		self.next.model:Destroy()
		table.remove(self.zoneSets, table.find(self.zoneSets, self.next))
	end

	local nextNode, v4 = BubbleSetup.addTier(self, v3.Name, self.mode)
	self.next = nextNode
	self:_queue(v4)
end

function BubbleDriver:Pop()
	self.fadeT = nil
	self.breakT = nil
	self.popT = 0
	self.p = 0
	self.colP = 0
	self.popAlpha = 0
	self.tipAlpha = 0
	local set = self.sets[self.mode]
	set.pulses = {}
	set.nextPulse = self.t + 0.7

	for _, emitter in set.emitters do
		emitter.inst:Clear()
	end

	self.ignited = false
	self.primed = false
	BubbleSetup.apply(self, false)
	self:_fx()
end

function BubbleDriver:_startFade()
	self.fadeT = 0
	self.fadeFrom = { p = self.p, pop = self.popAlpha, tip = self.tipAlpha }
end

function BubbleDriver:Fade(onFaded)
	self.popT = nil
	self.breakT = nil
	self:_startFade()
	self.onFaded = onFaded
	self.jobs = {}
end

function BubbleDriver:Break(onFaded)
	self.breakFrom = { pop = self.popAlpha, tip = self.tipAlpha }
	self.popT = nil
	self.fadeT = nil
	self.breakT = 0
	self.breakPhase = 0
	self.onFaded = onFaded
	self.jobs = {}
end

function BubbleDriver:SetGround(pivotCF: CFrame)
	self.pivotCF = pivotCF
	self.dirty = true
end

function BubbleDriver:SetRadius(target: number, p: number?, p2: number?)
	local v3 = p or self.tipTarget
	local tierFor = BubbleSetup.tierFor(self.rig, p2 or target)
	local swapPending

	if tierFor == nil then
		swapPending = false
	else
		swapPending = tierFor.Name ~= self.zones.name
	end

	if target == self.target and v3 == self.tipTarget and not swapPending then
		return
	end

	self.tween = {
		t = 0,
		r0 = self.R,
		r1 = target,
		tip0 = self.tip,
		tip1 = v3
	}
	self.target = target
	self.tipTarget = v3
	self.swapPending = swapPending

	if swapPending then
		if self.swap then
			self:_finishSwap()
		end

		self:_prepare(p2 or target)
	end
end

function BubbleDriver:SetMode(mode: string)
	if mode == self.mode or not self.sets[mode] then
		return
	end

	if self.switch then
		self.switch.t = 0.55
		self:_stepSwitch(0)
	end

	local set = self.sets[self.mode]
	local to = self:_set(mode)
	to.pulses = {}
	to.nextPulse = 1e999
	to.emitPulses = false
	to.spin = set.spin

	for k in to.alpha do
		to.alpha[k] = k == "inner" and 1 or 0
	end

	to.rate.inner = 0
	self.mode = mode
	self.switch = { t = 0, from = set, to = to }
	BubbleSetup.ringTextures(to, self.zones.name)
	self.rulesR = nil
	BubbleSetup.apply(self, false)
	self:_fx()
	enable(to, true) -- inferred equivalent call
	prime(to, true)
	self.lastTimeScale = -1
end

function BubbleDriver:_fx()
	local tipAlpha = self.tipAlpha
	local popAlpha = self.popAlpha

	for _, set in self.sets do
		if not (set.ready and (set == self.sets[self.mode] or set.enabled)) then
			continue
		end

		for _, emitter in set.emitters do
			local v3

			if emitter.role == "tip" then
				v3 = tipAlpha
			else
				v3 = popAlpha
			end

			local v4 = v3 * set.alpha[emitter.role]
			local v5 = (emitter.windowed and self.streams[emitter.inst] == nil and true or false) and 0
				or emitter.rate * v3 * (set.rate[emitter.role] or 1)
			local v6 = emitter.bright * v4
			local v7

			if v4 < 1 then
				v7 = BubbleSetup.seq("lift", emitter.tBase, v4)
			else
				v7 = emitter.tBase
			end

			if v5 ~= emitter.lastRate then
				emitter.inst.Rate = v5
				emitter.lastRate = v5
			end

			if v6 ~= emitter.lastBright then
				emitter.inst.Brightness = v6
				emitter.lastBright = v6
			end

			if rawequal(v7, emitter.lastT) then
				continue
			end

			emitter.inst.Transparency = v7
			emitter.lastT = v7
		end

		for _, v3 in set.column do
			v3.inst.Brightness = v3.src.Brightness * tipAlpha * set.alpha.column
		end

		for _, light in set.lights do
			light.inst.Brightness = light.src.Brightness * tipAlpha * set.alpha.lights
		end
	end
end

function BubbleDriver:_stepPose(p: number): boolean
	if self.popT then
		self.popT += p
		local popT = self.popT
		self.tipAlpha = smoothstep(0, 0.05, popT)
		local v3 = clamp01((popT - 0.1) / 0.6)
		local v4

		if popT < 0.1 then
			v4 = 0
		else
			v4 = easeOutBack(v3) -- inferred equivalent call
		end

		self.p = v4
		self.colP = math.min(1, self.p)
		local v5 = clamp01(v3 / 0.6)
		self.popAlpha = 1 - (1 - v5) * (1 - v5)
		local set = self.sets[self.mode]

		if not self.ignited and popT > 0 then
			self.ignited = true
			self:_burst(set.named.LensFlare, 2)
			self:_burst(set.named.HotCore, 2)
		end

		if not self.primed and popT >= 0.1 then
			self.primed = true
			prime(set, true)
		end

		if popT >= 0.7 then
			self.popT = nil
			self.p = 1
			self.colP = 1
			self.popAlpha = 1
			self.tipAlpha = 1
		end

		self.dirty = true
	elseif self.breakT then
		self.breakT += p

		local breakPhase = math.min(self.breakPhase + 1, math.floor(self.breakT / 0.04) + 1)

		if #v < breakPhase then
			self.breakT = nil
			self:_startFade()
		elseif breakPhase ~= self.breakPhase then
			self.breakPhase = breakPhase
			local v3 = v[breakPhase]
			local breakFrom = self.breakFrom
			local popAlpha = breakFrom.pop * v3
			local tipAlpha = breakFrom.tip * v3
			self.popAlpha = popAlpha
			self.tipAlpha = tipAlpha
			self.fxDirty = true
		end
	end

	if not self.fadeT then
		return false
	end

	self.fadeT += p
	local v3 = clamp01(self.fadeT / 0.4)
	local fadeFrom = self.fadeFrom
	self.p = fadeFrom.p * (1 - v3 * v3)
	self.colP = self.p
	self.popAlpha = fadeFrom.pop * (1 - v3)
	self.tipAlpha = fadeFrom.tip * (1 - smoothstep(0.55, 1, v3))

	if v3 >= 1 then
		self.fadeT = nil
		self.p = 0
		self.colP = 0
		self.popAlpha = 0
		self.tipAlpha = 0
		BubbleSetup.apply(self, false)
		self:_fx()
		local onFaded = self.onFaded
		self.onFaded = nil

		if onFaded then
			onFaded()
		end

		return true
	end

	self.dirty = true

	return false
end

function BubbleDriver:_finishSwap()
	local swap = self.swap
	self.swap = nil
	swap.from.dead = true
	swap.from.model:Destroy()
	table.remove(self.zoneSets, table.find(self.zoneSets, swap.from))
	self.zones = swap.to

	for _, v3 in self.outgoing do
		v3.inst:Destroy()
	end

	table.clear(self.outgoing)
	self.dirty = true
end

function BubbleDriver:_swapRings()
	for _, set in self.sets do
		if not set.ready then
			continue
		end

		for _, emitter in set.emitters do
			local ringTexture = BubbleSetup.ringTexture(set, emitter.inst.Name, self.zones.name)

			if not (ringTexture and ringTexture ~= emitter.inst.Texture) then
				continue
			end

			if set.enabled then
				local inst = emitter.inst
				local archivable = inst.Archivable
				inst.Archivable = true
				local clone = inst:Clone()
				inst.Archivable = archivable
				clone.Archivable = archivable
				clone.Texture = ringTexture
				clone.Parent = inst.Parent
				clone:Emit((math.max(1, (math.floor(emitter.rate * clone.Lifetime.Max + 0.5)))))
				set.all[table.find(set.all, inst)] = clone
				emitter.inst = clone
				inst.Rate = 0
				table.insert(self.outgoing, { inst = inst, e = emitter, t = 0 })
			else
				emitter.inst.Texture = ringTexture
			end
		end
	end
end

function BubbleDriver:_stepRadius(p: number)
	local tween = self.tween

	if tween then
		tween.t += p
		local v3 = smoothstep(0, 1, clamp01(tween.t / 0.45))
		local v4 = lerp(tween.r0, tween.r1, v3)
		local tip = lerp(tween.tip0, tween.tip1, v3)
		self.R = v4
		self.tip = tip

		if tween.t >= 0.45 then
			self.tween = nil
		end

		self.dirty = true
	end

	if self.swapPending and self.next and self.next.ready then
		self.swapPending = false
		local nextNode = self.next
		self.next = nil
		nextNode.shown = true
		self.swap = { t = 0, front = 27.5, from = self.zones, to = nextNode }
		self.dirty = true
		self.rulesR = nil
		self:_prepare(self.afterSwap)
		self.afterSwap = nil
	end

	local swap = self.swap

	if swap then
		swap.t += p
		swap.front = lerp(27.5, 95, smoothstep(0, 0.45, swap.t))

		if not swap.rings and swap.t >= 0.225 then
			swap.rings = true
			self.zones = swap.to
			self:_swapRings()
			self.dirty = true
		end

		if swap.t >= 0.45 then
			self:_finishSwap()
		end
	end

	for i = #self.outgoing, 1, -1 do
		local v3 = self.outgoing[i]
		v3.t += p
		local v4 = (1 - smoothstep(0, 0.2, v3.t)) * self.popAlpha
		v3.inst.Brightness = v3.e.bright * v4
		v3.inst.Transparency = BubbleSetup.seq("lift", v3.e.tBase, v4)

		if not (v3.t >= 0.2) then
			continue
		end

		v3.inst:Destroy()
		table.remove(self.outgoing, i)
	end
end

function BubbleDriver:_stepSwitch(p: number)
	local switch = self.switch

	if not switch then
		return
	end

	switch.t += p
	local from = switch.from
	local to = switch.to
	local v3 = clamp01(switch.t / 0.55)
	local v4 = 1 - smoothstep(0, 0.16, v3)
	local v5 = smoothstep(0.1, 0.3, v3)

	for _, v6 in v2 do
		local alpha = from.alpha
		local alpha2 = to.alpha
		alpha[v6] = v4
		alpha2[v6] = v5
	end

	from.alpha.inner = 1 - smoothstep(0, 0.25, switch.t)

	switch.front = lerp(22, 98, smoothstep(0.1, 0.8, v3))

	if not switch.inner and v3 >= 0.3 then
		switch.inner = true
		local rate = from.rate
		local rate2 = to.rate
		rate.inner = 0
		rate2.inner = 1
		from.emitPulses = false
		prime(to, false)
	end

	local v6 = smoothstep(0.52, 0.79, v3)
	local alpha = from.alpha
	local alpha2 = to.alpha
	local rings = math.sqrt(1 - v6)
	local rings2 = math.sqrt(v6)
	alpha.rings = rings
	alpha2.rings = rings2

	if not switch.flourished and v3 >= 0.75 then
		switch.flourished = true
		to.emitPulses = true
		local cfg = to.cfg
		local t0 = self.t + 0.1 - cfg.RiseSeconds
		table.insert(to.pulses, {
			t0 = t0,
			flashed = false,
			gain = 1.3,
			amp = 0,
			center = 0
		})

		to.nextPulse = t0 + cfg.PeriodSeconds
	end

	if v3 >= 1 then
		self.switch = nil

		for k in to.alpha do
			to.alpha[k] = 1
		end

		to.rate.inner = 1
		from.rate.inner = 1
		from.emitPulses = true
		enable(from, false)
	end

	self.fxDirty = true
end

function BubbleDriver:_burst(instance, p: number, value: number?)
	if not instance then
		return
	end

	local v3 = math.ceil((instance:GetAttribute("EmitCount") or p) * (value or 1))
	local emitDelay = instance:GetAttribute("EmitDelay")

	if type(emitDelay) == "number" and emitDelay > 0 then
		table.insert(self.delayed, {
			at = self.t + emitDelay,
			inst = instance,
			n = v3
		})
	else
		self:_emit(instance, v3)
	end
end

function BubbleDriver:_emit(instance, p: number)
	instance:Emit(p)
	local emitDuration = instance:GetAttribute("EmitDuration")

	if type(emitDuration) == "number" and emitDuration > 0 then
		self.streams[instance] = self.t + emitDuration
		self.fxDirty = true
	end
end

local function stepPulses(object, state, flag: boolean)
	local cfg = state.cfg
	local t = object.t

	if flag then
		while state.nextPulse <= t do
			if state.emitPulses then
				object:_burst(state.named.RiseRing, 1)
			end

			table.insert(state.pulses, {
				t0 = state.nextPulse,
				flashed = false,
				gain = 1,
				amp = 0,
				center = 0
			})

			state.nextPulse += cfg.PeriodSeconds
		end
	end

	local v3 = 1
	local maxValue = 0
	local front = nil

	while v3 <= #state.pulses do
		local puls = state.pulses[v3]
		local v4 = t - puls.t0 - cfg.RiseSeconds
		local v5 = v4 < 0
		puls.amp = 0

		if v4 >= 0 then
			if not puls.flashed then
				puls.flashed = true

				if state.emitPulses then
					object:_burst(state.named.ImpactFlash, 1, puls.gain)
					object:_burst(state.named.SplashFlare, 1)
				end
			end

			maxValue = math.max(maxValue, puls.gain * math.exp(-v4 / 0.4))
			local v6 = v4 / cfg.SpreadRunSeconds

			if v6 <= 1.4 then
				front = v6
				v5 = true
			end

			local v7 = (v4 - cfg.WaveDelaySeconds) / cfg.WaveDescentSeconds
			v5 = v5 or v7 <= 1

			if v7 >= 0 and v7 <= 1 then
				puls.center = cfg.WaveThetaStartDeg + (cfg.WaveThetaEndDeg - cfg.WaveThetaStartDeg) * v7
				puls.amp = smoothstep(0, 0.1, v7) * (1 - 0.25 * v7) * (1 - smoothstep(0.85, 1, v7)) * math.min(puls.gain, 1.15)
			end
		end

		if v5 then
			v3 += 1
		else
			table.remove(state.pulses, v3)
		end
	end

	state.flash = maxValue
	state.front = front
end

local function zoneLook(data, zone)
	local cfg = data.cfg
	local v3 = zone.base[data.mode]
	local maxValue = 0

	for _, puls in data.pulses do
		if not (puls.amp > 0) then
			continue
		end

		local v4 = (zone.theta - puls.center) / data.sigma
		maxValue = math.max(maxValue, puls.amp * math.exp(-0.5 * v4 * v4))
	end

	local v4 = math.min(maxValue, 1)
	local v5 = math.round(v4 * cfg.WavePeakColorMix * 64)
	local v6 = v3.colors[v5]
	local v7 = v3.tints[v5]

	if not v6 then
		v6 = v3.color:Lerp(cfg.WavePeakColor, v5 / 64)
		v7 = v3.tint:Lerp(cfg.WavePeakTint, v5 / 64)
		local colors = v3.colors
		local tints = v3.tints
		colors[v5] = v6
		tints[v5] = v7
	end

	local v8 = cfg.WaveBaseEmissive * v3.mul * data.baseK
	return v8 + (data.peakE * v3.peakK - v8) * v4, v3.tr + (cfg.WavePeakTransparency - v3.tr) * v4, v6, v7
end

local function stepSpread(object, state, p: number, p2: number, p3: number)
	local cfg = state.cfg
	local v3 = object.popAlpha * state.alpha.streaks
	local spin = math.rad(state.spin)

	for _, streak in state.streaks do
		local v4

		if p3 > 0 then
			local v5 = (streak.phi - spin - p2 + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
			v4 = 1 - p3 * 0.97 * math.exp(-(v5 / 0.75) ^ 2)
		else
			v4 = 1
		end

		local v5 = streak.bright * (1 + cfg.SpreadFlash * state.flash) * v3 * v4

		if v5 ~= streak.lastBright then
			streak.inst.Brightness = v5
			streak.lastBright = v5
		end

		local streak2 = BubbleSetup.streak(streak.half, state.front)

		if rawequal(streak2, streak.lastT) then
			continue
		end

		streak.inst.Transparency = streak2
		streak.lastT = streak2
	end

	state.spin = (state.spin + cfg.SpreadSpinDeg * p) % 360
	state.spread.CFrame = object.spreadBase * CFrame.Angles(0, math.rad(state.spin), 0)
end

function BubbleDriver:Step(p: number)
	local lastTimeScale = not self.opts.timeScale and 1 or self.opts.timeScale()
	local v3 = p * lastTimeScale
	self.t += v3

	local lastTime = os.clock()

	while self.jobs[1] and os.clock() - lastTime < 0.0005 do
		table.remove(self.jobs, 1)()
	end

	for i = #self.delayed, 1, -1 do
		if not (self.t >= self.delayed[i].at) then
			continue
		end

		local v4 = table.remove(self.delayed, i)
		self:_emit(v4.inst, v4.n)
	end

	for k, stream in self.streams do
		if not (stream <= self.t) then
			continue
		end

		self.streams[k] = nil
		self.fxDirty = true
	end

	if self:_stepPose(v3) then
		return
	end

	self:_stepRadius(v3)
	self:_stepSwitch(v3)
	local popT = self.popT or self.tween or self.swap or self.switch or #self.outgoing > 0

	if self.dirty or self.moving and not popT then
		self.dirty = false
		BubbleSetup.apply(self, not popT)
		self.fxDirty = true
	end

	self.moving = popT

	if self.fxDirty then
		self.fxDirty = false
		self:_fx()
	end

	local set = self.sets[self.mode]
	local switch = self.switch
	local from = switch and switch.from

	if lastTimeScale ~= self.lastTimeScale then
		self.lastTimeScale = lastTimeScale

		for _, set2 in self.sets do
			for _, emitter in set2.emitters do
				emitter.inst.TimeScale = math.clamp(lastTimeScale, 0, 1)
			end

			for _, v4 in set2.column do
				v4.inst.TextureSpeed = v4.src.TextureSpeed * lastTimeScale
			end

			for _, streak in set2.streaks do
				streak.inst.TextureSpeed = streak.src.TextureSpeed * lastTimeScale
			end
		end
	end

	local v4

	if self.popT == nil and self.breakT == nil then
		v4 = self.fadeT == nil
	else
		v4 = false
	end

	stepPulses(self, set, v4)

	if from then
		stepPulses(self, from, v4)
	end

	local camera = self.opts.camera or workspace.CurrentCamera
	local position = camera and camera.CFrame.Position
	local position2 = self.pivotCF.Position
	local v5

	if position then
		local cfg = set.cfg
		local v6 = math.abs((position - position2).Magnitude - self.R)
		v5 = cfg.NearFadeMin + (1 - cfg.NearFadeMin) * smoothstep(0, cfg.NearFadeStuds, v6)
	else
		v5 = 1
	end

	local v6 = self.popAlpha * v5
	local swap = self.swap

	for _, zoneSet in self.zoneSets do
		if not zoneSet.shown then
			continue
		end

		local v7

		if swap == nil then
			v7 = false
		else
			v7 = zoneSet == swap.to
		end

		for _, zone in zoneSet.zones do
			local v8, v9, v10, emissiveTint = zoneLook(set, zone)
			local zoneColor = set.zoneColor
			local v11

			if swap then
				local v12

				if v7 then
					v12 = wipe(swap.front, 2.5, zone.theta) -- inferred equivalent call
				else
					v12 = 1 - wipe(swap.front - 2, 2.5, zone.theta) -- inferred equivalent call
				end

				v11 = v6 * v12
			else
				v11 = v6
			end

			if from then
				local v12 = wipe(switch.front, 6, zone.theta) -- inferred equivalent call
				local v13, v14, v15, v16 = zoneLook(from, zone)
				v8 = lerp(v13, v8, v12)
				v9 = lerp(v14, v9, v12)
				v10 = v15:Lerp(v10, v12)
				emissiveTint = v16:Lerp(emissiveTint, v12)

				if zoneColor and from.zoneColor then
					zoneColor = from.zoneColor:Lerp(zoneColor, v12)
				end
			end

			local v12 = 1 - (1 - v9) * v11

			if
				math.abs(v8 - zone.lastE) > 0.001
				or math.abs(v12 - zone.lastT) > 0.001
				or not rawequal(v10, zone.lastColor)
			then
				zone.lastE = v8
				zone.lastT = v12
				zone.lastColor = v10
				zone.sa.EmissiveStrength = v8
				zone.sa.Color = v10
				zone.sa.EmissiveTint = emissiveTint
				zone.part.Transparency = v12
			end

			if not zoneColor or rawequal(zoneColor, zone.lastPart) then
				continue
			end

			zone.lastPart = zoneColor
			zone.part.Color = zoneColor
		end
	end

	local v7, v8

	if position then
		local v9 = position - position2
		v7 = 1 - smoothstep(-0.1 * self.R, 0.5 * self.R, v9.Y - 0.99 * self.R * self.p)
		v8 = math.atan2(v9.Z, v9.X)
	else
		v8 = 0
		v7 = 0
	end

	self.colAngle = (self.colAngle + set.cfg.ColSpinDeg * v3) % 360
	self.parts.Col.part.CFrame = self.colBase * CFrame.Angles(0, math.rad(self.colAngle), 0)
	stepSpread(self, set, v3, v8, v7)

	if from then
		stepSpread(self, from, v3, v8, v7)
	end
end

function BubbleDriver.IsAttached(p): boolean
	return p.model.Parent ~= nil
end

function BubbleDriver:Destroy()
	self.jobs = {}
	self.model:Destroy()
end

return BubbleDriver