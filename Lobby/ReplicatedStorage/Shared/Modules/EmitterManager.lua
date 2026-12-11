local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterUtil = require(ReplicatedStorage.Shared.Modules.EmitterUtil)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local EmitterManager = {}

local v = {}
local random = Random.new()
local v2 = true

local v3 = { Critical = true, GameplayCritical = true, Telegraph = true }

local v4 = {
	FlashBang = true,
	Freeze = true,
	HandDie = true,
	HandKill = true,
	Nuke = true
}

local v5 = {
	"boss",
	"indicator",
	"range",
	"reticle",
	"stun",
	"target",
	"targeting",
	"telegraph",
	"warning"
}

local v6 = {
	emitRequests = 0,
	emitFired = 0,
	emitSkipped = 0,
	emitMerged = 0,
	emitCapped = 0,
	manualRequests = 0,
	manualSkipped = 0,
	manualParticlesRequested = 0,
	manualParticlesEmitted = 0,
	pendingPeak = 0
}

local clone = table.clone(v6)

local function bumpStat(p: string, value: number?) -- 20 equivalent calls inferred from this helper
	v6[p] = (v6[p] or 0) + (value or 1)
end

local function publishStats()
	clone = table.clone(v6)

	Scheduler.customProfile("VFX Emit Requests", v6.emitRequests)
	Scheduler.customProfile("VFX Emit Fired", v6.emitFired)
	Scheduler.customProfile("VFX Emit Skipped", v6.emitSkipped)
	Scheduler.customProfile("VFX Cluster Merged", v6.emitMerged)
	Scheduler.customProfile("VFX Cluster Capped", v6.emitCapped)
	Scheduler.customProfile("VFX Manual Requests", v6.manualRequests)
	Scheduler.customProfile("VFX Manual Particles", v6.manualParticlesEmitted)
	Scheduler.customProfile("VFX Pending Peak", v6.pendingPeak)

	for k in v6 do
		v6[k] = 0
	end
end

local total = 0
Scheduler.add("VFXEmitterStats", RunService.Heartbeat, function(p: number)
	total += p

	if total < 0.5 then
		return
	end

	total = 0
	publishStats()
end)

function EmitterManager.getDebugStats()
	return table.clone(clone)
end

local v7 = nil

local v8 = nil

function EmitterManager.setManualEmitFilter(callback)
	v7 = callback
end

function EmitterManager.setOneShotEmitFilter(callback)
	v8 = callback
end

local function getManualEmitMultiplier(p) -- 1 equivalent call inferred from this helper
	if v7 then
		return (v7(p))
	end

	return 1
end

if not RunService:IsServer() then
	local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)

	v2 = SettingsController.Game:Get("HQ Effects")
	SettingsController.Game:On("HQ Effects", function(p)
		v2 = p
	end)
end

local function getEmitterWorldPos(obj) -- 1 equivalent call inferred from this helper
	local parent = obj.Parent

	if not parent then
		return Vector3.new(0, 0, 0)
	end

	if parent:IsA("Attachment") then
		return parent.WorldPosition
	end

	if parent:IsA("BasePart") then
		return parent.Position
	end

	return Vector3.new(0, 0, 0)
end

local v9 = {}

local v10 = { ParticleEmitter = true, Beam = true, Trail = true, Sound = true }

local function buildManualEmitData(folder)
	local manualEmitData = {}

	for _, sound in { folder, unpack(folder:GetDescendants()) } do
		if v10[sound.ClassName] then
			table.insert(manualEmitData, {
				obj = sound,
				emitDelay = sound:GetAttribute(sound:IsA("Sound") and "Delay" or "EmitDelay") or 0,
				emitCount = sound:GetAttribute("EmitCount") or 0,
				emitDuration = sound:GetAttribute("EmitDuration") or 0
			})
		end
	end

	return manualEmitData
end

local function getManualEmitData(instance)
	local v11 = v9[instance]

	if v11 then
		return v11.instances
	end

	local manualEmitData = buildManualEmitData(instance)
	local v12 = { instances = manualEmitData, conns = {} }

	local function invalidate()
		if v9[instance] then
			for _, conn in v9[instance].conns do
				conn:Disconnect()
			end

			v9[instance] = nil
		end
	end

	table.insert(v12.conns, instance.Destroying:Once(invalidate))
	table.insert(v12.conns, instance.DescendantAdded:Connect(invalidate))
	table.insert(v12.conns, instance.DescendantRemoving:Connect(invalidate))

	v9[instance] = v12
	return manualEmitData
