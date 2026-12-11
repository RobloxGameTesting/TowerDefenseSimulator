local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GlobalBus = require(ReplicatedStorage.Shared.Modules.GlobalBus)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local random = Random.new()
local v = false
local NarratorOverride = {}

function NarratorOverride.init(state)
	local function createSound(soundId: string) -- 9 equivalent calls inferred from this helper
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Volume = 1
		sound.Parent = state.Model.PrimaryPart
		sound.SoundGroup = SoundService:WaitForChild("Towers")
		return sound
	end

	EmitterManager.manualEmit(state.Model:WaitForChild("PlacementVFX"))
	local sound = createSound("rbxassetid://78101083824737") -- inferred equivalent call
	local sound2 = createSound("rbxassetid://131272723702316") -- inferred equivalent call
	local sound3 = createSound("rbxassetid://120421924590141") -- inferred equivalent call
	local sound4 = createSound("rbxassetid://114209212300693") -- inferred equivalent call
	local sound5 = createSound("rbxassetid://95770416886263") -- inferred equivalent call
	local sound6 = createSound("rbxassetid://117333368099188") -- inferred equivalent call
	local sound7 = createSound("rbxassetid://77491442289804") -- inferred equivalent call
	local sound8 = createSound("rbxassetid://129975062609136") -- inferred equivalent call
	state._backupSounds = { sound, sound2, sound3, sound4, sound5, sound6, sound7, sound8 }

	state._talkingSound = createSound("rbxassetid://139228198460919") -- inferred equivalent call

	GlobalBus.Connect("NarratorTalkingCrookBoss", function(p, p2)
		if state.Model == p then
			return
		end

		if math.random() < 0.43 and not v then
			v = true
			TimescaleUtilities.Wait(p2.TimeLength * 0.93)
			state._talkingSound:Play()
			task.wait(state._talkingSound.TimeLength)
			v = false
		end
	end)

	state.num = 1
end

function NarratorOverride.idle(p)
	if p._fireAnimation then
		p._fireAnimation:Stop(0.2)
		p._playingLoopedAnimation = false
	end
end

function NarratorOverride.fire(object, instance)
	if not object._ads then
		object._ads = true
		object._currentADS = object:_playAnimation("ADS")
	end

	if object._adsDelay then
		task.cancel(object._adsDelay)
	end

	object._adsDelay = task.spawn(function()
		object:Delay(1.5)
		object._ads = false
		object._currentADS:Stop()
		object:_playAnimation("ADS_TO_IDLE")

		if object._fireAnimation then
			object._fireAnimation:Stop()
			object._playingLoopedAnimation = false
		end
	end)

	if object:GetLevel() < 3 then
		object.Model.PrimaryPart.Shoot.PlaybackSpeed = random:NextNumber(0.9, 1.1)
		object.Model.PrimaryPart.Shoot:Play()

		local value = object.Model.Configuration.GunShoot.Value
		object:_playAnimation("Fire")
		EmitterManager.manualEmit(value)
		object:Bullet({
			Start = value.WorldPosition,
			End = instance.PrimaryPart.Position,
			Bullet = "NarratorBullet",
			Spread = 20,
			Speed = 140,
			NoColor = true,
			Reversed = true
		})
	elseif object:GetLevel() == 3 then
		if not object._playingLoopedAnimation then
			object._playingLoopedAnimation = true
			object._fireAnimation = object:_playAnimation("Fire")
		end

		local value = object.Model.Configuration.LeftyHandShoot.Value

		value.ShootMax.PlaybackSpeed = random:NextNumber(0.7, 1.1)
		value.ShootMax:Play()

		EmitterManager.manualEmit(value)

		object:Bullet({
			Start = value.WorldPosition,
			End = instance.PrimaryPart.Position,
			Bullet = "LeftyBullet",
			Spread = 20,
			Speed = 140,
			NoColor = true,
			Reversed = true
		})
	elseif object:GetLevel() == 4 then
		if not object._playingLoopedAnimation then
			object._playingLoopedAnimation = true
			object._fireAnimation = object:_playAnimation("Fire")
		end

		local value = object.Model.Configuration.LeftyHandShoot.Value
		local value2 = object.Model.Configuration.RightyHandShoot.Value

		value.ShootMax.PlaybackSpeed = random:NextNumber(0.7, 1.1)
		value.ShootMax:Play()

		value2.ShootMax.PlaybackSpeed = random:NextNumber(0.7, 1.1)
		value2.ShootMax:Play()

		EmitterManager.manualEmit(value)
		EmitterManager.manualEmit(value2)

		object:Bullet({
			Start = value.WorldPosition,
			End = instance.PrimaryPart.Position,
			Bullet = "LeftyBullet",
			Spread = 20,
			Speed = 140,
			NoColor = true,
			Reversed = true
		})

		object:Bullet({
			Start = value2.WorldPosition,
			End = instance.PrimaryPart.Position,
			Bullet = "RightyBullet",
			Spread = 20,
			Speed = 140,
			NoColor = true,
			Reversed = true
		})
	end
end

function NarratorOverride.backup(object)
	if object._fireAnimation then
		object._fireAnimation:Stop()
		object._playingLoopedAnimation = false
	end

	if object._ads then
		object:_playAnimation("SummonADS")
	else
		object:_playAnimation("SUMMON")
	end

	local backupSound = object._backupSounds[math.random(1, #object._backupSounds)]
	backupSound:Play()
	GlobalBus.Fire("NarratorTalkingCrookBoss", object.Model, backupSound)
end

return NarratorOverride