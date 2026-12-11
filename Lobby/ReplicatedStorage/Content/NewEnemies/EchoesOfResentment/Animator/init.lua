local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local AnimatorStates = require(script.AnimatorStates)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Effects = require(script.Effects)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Sounds = require(script.Sounds)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)

local v = {
	Curse = Enum.AnimationPriority.Action,
	Moonfall = Enum.AnimationPriority.Action,
	EclipseWindup = Enum.AnimationPriority.Action,
	EclipseCast = Enum.AnimationPriority.Action,
	Death = Enum.AnimationPriority.Action4
}

local Animator = {}
Animator.__index = Animator

function Animator:_playAnimation(p: string, p2: number?)
	local animation = self._animations[p]
	local v2 = animation:Play(0.1)

	if p2 and p2 > 0 and v2.Length > 0 then
		animation:ScaleAnimationToTime(p2)
	end

	if p ~= "Death" then
		self.stateMaid:Mark(function()
			animation:Stop(0.1)
		end)
	end

	return v2
end

function Animator:Initialize()
	self.stateMaid = Maid.new()
	self._curseVFX = {}
	local function cleanupCurseVFX() -- 1 equivalent call inferred from this helper
		for _, v2 in self._curseVFX do
			v2()
		end
	end
	self.Maid:Mark(cleanupCurseVFX)
	self.sounds = {}

	for _, name in { "MoonfallMotion", "EyeOfTheEclipseMovement" } do
		local sound = Sounds[name]
		local v2 = EasySound.Create({
			id = sound.SoundId,
			volume = sound.Volume,
			emitter = sound.Emitter,
			name = name,
			parent = self.Model.PrimaryPart,
			soundGroupName = "Enemies"
		})

		self.sounds[name] = v2
		self.Maid:Mark(function()
			EasySound.Destroy(v2)
		end)
	end

	self._animations = {}

	for _, animation in self.Model.Animations:GetChildren() do
		if animation:IsA("Animation") and animation.Name ~= "Walk" then
			self._animations[animation.Name] = Animation.new({
				Track = animation,
				Target = self.AnimationAnimator,
				Entity = self,
				Preload = true,
				Properties = { Looped = false, Priority = v[animation.Name] }
			})
		end
	end

	self._stateManager = StateManager.new({ cancelThreadsOnStateChange = true, entity = self })

	self._stateManager:addStates(AnimatorStates)
	self._stateManager:changeState("Walk")

	self.Executables = {
		CurseTarget = function(instance)
			if self._curseVFX[instance] or not (instance.Parent and instance.PrimaryPart) then
				return
			end

			local v2 = Effects.attachCurse(instance)
			EasySound.Play({
				id = Sounds.CurseOfNight.SoundId,
				volume = Sounds.CurseOfNight.Volume,
				emitter = Sounds.CurseOfNight.Emitter,
				name = "CurseOfNight",
				position = instance.PrimaryPart.Position,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			local destroyingConnection = nil
			local function cleanup(flag: boolean?) -- 1 equivalent call inferred from this helper
				self._curseVFX[instance] = nil
				destroyingConnection:Disconnect()
				v2(flag)
			end
			destroyingConnection = instance.Destroying:Once(function()
				cleanup(true) -- inferred equivalent call
			end)
			self._curseVFX[instance] = cleanup
		end,
		ChangeState = function(p: string, options)
			self._stateManager:changeState(p, options or {})
		end
	}

	self.OnDestroy:Connect(function()
		cleanupCurseVFX() -- inferred equivalent call

		if self._stateManager then
			self._stateManager:resetQueue()

			if self._stateManager:getState() ~= "Death" then
				self._stateManager:changeState("Death", {})
			end

			self._stateManager:Destroy()
			self._stateManager = nil
		end

		if self.stateMaid then
			self.stateMaid:Destroy()
			self.stateMaid = nil
		end
	end)
end

return Animator