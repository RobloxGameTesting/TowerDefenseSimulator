local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local VoidCasterEffects = require(script.Parent.VoidCasterEffects)

return {
	{
		name = "Walking",
		onEnter = function(p)
			return { p }
		end
	},
	{
		name = "Summoning",
		onEnter = function(object, _: Vector3?)
			object._animations.Summon:Play()
			object:_playSound("Summon")

			EmitterManager.toggle(object.Model.Summon, true, "ParticleEmitter")

			return { object }
		end,
		onLeave = function(p)
			EmitterManager.toggle(p.Model.Summon, false, "ParticleEmitter")
		end
	},
	{
		name = "ShieldCasting",
		onEnter = function(object)
			EmitterManager.manualEmit(object.Model.Cast)

			object:_playSound("Regen")

			EmitterManager.toggle(object.Model.ShieldStaff.Value, true, "ParticleEmitter")
			EmitterManager.toggle(object.Model.ShieldStaff.Value, true, "Trail")

			object._animations.ShieldCast:Play()

			object:Delay(0.5, function()
				EmitterManager.manualEmit(object.Model.ShieldVFX)
			end)

			return { object }
		end,
		onLeave = function(p)
			EmitterManager.toggle(p.Model.ShieldStaff.Value, false, "ParticleEmitter")
			EmitterManager.toggle(p.Model.ShieldStaff.Value, false, "Trail")
		end
	},
	{
		name = "Reviving",
		onEnter = function(object, endPosition: Vector3)
			EmitterManager.toggle(object.Model.ReviveStaff.Value, true, "ParticleEmitter")
			EmitterManager.toggle(object.Model.ReviveStaff.Value, true, "Trail")

			object._revivingMaid:Sweep()

			object:_playSound("ReviveIntro")
			TimescaleUtilities.Delay(0.6, function()
				if object:IsAlive() then
					object:_playSound("ReviveLoop", true)
				end
			end)

			object._animations.ReviveIntro:Play()
			TimescaleUtilities.Wait(2.167)

			if object._animations.ReviveLoop then
				object._animations.ReviveLoop:Play()
			end

			EmitterManager.manualEmit(object.Model.ReviveVFX)
			VoidCasterEffects.reviveBeams(object, {
				endPosition = endPosition,
				beamCount = 20,
				introTime = 2.167
			})

			return { object }
		end,
		onLeave = function(p)
			p._revivingMaid:Sweep()
		end
	},
	{
		name = "ReviveComplete",
		onEnter = function(object)
			object._revivingMaid:Sweep()

			EmitterManager.toggle(object.Model.ReviveStaff.Value, false, "ParticleEmitter")
			EmitterManager.toggle(object.Model.ReviveStaff.Value, false, "Trail")

			object:_stopSound("ReviveLoop")
			object:_playSound("ReviveOutro")

			if object._animations.ReviveLoop then
				object._animations.ReviveLoop:Stop()
			end

			object._animations.ReviveOutro:Play()

			EmitterManager.manualEmit(object.Model.ReviveComplete)

			return { object }
		end
	},
	{
		name = "RageActivate",
		onEnter = function(object)
			object._animations.RageActivate:Play()
			object:_applyRageVisuals()
			return { object }
		end
	},
	{
		name = "Death",
		onEnter = function(object)
			for _, sound in object.sounds do
				sound:Stop()
			end

			object:_playSound("death")

			for _, animation in object._animations do
				animation:Stop()
			end

			object._animations.Death:Play()

			TimescaleUtilities.Delay(0.1, function()
				object:_animateVignette({
					transparency = 0,
					tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					color = Color3.fromRGB(116, 66, 255)
				})

				TimescaleUtilities.Delay(0.05, function()
					object:_animateVignette({
						transparency = 1,
						tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						color = Color3.fromRGB(255, 255, 255)
					})
				end)

				TweenService:Create(
					workspace.CurrentCamera,
					TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ FieldOfView = 60 }
				):Play()

				TimescaleUtilities.Delay(0.1, function()
					TweenService:Create(
						workspace.CurrentCamera,
						TweenInfo.new(0.5, Enum.EasingStyle.Circular, Enum.EasingDirection.Out),
						{ FieldOfView = 70 }
					):Play()
				end)
			end)

			TimescaleUtilities.Delay(1, function()
				object:_shakeCamera({
					mag = 4,
					rough = 30,
					fadeIn = 0,
					posInfluence = 1,
					rotInfluence = 0,
					cancelTime = 0.01,
					fadeOut = 4
				})

				object:_animateVignette({
					transparency = 0.25,
					tweenInfo = TweenInfo.new(3.7, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					color = Color3.fromRGB(116, 66, 255)
				})

				TweenService:Create(
					workspace.CurrentCamera,
					TweenInfo.new(3.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ FieldOfView = 60 }
				):Play()

				TimescaleUtilities.Delay(3.7, function()
					object:_animateVignette({
						transparency = 1,
						tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						color = Color3.fromRGB(255, 255, 255)
					})

					TweenService:Create(
						workspace.CurrentCamera,
						TweenInfo.new(0.5, Enum.EasingStyle.Circular, Enum.EasingDirection.Out),
						{ FieldOfView = 70 }
					):Play()
				end)

				VoidCasterEffects.deathEnergyOrbs(object, {
					duration = 3.5,
					radius = NumberRange.new(8, 16),
					controlOffset = NumberRange.new(-5, 5),
					interval = NumberRange.new(0.05, 0.25),
					travelTime = NumberRange.new(0.35, 0.5)
				})
			end)

			object._animations.Death.Controller:GetMarkerReachedSignal("Rock"):Connect(function()
				local statueHandler, v = VoidCasterEffects.statueHandler(object, GameState.GameMode == "Sandbox")

				local highlight = Instance.new("Highlight")
				highlight.Name = "Highlight"
				highlight.FillColor = Color3.new(1, 1, 1)
				highlight.FillTransparency = 1
				highlight.OutlineTransparency = 1
				highlight.Parent = object.Model

				TweenService:Create(highlight, TweenInfo.new(0.1), { FillTransparency = 0 }):Play()
				TimescaleUtilities.Delay(0.1, function()
					statueHandler()

					TweenService:Create(
						highlight,
						TweenInfo.new(5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ FillTransparency = 1 }
					):Play()

					object:Delay(4, v)
				end)
			end)
		end
	}
}