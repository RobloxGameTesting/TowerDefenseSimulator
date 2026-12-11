local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local AudioPreloader = require(ReplicatedStorage.Shared.Modules.AudioPreloader)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local PenumbraThrowEffects = require(script:WaitForChild("PenumbraThrowEffects"))
local Phase2Effects = require(script:WaitForChild("Phase2Effects"))
require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local SuperNovaEffects = require(script:WaitForChild("SuperNovaEffects"))
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
require(ReplicatedStorage.Client.Modules.TweenService)
local UmbraEffects = require(script:WaitForChild("UmbraEffects"))
local VfxTimeline = require(ReplicatedStorage.Client.Modules.VfxTimeline)

local Animator = {}
Animator.__index = Animator

local v = {
	"Shot of the Century",
	"Shot of the Century Loop",
	"Shot of the Century Fire",
	"Shot of the Century Interrupted",
	"Weighted Chains"
}

local function leaveBody(data, folder)
	folder.Name = data.Model.Name .. "Body"
	folder.Archivable = false
	folder:ScaleTo(data.Model:GetScale())
	folder:PivotTo(data.Model:GetPivot())

	if data.phase2Applied then
		Phase2Effects.transform(folder, 0)
	end

	local v2 = #data.Model:GetFullName() + 1
	local v3 = {}

	for _, descendant in data.Model:GetDescendants() do
		if descendant:IsA("Bone") then
			v3[descendant:GetFullName():sub(v2)] = descendant.Transform
		elseif descendant:IsA("BasePart") then
			v3[descendant:GetFullName():sub(v2)] = descendant.CFrame
		end
	end

	local v4 = #folder:GetFullName() + 1

	for _, descendant in folder:GetDescendants() do
		local cframe = v3[descendant:GetFullName():sub(v4)]

		if descendant:IsA("Bone") and cframe then
			descendant.CFrame *= cframe
		elseif descendant:IsA("BasePart") then
			if cframe then
				descendant.CFrame = cframe
			end

			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end

	folder.Parent = workspace:FindFirstChild("Trash") or workspace
	task.delay(1, folder.Destroy, folder)

	local death = data.sounds.Death

	if death and folder.PrimaryPart then
		local clone = death:Clone()
		clone.Parent = folder.PrimaryPart
		clone:Play()
	end
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	local archivable = self.Model.Archivable
	self.Model.Archivable = true
	local clone = self.Model:Clone()
	self.Model.Archivable = archivable

	self.OnDestroy:Connect(function()
		local v2 = self.Health <= 0 or self.stateManager and self.stateManager:getState() == "Death"

		if clone and v2 then
			leaveBody(self, clone)
		elseif clone then
			clone:Destroy()
		end

		clone = nil
	end)

	self.stateManager = StateManager.new()
	self.animations = {}
	self.sounds = {}

	for k, sound in self.Stats.Sounds do
		local sound2 = Instance.new("Sound")
		sound2.Name = k
		sound2.SoundId = "rbxassetid://" .. sound.id
		sound2.RollOffMaxDistance = self.Stats.SoundEmitter.RollOffMaxDistance
		sound2.RollOffMinDistance = self.Stats.SoundEmitter.RollOffMinDistance
		sound2.RollOffMode = self.Stats.SoundEmitter.RollOffMode
		sound2.Volume = sound.volume or self.Stats.SoundEmitter.Volume or 0.5
		sound2.Looped = sound.looped or false
		sound2.Parent = self.Model.PrimaryPart

		self.sounds[k] = sound2
	end

	for _, animation in animations:GetDescendants() do
		if not animation:IsA("Animation") then
			continue
		end

		local v2 = Animation.new({
			Track = animation,
			Target = animationController,
			IgnorePriority = true,
			Preload = true,
			Entity = { TimeScaled = true }
		})

		self.animations[animation.Name] = v2
	end

	local v2 = self.Stats.DefeatedAnimations[GameState.Difficulty] or self.Stats.DefeatedAnimations.Act4
	self.animations.Death = Animation.new({
		Id = v2.Id,
		Target = animationController,
		IgnorePriority = true,
		Preload = true,
		ShouldStopAtEnd = true,
		Entity = { TimeScaled = true }
	})

	VfxTimeline.preload("Umbra")
	local voices = {}

	for _, v3 in self.Stats.Phase2Switch.Dialogue or {} do
		table.insert(voices, v3.Voice)
	end

	AudioPreloader:queue(voices)
	local holdSounds = UmbraEffects.holdSounds()
	self.OnDestroy:Connect(holdSounds)

	local UmbraAnimatorStates = require(script:WaitForChild("UmbraAnimatorStates"))
	local umbraAnimatorStates = UmbraAnimatorStates(self)
	self.stateManager:addStates(umbraAnimatorStates)
	self.stateManager:changeState("Walk", self)

	self.arrowThrown = false
	local v3 = 0
	local function updateBow(p: number)
		local v4 = self.stateManager:getState() == "Death"

		for _, v5 in v do
			local animation = self.animations[v5]

			if animation and animation.Controller and animation.Controller.IsPlaying then
				v4 = true
				break
			end
		end

		local v5 = v3

		if not v4 then
			p = -p
		end

		v3 = math.clamp(v5 + p / 0.15, 0, 1)

		local bow = self.Model:FindFirstChild("Bow")
		local arrow = self.Model:FindFirstChild("Arrow")

		if bow and bow:IsA("BasePart") then
			bow.LocalTransparencyModifier = 1 - v3
		end

		if arrow and arrow:IsA("BasePart") then
			arrow.LocalTransparencyModifier = self.arrowThrown and 1 or 1 - v3
		end
	end
	updateBow(0)
	self.Maid:Mark(RunService.Heartbeat:Connect(updateBow))

	local function enterPhase2(flag: boolean) -- 2 equivalent calls inferred from this helper
		if self.phase2Applied then
			return
		end

		self.phase2Applied = true
		Phase2Effects.play(self, flag)
	end

	if self.Replicator:Get("Phase") == 2 then
		enterPhase2(true) -- inferred equivalent call
	end

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Phase"):Connect(function(p)
		if p == 2 then
			enterPhase2(self.Replicator:Get("Phase2Instant") == true) -- inferred equivalent call
		end
	end))

	self.Executables = {
		ChangeState = function(p: string, ...)
			self.stateManager:changeState(p, self, ...)
		end,
		["Super Nova Explode"] = function(items, p)
			for k in items do
				SuperNovaEffects.explode(p and p[k])
			end
		end,
		["Penumbra Throw"] = function()
			PenumbraThrowEffects.play(self)
		end,
		["Super Nova Defused"] = function(p: string)
			SuperNovaEffects.defuse(p)
		end
	}