end

function EmitterManager:emitParticle(value: number, p)
	bumpStat("manualRequests") -- inferred equivalent call
	bumpStat("manualParticlesRequested", value) -- inferred equivalent call

	if not v2 then
		bumpStat("manualSkipped") -- inferred equivalent call
		return
	end

	local v11 = not v7 and 1 or v7(p or self)

	if v11 <= 0 then
		bumpStat("manualSkipped") -- inferred equivalent call
		return
	end

	local v12 = math.round(value * v11)
	bumpStat("manualParticlesEmitted", v12) -- inferred equivalent call

	if v12 <= 0 then
		bumpStat("manualSkipped") -- inferred equivalent call
	else
		self:Emit(v12)
	end
end

function EmitterManager.manualEmit(p, className: string?)
	bumpStat("manualRequests") -- inferred equivalent call

	if not v2 then
		bumpStat("manualSkipped") -- inferred equivalent call
		return
	end

	local manualEmitMultiplier = getManualEmitMultiplier(p) -- inferred equivalent call

	if manualEmitMultiplier <= 0 then
		bumpStat("manualSkipped") -- inferred equivalent call
		return
	end

	local manualEmitData = getManualEmitData(p)

	local function emit(data)
		local obj = data.obj
		local emitDelay = data.emitDelay
		local v11 = math.round(data.emitCount * manualEmitMultiplier)
		local emitDuration = data.emitDuration
		bumpStat("manualParticlesRequested", data.emitCount) -- inferred equivalent call
		bumpStat("manualParticlesEmitted", v11) -- inferred equivalent call

		local function doEmit()
			if obj:IsA("ParticleEmitter") then
				obj:Emit(v11)
			end

			if obj:IsA("Sound") then
				EasySound.Play({
					id = obj.SoundId,
					parent = obj.Parent,
					volume = obj.Volume,
					playbackSpeed = obj.PlaybackSpeed * random:NextNumber(0.9, 1.1),
					soundGroupName = "Towers",
					destroyOnEnd = true
				})
			elseif emitDuration > 0 then
				task.defer(function()
					obj.Enabled = true
					task.wait(emitDuration)
					obj.Enabled = false
				end)
			end
		end

		if emitDelay > 0 then
			task.delay(emitDelay, doEmit)
		else
			doEmit()
		end
	end

	local v11 = {}

	for _, v12 in manualEmitData do
		local obj = v12.obj

		if not (not className or obj:IsA(className)) then
			continue
		end

		if obj:IsA("ParticleEmitter") then
			local emitterWorldPos = getEmitterWorldPos(obj) -- inferred equivalent call
			local texture = obj.Texture
			local v13 = false

			for _, v14 in v11 do
				if v14.texture == texture and (v14.pos - emitterWorldPos).Magnitude < 3 then
					v14.emitCount += v12.emitCount
					v13 = true
					break
				end
			end

			if not v13 then
				table.insert(v11, {
					emitter = obj,
					pos = emitterWorldPos,
					texture = texture,
					emitCount = v12.emitCount,
					emitDelay = v12.emitDelay,
					emitDuration = v12.emitDuration
				})
			end
		else
			emit(v12)
		end
	end

	for _, v12 in v11 do
		local v13 = math.round(v12.emitCount * manualEmitMultiplier)
		local emitter = v12.emitter
		local emitDelay = v12.emitDelay
		local emitDuration = v12.emitDuration
		bumpStat("manualParticlesRequested", v12.emitCount) -- inferred equivalent call
		bumpStat("manualParticlesEmitted", v13) -- inferred equivalent call

		local function doGroupEmit() -- 1 equivalent call inferred from this helper
			emitter:Emit(v13)

			if emitDuration > 0 then
				task.defer(function()
					emitter.Enabled = true
					task.wait(emitDuration)
					emitter.Enabled = false
				end)
			end
		end

		if emitDelay > 0 then
			task.delay(emitDelay, doGroupEmit)
		else
			doGroupEmit() -- inferred equivalent call
		end
	end
end

