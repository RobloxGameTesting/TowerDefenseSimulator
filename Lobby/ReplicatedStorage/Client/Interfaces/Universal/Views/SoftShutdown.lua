local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Components = ReplicatedStorage.Client.Interfaces.Universal.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)

local useAttribute = require(Hooks.useAttribute)

local SoftShutdown = require(Components.SoftShutdown)

local useEffect = React.useEffect
local createElement = React.createElement

local v = { Enum.CoreGuiType.Chat }

return function(_)
	local visible = useAttribute(workspace, "SoftShutdown", false)

	useEffect(function()
		if not visible then
			return
		end

		local blurEffect = Instance.new("BlurEffect")
		blurEffect.Size = 56

		blurEffect:AddTag("DONT_TOUCH")
		blurEffect.Parent = Lighting
		local enabledsByScreenGui = {}

		for _, v2 in v do
			StarterGui:SetCoreGuiEnabled(v2, false)
		end

		for _, screenGui in Players.LocalPlayer.PlayerGui:GetChildren() do
			if screenGui.Name:find("SoftShutdown") or not screenGui:IsA("ScreenGui") then
				continue
			end

			enabledsByScreenGui[screenGui] = screenGui.Enabled
			screenGui.Enabled = false
		end

		return function()
			for _, v2 in v do
				StarterGui:SetCoreGuiEnabled(v2, true)
			end

			for k, enabled in enabledsByScreenGui do
				k.Enabled = enabled
			end

			blurEffect:Destroy()
		end
	end, { visible })

	return createElement(SoftShutdown, { Visible = visible })
end