end

function Animator.CreateAreaIndicator(_, data)
	local areaIndicator = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(areaIndicator, {
		type = data.angle < 360 and "normal" or "full",
		radius = data.radius,
		initialAngle = data.angle < 360 and 0 or false,
		desiredAngle = data.angle < 360 and data.angle,
		color3 = Color3.fromRGB(255, 0, 64),
		cframe = data.angle < 360 and data.cframe,
		position = data.angle == 360 and data.cframe.Position,
		tweenInfo = TweenInfo.new(0.25),
		lifeTime = data.openTime
	})

	TimescaleUtilities.Delay(data.openTime + 1, function()
		AreaIndicatorStore.remove(areaIndicator)
	end)

	return areaIndicator
end

function Animator.playAnimation(p, p2: string, value: number?, value2: number?)
	local animation = p.animations[p2]

	if animation then
		animation:Play(value or 0.2, 1, value2 or 1)
	end

	return animation
end

function Animator.stopAllAnimations(p)
	for _, animation in p.animations do
		animation:Stop()
	end
end

function Animator.playSound(p, p2: string)
	local sound = p.sounds[p2]

	if sound then
		sound:Play()
	end
end

function Animator.stopAllSounds(p)
	UmbraEffects.stopAllSounds()

	for _, sound in p.sounds do
		sound:Stop()
	end
end

function Animator.stopSound(p, p2: string)
	local sound = p.sounds[p2]

	if sound then
		sound:Stop()
	end
end

return Animator