local function mergeEmitterProperties(emitter, emitter2, mergeCount: number)
	local v11 = 1 / mergeCount

	local function blendNumberSequence(p: string) -- 2 equivalent calls inferred from this helper
		local v12 = emitter[p]
		local v13 = emitter2[p]
		emitter[p] = EmitterUtil.averageNumberSequence(v12, v13, v11)
	end

	local function blendColorSequence(p: string) -- 1 equivalent call inferred from this helper
		local v12 = emitter[p]
		local v13 = emitter2[p]
		emitter[p] = EmitterUtil.averageColorSequence(v12, v13, v11)
	end

	local function blendNumberRange(p: string) -- 4 equivalent calls inferred from this helper
		local v12 = emitter[p]
		local v13 = emitter2[p]
		emitter[p] = NumberRange.new(v12.Min + (v13.Min - v12.Min) * v11, v12.Max + (v13.Max - v12.Max) * v11)
	end

	local function blendNumber(p: string)
		local v12 = emitter[p]
		emitter[p] = v12 + (emitter2[p] - v12) * v11
	end

	blendNumberSequence("Size") -- inferred equivalent call
	blendColorSequence("Color") -- inferred equivalent call
	blendNumberSequence("Transparency") -- inferred equivalent call
	blendNumberRange("Lifetime") -- inferred equivalent call
	blendNumberRange("Speed") -- inferred equivalent call
	local lightEmission = emitter.LightEmission
	emitter.LightEmission = lightEmission + (emitter2.LightEmission - lightEmission) * v11
	local lightInfluence = emitter.LightInfluence
	emitter.LightInfluence = lightInfluence + (emitter2.LightInfluence - lightInfluence) * v11
	blendNumberRange("RotSpeed") -- inferred equivalent call
	blendNumberRange("Rotation") -- inferred equivalent call
end

local function readAttribute(instance, items, attributeName: string)
	if instance then
		local attribute = instance:GetAttribute(attributeName)

		if attribute ~= nil then
			return attribute
		end
	end

	for _, item in items do
		local attribute = item:GetAttribute(attributeName)

		if attribute ~= nil then
			return attribute
		end
	end

	return nil
end

function EmitterManager.register(p: string, items, p2)
	local attachment = Instance.new("Attachment")

	local allowCluster = readAttribute(p2, items, "AllowCluster")
	local v11 = readAttribute(p2, items, "NoCluster")
	local clusterRadius = readAttribute(p2, items, "ClusterRadius")
	local maxClusterAmount = readAttribute(p2, items, "MaxClusterAmount")
	local priority = readAttribute(p2, items, "VFXPriority") or readAttribute(p2, items, "Priority")

	if allowCluster == nil and typeof(v11) == "boolean" then
		allowCluster = not v11
	end

	if typeof(allowCluster) ~= "boolean" then
		allowCluster = nil
	end

	if typeof(clusterRadius) ~= "number" then
		clusterRadius = nil
	end

	if typeof(maxClusterAmount) ~= "number" then
		maxClusterAmount = nil
	end

	if typeof(priority) ~= "string" then
		priority = nil
	end

	local v12 = {
		attachment = attachment,
		originalRadius = 1,
		allowCluster = allowCluster,
		clusterRadius = clusterRadius,
		maxClusterAmount = maxClusterAmount,
		priority = priority,
		emitters = {},
		emitterData = {},
		soundData = {}
	}

	local v13 = {}

	for _, item in items do
		local radius = item:GetAttribute("Radius")
		local attachment2 = Instance.new("Attachment")
		attachment2.CFrame = item.CFrame

		if radius then
			v12.originalRadius = radius
		end

		for _, child in item:GetChildren() do
			if child:IsA("ParticleEmitter") then
				local clone2 = child:Clone()
				clone2.Enabled = false
				clone2.Parent = attachment2

				table.insert(v13, {
					emitter = clone2,
					emitDelay = child:GetAttribute("EmitDelay"),
					emitDuration = child:GetAttribute("EmitDuration"),
					emitCount = child:GetAttribute("EmitCount") or 1,
					attachment = attachment2
				})
			elseif child:IsA("Sound") then
				table.insert(v12.soundData, { sound = child, attachment = attachment2 })
			end
		end

		attachment2.Parent = attachment
	end

	local v14 = {}

	for _, v15 in v13 do
		local texture = v15.emitter.Texture

		if v14[texture] then
			local v16 = v14[texture]
			v16.mergeCount += 1

			v16.emitCount += v15.emitCount
			v16.emitter.Rate += v15.emitter.Rate

			mergeEmitterProperties(v16.emitter, v15.emitter, v16.mergeCount)

			v15.emitter:Destroy()
		else
			v14[texture] = {
				emitter = v15.emitter,
				emitCount = v15.emitCount,
				emitDelay = v15.emitDelay,
				emitDuration = v15.emitDuration,
				mergeCount = 1
			}
		end
	end

	for _, v15 in v14 do
		table.insert(v12.emitters, v15.emitter)
		table.insert(v12.emitterData, {
			emitter = v15.emitter,
			emitDelay = v15.emitDelay,
			emitDuration = v15.emitDuration,
			emitCount = v15.emitCount
		})
	end

	attachment.Name = `{p}Effect`
	attachment.Parent = workspace.Terrain
	v[p] = v12
