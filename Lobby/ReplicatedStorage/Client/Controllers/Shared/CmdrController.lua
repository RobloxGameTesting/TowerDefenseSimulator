local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)

local channel = Network.Channel("cmdr")

local function initialize()
	local cmdrClient = ReplicatedStorage:WaitForChild("CmdrClient")

	if not channel:InvokeServer("get_authorized") then
		cmdrClient:Destroy()
		return
	end

	local module = require(cmdrClient)

	module:SetActivationKeys({ Enum.KeyCode.Backquote, Enum.KeyCode.F2 })

	Players.LocalPlayer.Chatted:Connect(function(value)
		if value:lower() == "cmdr" then
			module:Toggle()
		end
	end)
end

task.spawn(initialize)

return nil