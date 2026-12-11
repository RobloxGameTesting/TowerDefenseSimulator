local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)

local SandboxExitButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.SandboxExitButton)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local createElement = React.createElement
local channel = NewNetwork.Channel("Teleport")

local function SandboxExit(p)
	local v = useGameStateValue("GameMode")
	local state, setState = React.useState(false)

	React.useEffect(function()
		p.setDisplayOrder(1003)
	end, { p.setDisplayOrder })

	if v ~= "Sandbox" then
		return nil
	end

	local function exitSandbox()
		if state then
			return
		end

		setState(true)
		Players.LocalPlayer:SetAttribute("Teleporting", true)
		channel:fireServer("backToLobby")
	end

	return createElement(SandboxExitButton, { exiting = state, onExit = exitSandbox })
end

return SandboxExit