end

local v11 = {}

local v12 = false

local function fireEmitDirect(p: string, worldCFrame: CFrame, p2: number?, value: number, flag: boolean?, _: string?)
	local v13 = value or 1

	local v14 = v[p]

	if v14 then
		if p2 and v14.originalRadius ~= nil then
			local v15 = p2 / v14.originalRadius
			EmitterUtil:scaleEmitter(v14.emitters, v15, true)
		end

		v14.attachment.WorldCFrame = worldCFrame

		for _, v15 in ipairs(v14.emitterData) do
			local v16 = v15.emitCount * v13
			local emitDuration = v15.emitDuration or 0
			local emitDelay = v15.emitDelay or 0

			local function runEmitter()
				v15.emitter:Emit(v16)

				if emitDuration > 0 then
					v15.emitter.Enabled = true

					TimescaleUtilities.Delay(v15.emitDuration, function()
						v15.emitter.Enabled = false
					end)
				end
			end

			if emitDelay > 0 then
				TimescaleUtilities.Delay(v15.emitDelay, runEmitter)
			else
				v15.emitter:Emit(v16)

				if emitDuration > 0 then
					v15.emitter.Enabled = true

					TimescaleUtilities.Delay(v15.emitDuration, function()
						v15.emitter.Enabled = false
					end)
				end
			end
		end

		if flag or flag == nil then
			for _, v15 in ipairs(v14.soundData) do
				EasySound.Play({
					id = v15.sound.SoundId,
					parent = v15.attachment,
					volume = v15.sound.Volume,
					destroyOnEnd = true,
					audioGroup = "Towers",
					playbackSpeed = random:NextNumber(0.9, 1.1)
				})
			end
		end
	else
		warn("EmitterManager: Emitter " .. p .. " does not exist")
	end
end

local function priorityIsCritical(priority: string?): boolean -- 2 equivalent calls inferred from this helper
	return priority ~= nil and v3[priority] == true
end

local function nameLooksCritical(value: string): boolean
	if v4[value] then
		return true
	end

	local v13 = string.lower(value)

	for _, v14 in v5 do
		if string.find(v13, v14, 1, true) then
			return true
		end
	end

	return false
end

local function isCriticalEmit(p: string, p2)
	local v13 = v[p]
	local priority

	if p2 then
		priority = p2.priority
	end

	local priority2

	if v13 then
		priority2 = v13.priority
	end

	if priorityIsCritical(priority) then -- inferred equivalent call
		return true
	end

	if not priorityIsCritical(priority2) then -- inferred equivalent call
		if p2 and p2.allowCluster == false or v13 and v13.allowCluster == false then
			return true
		end

		return (not p2 or p2.allowCluster ~= true) and (not v13 or v13.allowCluster ~= true) and nameLooksCritical(p)
	end

	return true
end

local function getClusterPolicy(name: string, cframe: CFrame, options)
	if isCriticalEmit(name, options) then
		return { canMerge = false, radius = 0, maxAmount = 1e999 }
	end

	local v13 = v[name]
	local maxClusterAmount

	if options and options.maxClusterAmount ~= nil then
		maxClusterAmount = options.maxClusterAmount
	elseif v13 then
		maxClusterAmount = v13.maxClusterAmount
	end

	if options and options.clusterRadius then
		return {
			canMerge = true,
			radius = options.clusterRadius,
			maxAmount = maxClusterAmount or 1e999
		}
	end

	if v13 and v13.clusterRadius then
		return {
			canMerge = true,
			radius = v13.clusterRadius,
			maxAmount = maxClusterAmount or 1e999
		}
	end

	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return {
			canMerge = true,
			radius = 2.5,
			maxAmount = maxClusterAmount or 5
		}
	end

	local magnitude = (currentCamera.CFrame.Position - cframe.Position).Magnitude

	if magnitude <= 16 then
		return {
			canMerge = true,
			radius = 0.5,
			maxAmount = maxClusterAmount or 1e999
		}
	end

	if magnitude <= 32 then
		return {
			canMerge = true,
			radius = 2.5,
			maxAmount = maxClusterAmount or 5
		}
	end

	return {
		canMerge = true,
		radius = 5,
		maxAmount = maxClusterAmount or 2
	}
