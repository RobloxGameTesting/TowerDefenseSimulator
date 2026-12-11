local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local PlayerController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.PlayerController)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local channel = Network.Channel("TicketsManager")
local v = FFlagController.get("revive.ticket_spend_disabled", false)

local v2 = false
local flag = false

local function useTicket()
	if v() or flag then
		return
	end

	flag = true
	local v3, v4 = channel:InvokeServer("UseReviveTicket")
	flag = false

	if v3 then
		v2 = false
		ViewController:closePrompt()
	else
		v2 = false
		ViewController:closePrompt()
		ViewController:notifyError(v4 or "Unknown error occured while using revive ticket")
	end
end

local ReviveTicketsController = {
	showPrompt = function()
		if flag then
			return
		end

		if GameState.RevivesDisabled or GameState.Replicator:Get("ReviveAllowed") == false or v() then
			ViewController:notifyError("Revive tickets are disabled")
			return
		end

		v2 = true

		ViewController:prompt({
			Override = true,
			Subject = "Use Revive Ticket",
			Description = "Would you like to use 1 revive ticket to restart the wave?",
			Icon = Icons.Revive,
			Buttons = {
				{
					Text = "Confirm",
					Color = Color3.fromRGB(10, 220, 80),
					Clicked = function()
						if PlayerController:getReviveTickets() > 0 then
							useTicket()
						elseif not channel:InvokeServer("PromptRevivePurchase") then
							ViewController:notifyError("Unknown error occured while purchasing revive ticket")
						end
					end
				},
				{
					Text = "Cancel",
					Color = Color3.fromRGB(220, 10, 10),
					Clicked = function()
						v2 = false
						ViewController:closePrompt()
					end
				}
			}
		})
	end
}

GameState.Replicator:GetStateChangedSignal("GameStarted"):Connect(function(p)
	if p and v2 then
		v2 = false
		ViewController:closePrompt()
	end
end)

return ReviveTicketsController