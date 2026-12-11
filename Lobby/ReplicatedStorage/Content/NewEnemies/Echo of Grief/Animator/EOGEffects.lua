local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Modules = ReplicatedStorage.Client.Modules
local modules = ReplicatedStorage.Shared.Modules
local Mob = ReplicatedStorage.Assets.Effects.Mob
local Trash = workspace.Trash

local EmitterManager = require(modules.EmitterManager)
local Maid = require(modules.Maid)
local ParticleLODController = require(Modules.ParticleLODController)
local ServerTicks = require(modules.ServerTicks)
local TimescaleUtilities = require(modules.TimescaleUtilities)
local TransientVFX = require(Modules.TransientVFX)
local TweenService = require(Modules.TweenService)

local EchoOfGrief = Mob:FindFirstChild("EchoOfGrief")
assert(EchoOfGrief ~= nil, "Echo of Grief VFX are not present in the effects folder!")

local v = { EchoOfGrief.SpotlightFloorA, EchoOfGrief.SpotlightFloorB }

local EnragedSpin = EchoOfGrief.EnragedSpin
local ClawMark = EchoOfGrief.ClawMark
local EOGEffects = {}

function EOGEffects.emitSolarSpotlight(p: number, cframe: CFrame)
	assert(p ~= nil, "SpotlightType is nil")

	local v2 = v[p]
	assert(v2 ~= nil, `No asset found for SpotlightType {p}`)

	local clone = v2:Clone()
	local v3 = Maid.new()
	v3:Mark(clone)

	local attachment = clone.PrimaryPart.Attachment
	local beamTop = attachment.BeamTop
	local beamBot = attachment.BeamBot
	local coreDark = beamBot.CoreDark
	local moonlight = beamBot.Moonlight
	local pointLight = attachment.PointLight

	attachment.CFrame = CFrame.new(1, 0, 0)
	beamTop.CFrame = CFrame.new(0, 0, 0)
	coreDark.LightEmission = 1
	coreDark.Brightness = 0
	moonlight.Brightness = 0
	clone:ScaleTo(0.001)

	return {
		emit = function()
			clone:PivotTo(cframe)
			TransientVFX.track(clone)
			clone.Parent = Trash
			TimescaleUtilities.Wait(0.25)

			TweenService:Create(clone, TweenInfo.new(1.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
				Scale = 0.5
			}):Play()
			TweenService:Create(
				attachment,
				TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ CFrame = CFrame.new(0, 0, 0) }
			):Play()
			TimescaleUtilities.Wait(0.5)

			local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			TweenService:Create(beamTop, tweenInfo, { CFrame = CFrame.new(0, 30, 0) }):Play()
			TweenService:Create(coreDark, tweenInfo, { Brightness = 1, LightEmission = 0 }):Play()
			TweenService:Create(moonlight, tweenInfo, { Brightness = 3 }):Play()
			TweenService:Create(pointLight, tweenInfo, { Brightness = 3 }):Play()
			TimescaleUtilities.Wait(2)

			local tweenInfo2 = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			TweenService:Create(coreDark, tweenInfo2, { Brightness = 0, LightEmission = 1 }):Play()
			TweenService:Create(moonlight, tweenInfo2, { Brightness = 0 }):Play()
			TweenService:Create(pointLight, tweenInfo2, { Brightness = 0 }):Play()
			TweenService:Create(clone, tweenInfo2, { Scale = 0.6 }):Play()

			ParticleLODController.unregisterRoot(clone, false)
			EmitterManager.toggle(clone, false, "ParticleEmitter")

			TimescaleUtilities.Wait(2)

			v3:Sweep()
		end,
		cleanup = function()
			v3:Sweep()
		end
	}
end

function EOGEffects.emitEnragedSpin(cframe: CFrame)
	local clone = EnragedSpin:Clone()
	local v2 = Maid.new()

	v2:Mark(clone)

	local smoke = clone.Smoke
	local darkSmoke = smoke.PrimaryPart.DarkSmoke
	local spotlightFloor = clone.SpotlightFloor
	local swirls = clone.Swirls

	smoke:ScaleTo(0.001)
	spotlightFloor:ScaleTo(0.001)
	swirls:ScaleTo(0.001)
	darkSmoke.LightEmission = 1
	darkSmoke.Brightness = 0

	return {
		emit = function()
			clone:PivotTo(cframe)
			TransientVFX.track(clone)
			clone.Parent = Trash
			TimescaleUtilities.Wait(0.25)

			local tweenInfo = TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			TweenService:Create(darkSmoke, tweenInfo, { Brightness = 3, LightEmission = 0.3 }):Play()
			TweenService:Create(smoke, tweenInfo, { Scale = 1 }):Play()
			TweenService:Create(spotlightFloor, tweenInfo, { Scale = 1 }):Play()
			TweenService:Create(swirls, tweenInfo, { Scale = 1 }):Play()

			TimescaleUtilities.Wait(1)

			local tweenInfo2 = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			TweenService:Create(smoke, tweenInfo2, { Scale = 1.5 }):Play()
			ParticleLODController.unregisterRoot(clone, false)
			EmitterManager.toggle(clone, false, "ParticleEmitter")

			for _, beam in clone:GetDescendants() do
				if beam:IsA("Beam") then
					TweenService:Create(beam, tweenInfo2, { Brightness = 0, LightEmission = 1 }):Play()
				end
			end

			TimescaleUtilities.Wait(2)

			v2:Sweep()
		end,
		cleanup = function()
			v2:Sweep()
		end
	}
end

function EOGEffects.emitClawMark(p: number, vector3: Vector3, vector3_2: Vector3, p2: number)
	local clone = ClawMark:Clone()
	local v2 = Maid.new()
	local flag = false

	v2:Mark(clone)

	local function cleanup() -- 2 equivalent calls inferred from this helper
		if flag then
			return
		end

		flag = true

		v2:Sweep()
	end

	return {
		emit = function()
			local magnitude = (vector3_2 - vector3).Magnitude

			if magnitude <= 0 or p2 <= 0 then
				cleanup() -- inferred equivalent call
			else
				local v3 = magnitude / p2
				local rotation = CFrame.lookAt(vector3, vector3_2).Rotation

				local value = TweenService:GetValue(
					math.clamp(ServerTicks.getTime() - p, 0, v3) / v3,
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.Out
				)
				clone:PivotTo(CFrame.new(vector3:Lerp(vector3_2, value)) * rotation)
				TransientVFX.track(clone)
				clone.Parent = Trash

				while not flag do
					local v4 = math.clamp(ServerTicks.getTime() - p, 0, v3) / v3

					local lerped = vector3:Lerp(
						vector3_2,
						(TweenService:GetValue(v4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
					)
					clone:PivotTo(CFrame.new(lerped) * rotation)

					if v4 >= 1 then
						break
					end

					RunService.RenderStepped:Wait()
				end

				local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				ParticleLODController.unregisterRoot(clone, false)
				EmitterManager.toggle(clone, false, "ParticleEmitter")

				for _, beam in clone:GetDescendants() do
					if beam:IsA("Beam") then
						TweenService:Create(beam, tweenInfo, { Brightness = 0, LightEmission = 1 }):Play()
					end
				end

				TimescaleUtilities.Wait(2.5)
				cleanup() -- inferred equivalent call
			end
		end,
		cleanup = cleanup
	}
end

return EOGEffects