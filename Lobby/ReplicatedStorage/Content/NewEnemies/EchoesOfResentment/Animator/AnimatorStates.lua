local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Effects = require(script.Parent.Effects)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Modules.Maid)
local Sounds = require(script.Parent.Sounds)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local random = Random.new()

local color = Color3.fromRGB(53, 134, 255)

local function createOrUpdateAOEIndicator(stateMaid, data)
	local id = data.id or HttpService:GenerateGUID(false)

	if not data.id then
		stateMaid:Mark(function()
			AreaIndicatorStore.remove(id)
		end)
	end

	local create = AreaIndicatorStore.create
	local v = {
		type = "full",
		radius = data.radius,
		tweenInfo = data.tweenInfo or TweenInfo.new(0.25),
		lifeTime = 0,
		color3 = 0,
		position = 0
	}
	local lifeTime

	if data.lifeTime then
		lifeTime = math.max(data.lifeTime - 0.25, 0)
	end

	v.lifeTime = lifeTime
	v.color3 = data.color
	v.position = data.position
	create(id, v)

	return id
end

return {
	{
		name = "Walk",
		onEnter = function() end,
		onLeave = function(object)
			if object and object:IsAlive() then
				object.stateMaid:Sweep()
			end
		end
	},
	{
		name = "RageMode",
		onEnter = function(_) end
	},
	{
		name = "CurseOfNight",
		onEnter = function(object, data)
			if not object._closeCurseCasting then
				object._closeCurseCasting = Effects.createCurseCasting(object.Model)
				object.Maid:Mark(object._closeCurseCasting)
			end

			local castDuration = object.Stats.Moveset.CurseOfNight.CastDuration
			object:_playAnimation("Curse", castDuration)
			local v = not (castDuration > 0) and 1 or 3 / castDuration
			EasySound.Play({
				id = Sounds.CurseCast.SoundId,
				name = "CurseCast",
				parent = object.Model.PrimaryPart,
				volume = Sounds.CurseCast.Volume,
				emitter = Sounds.CurseCast.Emitter,
				playbackSpeed = v * (1 + ((data.castIndex or 1) - 1) * 0.125),
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			if data.position and data.radius then
				object:Face(data.position, TweenInfo.new(0.5))

				createOrUpdateAOEIndicator(object.stateMaid, {
					color = color,
					lifeTime = castDuration,
					position = data.position,
					radius = data.radius,
					tweenInfo = TweenInfo.new(castDuration)
				})
			end
		end,
		onLeave = function(object)
			if object._stateManager:getState() ~= "CurseOfNight" and object._closeCurseCasting then
				object.Maid:Unmark(object._closeCurseCasting)
				object._closeCurseCasting()
				object._closeCurseCasting = nil
			end

			if object and object:IsAlive() then
				object.stateMaid:Sweep()
			end
		end
	},
	{
		name = "Moonfall",
		onEnter = function(object, p)
			local maxValue = 0

			for _, v in p.projectiles or {} do
				maxValue = math.max(maxValue, v.delay + v.timeToImpact)
			end

			object:_playAnimation("Moonfall", maxValue)
			local moonfallMotion = object.sounds.MoonfallMotion
			moonfallMotion.TimePosition = 0
			moonfallMotion:Play()
			object.stateMaid:Mark(function()
				moonfallMotion:Stop()
			end)
			local total = 0
			local v = {}
			local set = {}

			while total < maxValue + 1 and object:IsAlive() do
				for k, v2 in p.projectiles or {} do
					if not v[k] and v2.delay <= total then
						object.stateMaid:Mark(Effects.createMeteor(v2.position, v2.timeToImpact, total - v2.delay))

						v[k] = Effects.createMoonfallIndicator(
							object.stateMaid,
							v2.position,
							v2.radius,
							v2.timeToImpact - (total - v2.delay)
						)
					end

					if not v[k] or set[k] or not (v2.delay + v2.timeToImpact <= total) then
						continue
					end

					set[k] = true
					EasySound.Play({
						id = Sounds.MoonfallExplosion.SoundId,
						position = v2.position,
						name = "MoonfallExplosion",
						volume = Sounds.MoonfallExplosion.Volume,
						emitter = Sounds.MoonfallExplosion.Emitter,
						playbackSpeed = random:NextNumber(0.9, 1.15),
						destroyOnEnd = true,
						soundGroupName = "Enemies"
					})

					v[k](true)
				end

				total += RunService.Heartbeat:Wait() * GameState.TimeScale
			end
		end,
		onLeave = function(object)
			if object and object:IsAlive() then
				object.stateMaid:Sweep()
			end
		end
	},
	{
		name = "EyeOfTheEclipse",
		onEnter = function(object, p)
			local eyeOfTheEclipse = object.Stats.Moveset.EyeOfTheEclipse
			local castTime = eyeOfTheEclipse.CastTime
			local laserDuration = eyeOfTheEclipse.LaserDuration

			object:_playAnimation("EclipseWindup", castTime)
			local eyeOfTheEclipseMovement = object.sounds.EyeOfTheEclipseMovement
			eyeOfTheEclipseMovement.TimePosition = 0
			eyeOfTheEclipseMovement:Play()
			object.stateMaid:Mark(function()
				eyeOfTheEclipseMovement:Stop()
			end)
			object:Face(p.endPosition, TweenInfo.new(castTime))
			local eclipse = Effects.createEclipse(object.stateMaid, p.startPosition)
			eclipse.updateTarget(p.startPosition)

			TimescaleUtilities.Wait(castTime)

			if not object:IsAlive() then
				return
			end

			object:_playAnimation("EclipseCast", laserDuration + eyeOfTheEclipse.EndLag)
			eclipse.open()
			local total = 0

			while total < laserDuration and object:IsAlive() do
				total += RunService.Heartbeat:Wait() * GameState.TimeScale

				local value = TweenService:GetValue(
					math.clamp(total / laserDuration, 0, 1),
					Enum.EasingStyle.Sine,
					Enum.EasingDirection.Out
				)
				local lerped = p.startPosition:Lerp(p.endPosition, value)
				eclipse.updateTarget(lerped)
			end

			eclipse.close()
			TimescaleUtilities.Wait(eyeOfTheEclipse.EndLag)
		end,
		onLeave = function(object)
			if object and object:IsAlive() then
				object.stateMaid:Sweep()
			end
		end
	},
	{
		name = "Death",
		onEnter = function(object)
			object.stateMaid:Sweep()
			object:_playAnimation("Death", object.Stats.DeathDuration)
		end
	}
}