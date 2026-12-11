local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Path = require(script.Parent.Path)
local ExecutionerTiming = require(ReplicatedStorage.Shared.Modules.ExecutionerTiming)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local Sounds = require(script.Parent.Sounds)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

function Animator:_axeClearSounds()
	for _, axeSoundPool in self._axeSoundPools do
		for _, voice in axeSoundPool.Voices do
			voice.Pool:destroy()
			voice.Anchor:Destroy()
		end
	end

	table.clear(self._axeSoundPools)
	self._axeSoundSkin = nil
end

function Animator:_axePrepareSounds()
	if self._axeRemoved or self._axeSoundSkin == self.Model.Name then
		return
	end

	self:_axeClearSounds()
	self._axeSoundSkin = self.Model.Name
	local v = Sounds[self.Model.Name] or Sounds.Default

	for k, v2 in Sounds.Default do
		local v3 = v[k] or v2
		local v4 = {
			Voices = {},
			NextVoice = 1,
			Volume = v3.Volume,
			Pitch = v3.Pitch or v2.Pitch
		}

		self._axeSoundPools[k] = v4

		for _ = 1, 4 do
			local attachment = Instance.new("Attachment")
			attachment.Name = "Executioner" .. k .. "Sound"
			attachment.Parent = workspace.Terrain
			attachment.WorldPosition = self.Position
			local pool = SoundPool.new({
				id = v3.Id,
				parent = attachment,
				volume = v3.Volume,
				size = 1,
				audioGroup = "Towers",
				timeScaled = true
			})

			table.insert(v4.Voices, { Pool = pool, Anchor = attachment })
		end
	end
end

function Animator:_axePlaySound(p, worldPosition)
	if self._axeRemoved then
		return
	end

	if not worldPosition then
		local axeHandle = self:_axeHandle()

		if not axeHandle then
			return
		end

		worldPosition = axeHandle.Position
	end

	self:_axePrepareSounds()
	local axeSoundPool = self._axeSoundPools[p]
	local voice = axeSoundPool.Voices[axeSoundPool.NextVoice]
	axeSoundPool.NextVoice = axeSoundPool.NextVoice % #axeSoundPool.Voices + 1
	voice.Anchor.WorldPosition = worldPosition
	local pitch = axeSoundPool.Pitch
	local playbackSpeed = not pitch and 1 or random:NextNumber(pitch.Min, pitch.Max)
	voice.Pool:play({ playbackSpeed = playbackSpeed, volume = axeSoundPool.Volume })
end

local function cloneEffect(instance, cframe) -- 2 equivalent calls inferred from this helper
	local clone = instance:Clone()
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false
	clone.Transparency = 1
	clone:PivotTo(cframe)
	return clone
end

function Animator:_axeEffectTemplate(childName)
	local child = self._axeAssets and self._axeAssets:FindFirstChild(childName)

	if not child then
		return nil
	end

	for i = self.Upgrade or 0, 0, -1 do
		local child2 = child:FindFirstChild((tostring(i)))

		local part = child2 and (child2:FindFirstChild(self.Model.Name) or child2:FindFirstChild("Default"))

		if part and part:IsA("BasePart") then
			return part
		end
	end

	return nil
end

function Animator:_axeHandle()
	local weapon = self.Model:FindFirstChild("Weapon")
	return weapon and weapon:FindFirstChild("Handle") or self.Model:FindFirstChild("Handle")
end

function Animator:_axeShowHandle(p)
	local folder = self:_axeHandle()

	if not folder then
		return
	end

	local descendants = folder:GetDescendants()
	table.insert(descendants, folder)

	for _, part in descendants do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = p and 0 or 1
		end
	end
end

