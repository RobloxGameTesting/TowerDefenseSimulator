local CaptureService = game:GetService("CaptureService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local GlobalBus = require(ReplicatedStorage.Shared.Modules.GlobalBus)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local function scaleAnimationToTime(object, p: number, value: number?)
	local v = tick() + (value or 1)
	local controller = object.Controller

	while controller.Length == 0 do
		if v < tick() then
			return
		end

		task.wait()
	end

	object:AdjustSpeed(controller.Length / p)
end

local function flashbang()
	local flashbang2 = Instance.new("ScreenGui")
	flashbang2.Name = "Flashbang"
	flashbang2.IgnoreGuiInset = true
	flashbang2.Parent = Players.LocalPlayer.PlayerGui

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.Image = ""
	imageLabel.Parent = flashbang2

	local colorCorrection = Lighting.ColorCorrection

	local tweenInfo = TweenInfo.new(2.5)
	local v = tick() + 2.5
	CaptureService:CaptureScreenshot(function(image: number)
		if v <= tick() then
			flashbang2:Destroy()
			return
		end

		local brightness = colorCorrection.Brightness
		colorCorrection.Brightness = 1
		TweenService:Create(colorCorrection, tweenInfo, { Brightness = brightness }):Play()

		imageLabel.Image = image

		local tween = TweenService:Create(imageLabel, tweenInfo, { ImageTransparency = 1 })

		tween:Play()
		tween.Completed:Once(function()
			flashbang2:Destroy()
		end)
	end)
end

return {
	Walk = {
		name = "Walk",
		onEnter = function(_) end
	},
	Beam = {
		name = "Beam",
		onEnter = function(object, p)
			local beam = object.Stats.Abilities.Beam
			local windup = beam.Windup
			local endlag = beam.Endlag

			object:Face(p.targetPos, TweenInfo.new(0.5))

			local projectorAnticipation = object.animations.ProjectorAnticipation
			projectorAnticipation:AdjustSpeed((projectorAnticipation.Controller.Length or 1) / windup)

			projectorAnticipation:Play()

			object.Model.Projecter.Transparency = 0
			object.Model.PrimaryPart.Projector:Play()

			TimescaleUtilities.Wait(windup)

			if object:IsAlive() then
				local projectorAttack = object.animations.ProjectorAttack
				projectorAttack:Play()
				scaleAnimationToTime(projectorAttack, endlag)

				EmitterManager.manualEmit(object.Model.FlashEffect.Value)

				flashbang()

				TimescaleUtilities.Wait(endlag)
			end

			object.Model.Projecter.Transparency = 1
		end
	},
	Clapboard = {
		name = "Clapboard",
		onEnter = function(object, _)
			local clapboard = object.Stats.Abilities.Clapboard
			local windup = clapboard.Windup
			local endlag = clapboard.Endlag

			local clapperAnticipation = object.animations.ClapperAnticipation
			clapperAnticipation:Play()
			scaleAnimationToTime(clapperAnticipation, windup)

			object.Model.Clapper.Transparency = 0
			object.Model.PrimaryPart.Clapper:Play()

			TimescaleUtilities.Wait(windup)

			if object:IsAlive() then
				local clapperAttack = object.animations.ClapperAttack
				clapperAttack:Play()
				scaleAnimationToTime(clapperAttack, endlag)

				TimescaleUtilities.Wait(endlag)
			end

			object.Model.Clapper.Transparency = 1
		end
	},
	Spotlight = {
		name = "Spotlight",
		onEnter = function(object, _)
			local spotlight = object.Stats.Abilities.Spotlight
			local windup = spotlight.Windup
			local endlag = spotlight.Endlag

			local spotlightAnticipation = object.animations.SpotlightAnticipation
			spotlightAnticipation:Play()
			scaleAnimationToTime(spotlightAnticipation, windup)

			object.Model.PrimaryPart.Spotlight:Play()

			if not object._selfSpotlight then
				if GameState.MapName == "The Narratorium" then
					GlobalBus.Fire("ToggleMapLights", false)
					object.Maid:Mark(function()
						GlobalBus.Fire("ToggleMapLights", true)
					end)
				end

				local node = object.Model.PrimaryPart.Node
				local spotlight2 = object:createSpotlight(node.WorldPosition, 6, false)
				object._selfSpotlight = spotlight2

				object.Maid:Mark(RunService.RenderStepped:Connect(function()
					if spotlight2:IsDescendantOf(game) then
						spotlight2:PivotTo(CFrame.new(node.WorldPosition))
					end
				end))
			end

			TimescaleUtilities.Wait(windup)

			if not object:IsAlive() then
				return
			end

			local spotlightAttack = object.animations.SpotlightAttack
			spotlightAttack:Play()
			scaleAnimationToTime(spotlightAttack, endlag)
		end
	},
	Summon = {
		name = "Summon",
		onEnter = function(data, _)
			local summonTime = data.Stats.Abilities.Summon.SummonTime

			local summon = data.animations.Summon
			summon:Play()
			scaleAnimationToTime(summon, summonTime)

			data.Model.PrimaryPart.Summon:Play()
		end
	},
	Death = {
		name = "Death",
		onEnter = function(p)
			for _, sound in p.Model.PrimaryPart:GetChildren() do
				if sound:IsA("Sound") then
					sound:Stop()
				end
			end

			local v = p.animations.Death:Play()
			p.Model.PrimaryPart.Death:Play()

			local v2 = v.Length * 0.95
			TimescaleUtilities.Wait(v2)

			local transformedWorldCFrame = p.Model.PrimaryPart.Root.Torso.TransformedWorldCFrame
			local clone = p.Model.Projecter:Clone()
			clone:ClearAllChildren()
			clone.Anchored = true
			clone.CFrame = transformedWorldCFrame * CFrame.Angles(0, -1.5707963267948966, 0)
			clone.Parent = workspace.CurrentCamera

			TimescaleUtilities.Delay(8 - v2, function()
				clone.Transparency = 0

				TimescaleUtilities.CleanUp(clone, 10)
			end)
		end
	}
}