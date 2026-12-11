local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Interfaces = ReplicatedStorage.Client.Interfaces

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local LocalPlayer = Players.LocalPlayer
local v = FFlagController.get("qa_watermark.active", false)

local Watermark = require(Interfaces.Universal.Components.Watermark)

local v2 = { 230717039 }

return function()
	local state, setState = useState(false)

	useEffect(function()
		if state then
			return
		end

		if table.find(v2, LocalPlayer.UserId) then
			setState(true)
		else
			setState(LocalPlayer:GetRankInGroup(4914494) >= 251)
		end
	end, { state })

	if v() and not (RunService:IsStudio() or state) then
		return createElement(Watermark, {
			Text = `{LocalPlayer.Name} ({LocalPlayer.UserId})`
		})
	end

	return nil
end