function Animator:CreateProjectile()
	if self._axeRemoved or not self._axeProjectileMaid then
		return
	end

	self:_axePrepareSounds()
	self._axeProjectileMaid:Sweep()
	self._axeProjectile = nil
	self._axeSpin = nil
	self._axeTrailColor = nil
	local part = self:_axeHandle()

	if not (part and part:IsA("BasePart")) then
		return
	end

	local executionerAxe = Instance.new("Model")
	executionerAxe.Name = "ExecutionerAxe"
	local handle = part:Clone()
	handle.Name = "Handle"
	handle.Transparency = 0
	handle.Parent = executionerAxe
	executionerAxe.PrimaryPart = handle

	for _, descendant in executionerAxe:GetDescendants() do
		if
			descendant:IsA("JointInstance")
			or descendant:IsA("WeldConstraint")
			or descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Sound")
		then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.LocalTransparencyModifier = 0
		elseif descendant:IsA("ParticleEmitter") then
			descendant.Enabled = false
		end
	end

	executionerAxe:PivotTo(self._axeFrame or part.CFrame)
	executionerAxe.Parent = workspace:FindFirstChild("Trash") or workspace
	self._axeProjectile = executionerAxe
	self._axeProjectileMaid:Mark(executionerAxe)
	self:_axeSetVisible(self._axeAirborne == true)
end

