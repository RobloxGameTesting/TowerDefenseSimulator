local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Purchasables = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Shop.Purchasables)
local React = require(ReplicatedStorage.Shared.UI.React)
local TimeScaleHelper = require(ReplicatedStorage.Shared.Data.SharedData.TimeScaleHelper)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local channel = Network.Channel("TicketsManager")
local LocalPlayer = Players.LocalPlayer

return function(p)
	return function(p2)
		local v = useGameStateValue("PlayerCount")
		local speed = useGameStateValue("TimeScale")
		local v2 = useGameStateValue("TimeScaleLocked")
		local v3 = useGameStateValue("TimeScaleDisabled")
		local v4 = useGameStateValue("NewGameModes")
		local timeScaleState = TimeScaleHelper.getTimeScaleState(v2, speed)

		local v5 = useCache("Values.TimescaleTickets", 0)

		local onClick = React.useCallback(function()
			if p2.onClick then
				p2.onClick()
			end

			if timeScaleState == "locked" then
				ViewController:prompt({
					Override = true,
					Subject = "Unlock Time Scale",
					Description = `Do you want to unlock the time scale for 1 Timescale Ticket? You have {v5} tickets left.`,
					Icon = "rbxassetid://17447507910",
					Buttons = {
						{
							Text = v5 == 0 and "Get More" or "Confirm",
							Color = Color3.fromRGB(10, 220, 80),
							Clicked = function()
								ViewController:closePrompt()

								if v5 == 0 then
									MarketplaceService:PromptProductPurchase(
										LocalPlayer,
										Purchasables.Currency.TimescaleTickets[1].ProductId
									)
								else
									local v6, v7 = channel:InvokeServer("UnlockTimeScale")

									if v6 then
										ViewController:notify("Time scale unlocked!")
									else
										ViewController:notifyError(v7 or "Unknown error")
									end
								end
							end
						},
						{
							Text = "Cancel",
							Color = Color3.fromRGB(39, 39, 39),
							Clicked = function()
								ViewController:closePrompt()
							end
						}
					}
				})
			else
				channel:FireServer("CycleTimeScale")
			end
		end, { timeScaleState, v5, p2.onClick })

		local clone = table.clone(p2)
		clone.onClick = onClick
		clone.state = timeScaleState
		clone.speed = speed

		return TimeScaleHelper.isEnabled(v, v4, v3) and React.createElement(p, clone, p2.children)
	end
end