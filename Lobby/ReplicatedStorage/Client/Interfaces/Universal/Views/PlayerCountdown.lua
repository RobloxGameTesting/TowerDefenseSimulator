local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local Components = ReplicatedStorage.Client.Interfaces.Universal.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local useAttribute = require(Hooks.useAttribute)

local PlayerCountdown = require(Components.PlayerCountdown)

local useEffect = React.useEffect
local useState = React.useState
local createElement = React.createElement

local isRunning = RunService:IsRunning()
local v = { Enum.CoreGuiType.Chat }

local function now() -- 2 equivalent calls inferred from this helper
	if isRunning then
		return workspace:GetServerTimeNow()
	end

	return tick()
end

return function(_)
	local state, setState = useState(false)
	local endTime = useAttribute(workspace, "CountdownEnds", 0)

	local v2 = useGameStateValue("Banning", nil)

	local visible = state and not v2

	useEffect(function()
		if endTime and not (endTime < now()) then -- inferred equivalent call
			setState(true)
			task.delay(endTime - now(), function() -- inferred equivalent call
				setState(false)
			end)

			return function()
				setState(false)
			end
		end

		setState(false)
	end, { endTime })

	useEffect(function()
		if not visible then
			return
		end

		local blurEffect = Instance.new("BlurEffect")

		blurEffect:AddTag("DONT_TOUCH")
		blurEffect.Parent = Lighting

		TweenService:Create(blurEffect, TweenInfo.new(1, Enum.EasingStyle.Exponential), {
			Size = 20
		}):Play()
		local enabledsByScreenGui = {}

		for _, v3 in v do
			StarterGui:SetCoreGuiEnabled(v3, false)
		end

		for _, screenGui in Players.LocalPlayer.PlayerGui:GetChildren() do
			if
				not screenGui:IsA("ScreenGui")
				or (screenGui.Name:find("PlayerCountdown") or screenGui.Name:find("LoadingScreen"))
			then
				continue
			end

			enabledsByScreenGui[screenGui] = screenGui.Enabled
			screenGui.Enabled = false
		end

		ProximityPromptService.Enabled = false

		return function()
			for _, v3 in v do
				StarterGui:SetCoreGuiEnabled(v3, true)
			end

			for k, enabled in enabledsByScreenGui do
				k.Enabled = enabled
			end

			TweenService:Create(blurEffect, TweenInfo.new(1, Enum.EasingStyle.Exponential), {
				Size = 0
			}):Play()

			task.delay(1, function()
				ProximityPromptService.Enabled = true
				blurEffect:Destroy()
			end)
		end
	end, { visible })

	return createElement(PlayerCountdown, { Visible = visible, endTime = endTime })
end