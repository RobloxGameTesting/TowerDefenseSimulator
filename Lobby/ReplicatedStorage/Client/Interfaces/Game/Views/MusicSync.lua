local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local MusicSyncStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.MusicSyncStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Vignette = require(ReplicatedStorage.Client.Interfaces.Game.Components.Vignette)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local LocalPlayer = Players.LocalPlayer

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local numberValue = Instance.new("NumberValue")
numberValue.Value = 1

local function render()
	local v = useCharmBinding(MusicSyncStore.getState)

	local connection = nil

	local transparency, v2 = useBinding(1)

	local v3, v4 = useBinding(0)

	useEffect(function()
		numberValue.Changed:Connect(function()
			v4(numberValue.Value)
		end)

		return function()
			numberValue:Destroy()
		end
	end, {})

	useReactBindings(function(p)
		if p.enabled then
			local fadeOutTime = p.fadeOutTime
			TweenService:Create(numberValue, TweenInfo.new(fadeOutTime), { Value = 0 }):Play()
		end
	end, { v })

	useReactBindings(function(p)
		if p.enabled then
			if connection then
				numberValue.Value = 1
				connection:Disconnect()
			end

			connection = Scheduler.addDynamic("MusicSync", RunService.RenderStepped, function(p2)
				local v5 = LocalPlayer.PlayerGui.SoundGui["Controller Global Background"].PlaybackLoudness * v3:getValue()

				local v6 = 1 - v5 / 800
				local v7 = 70 - v5 / 200

				workspace.CurrentCamera.FieldOfView = Math.lerp(workspace.CurrentCamera.FieldOfView, v7, p2 * 20)

				v2((Math.lerp(transparency:getValue(), v6, p2 * 20)))
			end)
		else
			if connection then
				connection()
			end

			TweenService:Create(workspace.CurrentCamera, TweenInfo.new(2), { FieldOfView = 70 }):Play()
			v2(1)
		end

		return function()
			if connection then
				connection()
			end
		end
	end, { v })

	return createElement(Vignette, {
		transparency = transparency,
		color = Color3.fromRGB(0, 0, 0),
		Size = UDim2.fromScale(1.1, 1.1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Image = "5945121255"
	})
end

return function(p)
	p.setDisplayOrder(-5)
	p.setIgnoreGuiInset(true)

	return createElement(render)
end