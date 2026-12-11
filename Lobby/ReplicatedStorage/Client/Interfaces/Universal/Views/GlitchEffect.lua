game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local GlitchScreenStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.GlitchScreenStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

local LocalPlayer = game.Players.LocalPlayer

local createElement = React.createElement

local random = Random.new()

local numberValue = Instance.new("NumberValue")
numberValue.Value = 1

local lastTime = tick()

local heartbeatConnection = nil
local colorCorrectionEffect = nil

local function render()
	local v = ReactCharm.useSignalState(GlitchScreenStore.getState)

	local imageTransparency, v2 = useReactBinding(1)

	React.useEffect(function()
		colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
		colorCorrectionEffect.Parent = game:GetService("Lighting")
		colorCorrectionEffect:AddTag("DONT_TOUCH")

		numberValue.Changed:Connect(function()
			v2(numberValue.Value)
		end)

		return function()
			colorCorrectionEffect:Destroy()
			numberValue:Destroy()
		end
	end, {})

	React.useEffect(function()
		if heartbeatConnection then
			heartbeatConnection:Disconnect()
		end

		if v.enabled then
			TweenService:Create(
				numberValue,
				TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Value = 0 }
			):Play()

			Shaker:Shake({ 1, 60, 0, 1.5 }, 0.1, 3)
			heartbeatConnection = RunService.Heartbeat:Connect(function(_)
				if tick() - lastTime > 0.093 then
					lastTime = tick()
					colorCorrectionEffect.Contrast = random:NextNumber(0, 0.3)
					colorCorrectionEffect.Brightness = random:NextNumber(-0.3, 0)
					colorCorrectionEffect.Saturation = random:NextNumber(-2, 1)
				end
			end)
		else
			TweenService:Create(numberValue, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Value = 1
			}):Play()
			TweenService:Create(colorCorrectionEffect, TweenInfo.new(2), {
				Contrast = 0,
				Brightness = 0,
				Saturation = 0
			}):Play()
		end

		return function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end
		end
	end, { v })

	return React.createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
		fade = React.createElement("ImageLabel", {
			Image = "rbxassetid://12293645094",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(2.7, 1),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			ImageTransparency = imageTransparency
		})
	})
end

return function(p)
	p.setDisplayOrder(3)
	p.setIgnoreGuiInset(true)

	React.useEffect(function()
		local connection = GameState.Replicator:GetStateChangedSignal("GlitchEffect"):Connect(function()
			local glitchEffect = GameState.Replicator:Get("GlitchEffect")
			GlitchScreenStore.setEnabled(glitchEffect)
		end)

		return function()
			connection:Disconnect()
		end
	end, {})

	return createElement(render)
end