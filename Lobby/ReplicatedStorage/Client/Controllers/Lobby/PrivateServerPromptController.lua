local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = ReplicatedStorage:WaitForChild("Client")

local Cache = require(Client.Modules.Cache)

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Flags")

local PrivateServerPromptController = {
	init = function()
		if not workspace:GetAttribute("IsPrivateServer") then
			return
		end

		local ViewController = require(Client.Interfaces.LegacyInterface.Controllers.ViewController)
		local cache = Cache("Flags")

		task.delay(5, function()
			cache:Get():andThen(function(p)
				if p.DoNotShowElevatorChanges then
					return
				end

				ViewController:prompt({
					Override = true,
					Subject = "Elevator Change",
					Description = "The survival elevator has been changed for private servers. You may now queue up with friends and teleport directly to the intermission lobby!",
					Icon = "rbxassetid://13691899952",
					Buttons = {
						{
							Text = "Okay",
							Color = Color3.fromRGB(10, 220, 80),
							Clicked = function()
								ViewController:closePrompt()
							end
						},
						{
							Text = "Do not show again",
							Color3 = Color3.fromRGB(39, 39, 39),
							Clicked = function()
								ViewController:closePrompt()
								channel:InvokeServer("Update", "DoNotShowElevatorChanges", true)
							end
						}
					}
				})
			end)
		end)
	end
}

task.spawn(PrivateServerPromptController.init)

return PrivateServerPromptController