function Animator:_axeTintTrail()
	local axeSnapshot = self._axeSnapshot
	local axeTrailColor = self._axeTrailColor

	if not (self._axeSpin and axeSnapshot and axeTrailColor) then
		return
	end

	local colorChangingTrail = self._axeSpin:FindFirstChild("ColorChangingTrail", true)

	if not (colorChangingTrail and colorChangingTrail:IsA("Trail")) then
		return
	end

	local v = 1 - 0.8 ^ math.max(0, axeSnapshot.CompletedHits)
	local colorSequenceKeypoints = table.create(#axeTrailColor.Keypoints)

	for k, keypoint in axeTrailColor.Keypoints do
		colorSequenceKeypoints[k] = ColorSequenceKeypoint.new(
			keypoint.Time,
			keypoint.Value:Lerp(Color3.new(1, 0, 0), v)
		)
	end

	colorChangingTrail.Color = ColorSequence.new(colorSequenceKeypoints)
end

function Animator:_axeSetVisible(p)
	self._axeAirborne = p
	self:_axeShowHandle(not p)
	local axeProjectile = self._axeProjectile

	if not axeProjectile then
		return
	end

	if p and not self._axeSpin then
		local axeEffectTemplate = self:_axeEffectTemplate("AxeSpin")

		if axeEffectTemplate then
			local axeSpin = cloneEffect(axeEffectTemplate, self._axeVFXFrame or axeProjectile:GetPivot()) -- inferred equivalent call
			axeSpin.Name = "AxeSpin"

			axeSpin.Parent = axeProjectile.Parent
			self._axeProjectileMaid:Mark(axeSpin)
			self._axeSpin = axeSpin
			local colorChangingTrail = axeSpin:FindFirstChild("ColorChangingTrail", true)
			local axeTrailColor

			if colorChangingTrail and colorChangingTrail:IsA("Trail") then
				axeTrailColor = colorChangingTrail.Color
			end

			self._axeTrailColor = axeTrailColor
			self:_axeTintTrail()
		end
	elseif not p and self._axeSpin then
		self._axeProjectileMaid:Unmark(self._axeSpin)
		self._axeSpin:Destroy()
		self._axeSpin = nil
		self._axeTrailColor = nil
	end

	for _, descendant in axeProjectile:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = p and 0 or 1
		elseif descendant:IsA("Trail") or descendant:IsA("Light") then
			descendant.Enabled = p
		end
	end
end

function Animator:_axeBaseFrame(p)
	local axeSnapshot = self._axeSnapshot

	if not axeSnapshot then
		return nil
	end

	local activeCurve, v = Path.activeCurve(axeSnapshot.Curves, p)

	if not activeCurve then
		return nil
	end

	local evaluate, v2 = Path.evaluate(activeCurve, self._axePaths[v], p)
	local cframe = CFrame.lookAt(evaluate, evaluate + v2)
	local v3 = (p - axeSnapshot.Started) * 25.132741228718345
	return cframe * CFrame.Angles(0, v3, -1.5707963267948966), cframe
end

function Animator:_axeContactEffect(p, p2)
	if p2 - p.Time > 0.35 then
		return
	end

	self:_axePlaySound("Hit", p.Position)
	local axeEffectTemplate = self:_axeEffectTemplate("Impact")

	if axeEffectTemplate then
		local executionerImpact = cloneEffect(axeEffectTemplate, CFrame.new(p.Position)) -- inferred equivalent call
		executionerImpact.Name = "ExecutionerImpact"
		local maxValue = 0.1

		for _, emitter in executionerImpact:GetDescendants() do
			if not emitter:IsA("ParticleEmitter") then
				continue
			end

			emitter.Enabled = false
			emitter.TimeScale = math.clamp(GameState.TimeScale, 0, 1)
			maxValue = math.max(
				maxValue,
				(emitter:GetAttribute("EmitDelay") or 0) + (emitter:GetAttribute("EmitDuration") or 0) + emitter.Lifetime.Max
			)
		end

		executionerImpact.Parent = workspace:FindFirstChild("Trash") or workspace
		self._axeEffectsMaid:Mark(executionerImpact)
		table.insert(self._axeEffects, {
			Instance = executionerImpact,
			Expires = p2 + maxValue
		})
		EmitterManager.manualEmit(executionerImpact)
	else
		local axeProjectile = self._axeProjectile

		if not axeProjectile then
			return
		end

		local attachment = Instance.new("Attachment")
		attachment.Parent = workspace.Terrain
		attachment.WorldPosition = p.Position
		local max = 0.1

		for _, childName in { "DamageEmitter", "HitEmitter" } do
			local emitter = axeProjectile:FindFirstChild(childName, true)

			if not (emitter and emitter:IsA("ParticleEmitter")) then
				continue
			end

			local clone = emitter:Clone()
			clone.Enabled = false
			clone.Parent = attachment
			clone:Emit(childName == "DamageEmitter" and 5 or 1)
			max = math.max(max, clone.Lifetime.Max)
		end

		self._axeEffectsMaid:Mark(attachment)
		table.insert(self._axeEffects, {
			Instance = attachment,
			Expires = p2 + max
		})
	end
end

function Animator:_axeClearCurves()
	for _, axePath in self._axePaths do
		axePath:destroy()
	end

	self._axePaths = {}
	self._axeDebugMaid:Sweep()
end

function Animator:_axeDebugPaths()
	if self.Model:GetAttribute("ExecutionerDebugPath") ~= true then
		return
	end

	for k, axePath in self._axePaths do
		for i = 0, 20 do
			local executionerPathSample = Instance.new("Part")
			executionerPathSample.Name = "ExecutionerPathSample"
			executionerPathSample.Shape = Enum.PartType.Ball
			executionerPathSample.Size = Vector3.new(0.15, 0.15, 0.15)
			executionerPathSample.Anchored = true
			executionerPathSample.CanCollide = false
			executionerPathSample.CanTouch = false
			executionerPathSample.CanQuery = false
			executionerPathSample.Color = Color3.fromHSV(k * 0.13 % 1, 0.8, 1)
			executionerPathSample.Position = axePath:get(i / 20)
			executionerPathSample.Parent = workspace:FindFirstChild("Trash") or workspace
			self._axeDebugMaid:Mark(executionerPathSample)
		end
	end
end

function Animator:_axeReceive(axeSnapshot, p)
	if self._axeRemoved or not (axeSnapshot and Path.isNewer(axeSnapshot, self._axeSnapshot)) then
		return
	end

	local _axeSnapshot = self._axeSnapshot
	local axeFrame = self._axeFrame
	self:_axeClearCurves()
	self._axeSnapshot = axeSnapshot
	self._axeCorrection = nil

	for _, curve in axeSnapshot.Curves do
		table.insert(self._axePaths, Path.build(curve))
	end

	local axeCorrectionStarted = math.max(ServerTicks.getTime(), self._axeTime)
	local cframe = self:_axeBaseFrame(axeCorrectionStarted)

	if axeFrame and cframe and _axeSnapshot and _axeSnapshot.ThrowId == axeSnapshot.ThrowId then
		self._axeCorrection = cframe:ToObjectSpace(axeFrame)
		self._axeCorrectionStarted = axeCorrectionStarted
	end

	if not p and _axeSnapshot then
		local v = _axeSnapshot.ThrowId == axeSnapshot.ThrowId
		local v2 = axeSnapshot.Phase == "Flying" or axeSnapshot.Phase == "Returning"
		local v3 = _axeSnapshot.Phase == "Flying" or _axeSnapshot.Phase == "Returning"

		if axeSnapshot.Position == self.Position then
			if
				v2
				and (not v or _axeSnapshot.Phase == "Windup")
				and axeCorrectionStarted - (axeSnapshot.Started + Path.Windup) <= 0.35
			then
				self:_axePlaySound("Throw")
			elseif
				v
				and v3
				and axeSnapshot.Phase == "Catch"
				and axeCorrectionStarted - axeSnapshot.PhaseStarted <= 0.35
			then
				self:_axePlaySound("Catch")
			end
		end

		local v4 = (not _axeSnapshot or _axeSnapshot.ThrowId ~= axeSnapshot.ThrowId) and 0 or _axeSnapshot.CompletedHits

		for _, contact in axeSnapshot.Contacts do
			if v4 < contact.Id then
				self:_axeContactEffect(contact, axeCorrectionStarted)
			end
		end
	end

	self:_axeDebugPaths()
	self:_axeRender()
	self:_axeTintTrail()
end

function Animator:_axeAnimate(p, p2)
	local axeSnapshot = self._axeSnapshot
	local v = not (axeSnapshot and axeSnapshot.PhaseStarted) and 0 or math.max(0, p2 - axeSnapshot.PhaseStarted)

	local axeCatchSnapshot = self._axeCatchSnapshot

	if p == "Catch" then
		axeCatchSnapshot = axeSnapshot
	elseif p ~= "Cooldown" or axeCatchSnapshot and axeCatchSnapshot.ThrowId ~= axeSnapshot.ThrowId then
		axeCatchSnapshot = nil
	end

	self._axeCatchSnapshot = axeCatchSnapshot

	if p == "Cooldown" then
		if axeCatchSnapshot then
			v = math.max(0, p2 - axeCatchSnapshot.PhaseStarted)
		else
			v += Path.Catch
		end

		if v < ExecutionerTiming.CatchAnimation then
			p = "Catch"
		end
	end

	local v2

	if p == "Windup" then
		v2 = "Throw"
	elseif p == "Flying" or p == "Returning" then
		v2 = "Wait"
	else
		v2 = if p == "Catch" then "Catch" else nil
	end

	local axeAnimationName = v2
		and not (self.Animations.Throw and self.Animations.Wait and self.Animations.Catch)
		and "Fire"
		or v2

	if self._axeAnimationName ~= axeAnimationName then
		if self._axeTrack then
			self._axeTrack:Stop(0.05)
		end

		self._axeTrack = nil
		self._axeAnimationName = axeAnimationName
	end

	local axeTrack = self._axeTrack

	if axeAnimationName and not (axeTrack and axeTrack.IsPlaying) then
		axeTrack = self:Animate(axeAnimationName, { Speed = 0 }, { 0.05, 1, 0 })
		self._axeTrack = axeTrack
		self._axeReturnKeyframe = nil

		if axeTrack then
			axeTrack:SetAttribute("Speed", 0)
		end
	end

	if not axeTrack or axeTrack.Length <= 0 then
		return
	end

	local axeReturnKeyframe

	if axeAnimationName == "Fire" then
		axeReturnKeyframe = math.min(Path.Windup, axeTrack.Length - 0.01)

		if p == "Windup" then
			axeReturnKeyframe = math.min(axeReturnKeyframe, v)
		elseif p == "Catch" then
			if not self._axeReturnKeyframe then
				local success, result = pcall(function()
					return axeTrack:GetTimeOfKeyframe("Returned")
				end)

				if success then
					axeReturnKeyframe = result
				end

				self._axeReturnKeyframe = axeReturnKeyframe
			end

			axeReturnKeyframe = math.min(axeTrack.Length - 0.01, self._axeReturnKeyframe + v)
		end
	elseif axeAnimationName == "Wait" then
		axeReturnKeyframe = math.max(0, p2 - axeSnapshot.Started - Path.Windup) % axeTrack.Length
	else
		local v3

		if axeAnimationName == "Throw" then
			v3 = Path.Windup
		else
			v3 = ExecutionerTiming.CatchAnimation
		end

		axeReturnKeyframe = math.clamp(v / v3, 0, 1) * axeTrack.Length
	end

	axeTrack.TimePosition = math.clamp(axeReturnKeyframe, 0, (math.max(0, axeTrack.Length - 0.001)))
end

function Animator:_axeRender()
	if self._axeRemoved then
		return
	end

	local axeTime = math.max(ServerTicks.getTime(), self._axeTime)
	self._axeTime = axeTime
	local axeSnapshot = self._axeSnapshot
	local v = not axeSnapshot and "Idle" or axeSnapshot.Phase
	local axeBaseFrame, v2 = self:_axeBaseFrame(axeTime)
	local v3 = axeSnapshot and axeSnapshot.Curves[#axeSnapshot.Curves]
	local v4

	if axeBaseFrame == nil or v ~= "Flying" and v ~= "Returning" or axeSnapshot.Position ~= self.Position then
		v4 = false
	else
		v4 = axeTime < v3.StartTime + v3.Duration
	end

	if v4 then
		if self._axeCorrection then
			local v5 = math.clamp((axeTime - self._axeCorrectionStarted) / 0.1, 0, 1)
			axeBaseFrame *= self._axeCorrection:Lerp(CFrame.identity, v5)
		end

		self._axeFrame = axeBaseFrame
		self._axeVFXFrame = CFrame.new(axeBaseFrame.Position) * v2.Rotation

		if not self._axeProjectile then
			self:CreateProjectile()
		end

		if self._axeProjectile then
			self._axeProjectile:PivotTo(axeBaseFrame)
		end
	end

	if v4 ~= self._axeAirborne then
		self:_axeSetVisible(v4)
	end

	if v4 and self._axeSpin then
		self._axeSpin:PivotTo(self._axeVFXFrame)
	end

	if v == "Windup" and GameState.TimeScale > 0 then
		local target = self:FindTarget()

		if target and target.PrimaryPart then
			self:Face(target.PrimaryPart.Position)
		end
	end

	self:_axeAnimate(v, axeTime)

	if self._axeSpin then
		for _, emitter in self._axeSpin:GetDescendants() do
			if emitter:IsA("ParticleEmitter") then
				emitter.TimeScale = math.clamp(GameState.TimeScale, 0, 1)
			end
		end
	end

	for i = #self._axeEffects, 1, -1 do
		local axeEffect = self._axeEffects[i]

		if axeEffect.Expires <= axeTime then
			self._axeEffectsMaid:Unmark(axeEffect.Instance)
			axeEffect.Instance:Destroy()
			table.remove(self._axeEffects, i)
		else
			for _, emitter in axeEffect.Instance:GetDescendants() do
				if emitter:IsA("ParticleEmitter") then
					emitter.TimeScale = math.clamp(GameState.TimeScale, 0, 1)
				end
			end
		end
	end
end

function Animator:Initialize()
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	self._axeAssets = assets and assets:FindFirstChild("ExecutionerAssets")
	self._axeSoundPools = {}
	self._axePaths = {}
	self._axeEffects = {}
	self._axeTime = ServerTicks.getTime()
	self._axeProjectileMaid = Maid.new()
	self._axeEffectsMaid = Maid.new()
	self._axeDebugMaid = Maid.new()
	self.Maid:Mark(self._axeProjectileMaid)
	self.Maid:Mark(self._axeEffectsMaid)
	self.Maid:Mark(self._axeDebugMaid)

	self:CreateProjectile()
	self:_axeReceive(self.Replicator:Get("AxeThrow"), true)
	self.Maid:Mark(self.Replicator:GetStateChangedSignal("AxeThrow"):Connect(function(p)
		self:_axeReceive(p, false)
	end))
	self.Maid:Mark(self.OnUpgrade:Connect(function()
		self:CreateProjectile()

		if self._axeTrack then
			self._axeTrack:Stop(0)
			self._axeTrack = nil
		end

		self:_axeAnimate(not self._axeSnapshot and "Idle" or self._axeSnapshot.Phase, self._axeTime)
	end))
	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Position"):Connect(function()
		self._axeFrame = nil
		self._axeVFXFrame = nil
		self._axeCorrection = nil
		self:_axeSetVisible(false)
		self:_axeClearSounds()
		self:_axePrepareSounds()
		self._axeEffectsMaid:Sweep()
		self._axeEffects = {}
	end))
	self.Maid:Mark(RunService.RenderStepped:Connect(function()
		self:_axeRender()
	end))
	self.Maid:Mark(function()
		self._axeRemoved = true

		if self._axeTrack then
			self._axeTrack:Stop(0)
		end

		self:_axeClearCurves()
		self:_axeClearSounds()
		self:_axeShowHandle(true)
	end)
end

return Animator