end

local function radiiCompatible(radius: number?, radius2: number?): boolean -- 1 equivalent call inferred from this helper
	if radius == radius2 then
		return true
	end

	if radius == nil or radius2 == nil then
		return false
	end

	return math.abs(radius - radius2) <= math.max(0.5, math.max(radius, radius2) * 0.15)
end

local function canMergePending(data, data2): boolean
	if
		data.name ~= data2.name
		or (data.playSound ~= data2.playSound or data.soundGroupName ~= data2.soundGroupName)
		or not radiiCompatible(data.radius, data2.radius) -- inferred equivalent call
	then
		return false
	end

	if isCriticalEmit(data.name, data.options) or isCriticalEmit(data2.name, data2.options) then
		return false
	end

	local clusterPolicy = getClusterPolicy(data.name, data.cframe, data.options)
	local clusterPolicy2 = getClusterPolicy(data2.name, data2.cframe, data2.options)

	if clusterPolicy.canMerge and clusterPolicy2.canMerge then
		return math.min(clusterPolicy.radius, clusterPolicy2.radius) >= (data.cframe.Position - data2.cframe.Position).Magnitude
	end

	return false
end

local function flushPendingEmits()
	v12 = false

	if #v11 == 0 then
		return
	end

	local v13 = {}

	for _, v14 in v11 do
		local v15 = false

		for _, v16 in v13 do
			if canMergePending(v16, v14) then
				v16.amountMultiplier += v14.amountMultiplier
				bumpStat("emitMerged") -- inferred equivalent call
				v15 = true
				break
			end
		end

		if not v15 then
			table.insert(v13, {
				name = v14.name,
				cframe = v14.cframe,
				radius = v14.radius,
				amountMultiplier = v14.amountMultiplier,
				playSound = v14.playSound,
				soundGroupName = v14.soundGroupName,
				options = v14.options
			})
		end
	end

	table.clear(v11)

	for _, v14 in v13 do
		local v15 = v14.amountMultiplier
		local clusterPolicy = getClusterPolicy(v14.name, v14.cframe, v14.options)

		if clusterPolicy.maxAmount < v15 then
			v15 = clusterPolicy.maxAmount
			bumpStat("emitCapped") -- inferred equivalent call
		end

		if v8 and not isCriticalEmit(v14.name, v14.options) then
			v15 *= v8(v14.cframe.Position)
		end

		if v15 <= 0 then
			bumpStat("emitSkipped") -- inferred equivalent call
		else
			bumpStat("emitFired") -- inferred equivalent call
			fireEmitDirect(v14.name, v14.cframe, v14.radius, v15, v14.playSound, v14.soundGroupName)
		end
	end
end

function EmitterManager:Emit(cframe: CFrame, radius: number?, value: number?, playSound: boolean?, soundGroupName: string?, options)
	bumpStat("emitRequests") -- inferred equivalent call

	if not v2 then
		bumpStat("emitSkipped") -- inferred equivalent call
		return
	end

	local amountMultiplier = value or 1

	if RunService:IsServer() then
		bumpStat("emitFired") -- inferred equivalent call
		fireEmitDirect(self, cframe, radius, amountMultiplier, playSound, soundGroupName)
	else
		table.insert(v11, {
			name = self,
			cframe = cframe,
			radius = radius,
			amountMultiplier = amountMultiplier,
			playSound = playSound,
			soundGroupName = soundGroupName,
			options = options
		})

		if #v11 > v6.pendingPeak then
			v6.pendingPeak = #v11
		end

		if not v12 then
			v12 = true
			task.defer(flushPendingEmits)
		end
	end
end

function EmitterManager.toggle(folder, enabled: boolean, className: string?)
	local function toggleInstance(effect)
		if
			className and not effect:IsA(className)
			or not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail"))
		then
			return
		end

		local delay = effect:GetAttribute("Delay")

		if enabled and delay and delay > 0 then
			TimescaleUtilities.Delay(delay, function()
				effect.Enabled = enabled
			end)
		else
			effect.Enabled = enabled
		end
	end

	toggleInstance(folder)

	for _, descendant in folder:GetDescendants() do
		toggleInstance(descendant)
	end
end

for _, child in ReplicatedStorage.Assets.Effects.SingleEmit:GetChildren() do
	local name = child.Name
	local attachments = {}

	for _, attachment in child:GetChildren() do
		if attachment:IsA("Attachment") then
			table.insert(attachments, attachment)
		end
	end

	EmitterManager.register(name, attachments, child)
end

return EmitterManager