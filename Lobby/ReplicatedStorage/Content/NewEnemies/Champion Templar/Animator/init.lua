local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local ChampionTemplarSounds = require(script.ChampionTemplarSounds)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)

local _ = { Minigun = "Minigun", Hammer = "Hammer" }

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model.Animations

	self.isDead = false
	self.animations = {}
	self.sounds = {}
	self.stateManager = StateManager.new()

	local ChampionTemplarAnimationStates = require(script:WaitForChild("ChampionTemplarAnimationStates"))
	self.stateManager:addStates(ChampionTemplarAnimationStates)

	for _, animation in animations:GetDescendants() do
		if not animation:IsA("Animation") then
			continue
		end

		local v = Animation.new({
			Track = animation,
			Target = self.Model.AnimationController.Animator,
			IgnorePriority = true,
			Preload = true,
			ShouldStopAtEnd = animation.Name:lower():find("death")
		})

		self.animations[animation.Name] = v
	end

	for k, championTemplarSound in ChampionTemplarSounds do
		local v = EasySound.Create({
			name = k,
			id = championTemplarSound,
			parent = self.Model.PrimaryPart,
			volume = 0.5,
			looped = k:lower():find("loop"),
			soundGroupName = "EnemyDeath"
		})

		self.sounds[k] = v
	end

	local configuration = self.Model:WaitForChild("Configuration")
	self.vfx = {
		hammerFront = configuration.VFXFront.Value,
		hammerBack1 = configuration.VFXBack1.Value,
		hammerBack2 = configuration.VFXBack2.Value,
		minigunShoot = configuration.VFXShoot.Value
	}

	self.animations.HammerWalk.Controller:GetMarkerReachedSignal("Step"):Connect(function()
		self.sounds.Step:Play()
	end)

	self.animations.MinigunWalk.Controller:GetMarkerReachedSignal("Step"):Connect(function()
		self.sounds.Step:Play()
	end)

	self:hammerEffects(false)

	if self.Replicator:Get("CurrentWeapon") == "Hammer" then
		self:setWeaponTransparency("Hammer", 0)
		self:setWeaponTransparency("Minigun", 1)
		self.stateManager:changeState("HammerWalk", self)
	else
		self:setWeaponTransparency("Hammer", 1)
		self:setWeaponTransparency("Minigun", 0)
		self.stateManager:changeState("MinigunWalk", self)
	end

	self.Executables = {
		ChangeState = function(p: string, ...)
			self.stateManager:changeState(p, self, ...)
		end
	}
end

function Animator:hammerEffects(flag: boolean)
	if self.vfx.hammerFront then
		EmitterManager.toggle(self.vfx.hammerFront, flag)
	end

	if self.vfx.hammerBack1 then
		EmitterManager.toggle(self.vfx.hammerBack1, flag)
	end

	if self.vfx.hammerBack2 then
		EmitterManager.toggle(self.vfx.hammerBack2, flag)
	end
end

function Animator.stopAllAnimations(p)
	for _, animation in p.animations do
		animation:Stop()
	end
end

function Animator:setWeaponTransparency(p: string, transparency: number)
	if p == "Minigun" then
		self.Model.MINIGUN.Transparency = transparency
	elseif p == "Hammer" then
		self.Model.HAMMER.Transparency = transparency
	end
end

function Animator.getCurrentWeapon(p)
	return p.Replicator:Get("CurrentWeapon")
end

return Animator