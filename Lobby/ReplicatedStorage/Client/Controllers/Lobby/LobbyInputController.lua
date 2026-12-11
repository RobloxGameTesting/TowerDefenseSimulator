local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local HotKey = require(ReplicatedStorage.Client.Modules.HotKey)

local InventoryController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.InventoryController)

local ItemController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ItemController)
local LoginStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.LoginStore)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local StoreController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.StoreController)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local UnboxingController = require(ReplicatedStorage.Client.Controllers.Shared.UnboxingController)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local LocalPlayer = Players.LocalPlayer
local channel = Network.Channel("News")
local channel2 = Network.Channel("Tutorial")
local channel3 = NewNetwork.Channel("DailySpin")
local channel4 = NewNetwork.Channel("Skills")

local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local LOBBY_MUSIC = SharedGameConstants.LOBBY_MUSIC

local function showUnboxing(p, value: string?)
	return TypedPromise.new(function(p2, callback)
		local name = p.name

		local metadataForReward, v = UnboxingController.GetMetadataForReward("Skin", name, value or "Default")
		local finished = v.finished

		function v.finished()
			if finished then
				finished()
			end

			local purchase, v2 = StoreController:purchase(p)

			if purchase then
				TypedPromise.delay(1):andThen(p2)
			else
				callback(v2 or "Unknown error occurred while awarding tower")
			end
		end

		UnboxingController.Present(metadataForReward, v)
	end)
end

local function waitForRoot()
	return TypedPromise.new(function(callback, _, callback2)
		local v = nil
		v = ViewController:onViewChange(function(p)
			if p ~= "" and p ~= "Hotbar" then
				return
			end

			if v then
				v()
				v = nil
			end

			callback()
		end)

		callback2(function()
			if v then
				v()
			end
		end)
	end)
end

local function initialize()
	if channel:InvokeServer("Check") then
		ViewController:queueView("News")
	end

	local v = channel3:invokeServer("GetDailyReward")

	if v then
		LoginStore.setDay(v.day)
		local setClaimed = LoginStore.setClaimed
		local v2

		if v.claimable then
			v2 = v.day - 1
		else
			v2 = v.day
		end

		setClaimed(v2)

		if v.claimable then
			ViewController:queueView("Login")
		end
	end

	HotKey.new("Inventory", Enum.KeyCode.ButtonY).Pressed:Connect(function(p)
		if p and ViewController:getCurrentView() == "Hotbar" then
			ViewController:setView("Inventory")
		end
	end)

	HotKey.new("Close", Enum.KeyCode.ButtonB).Pressed:Connect(function(p)
		if p then
			if ViewController:getCurrentView() == "Hotbar" then
				ViewController:setView("Battlepass")
			else
				ViewController:setView("Hotbar")
			end
		end
	end)

	HotKey.new("PlaySurvival", Enum.KeyCode.ButtonX).Pressed:Connect(function(p)
		if p and ViewController:getCurrentView() == "Hotbar" then
			ViewController:setView("PromptMatchmaking")
		end
	end)

	task.spawn(function()
		local v2 = channel4:invokeServer("GetMigrations")

		if not (v2 and next(v2)) then
			return
		end

		print("Skill tree migration data received:", v2)
		local v3

		if v2.coins and v2.coins > 0 then
			v3 = Comma(v2.coins)
		end

		local v4

		if v2.gems and v2.gems > 0 then
			v4 = Comma(v2.gems)
		end

		local description = "Your skill tree has been migrated, and you have had the following refunded:\n"

		if v3 then
			description ..= `Coins: ${v3}\n`
		end

		if v4 then
			description ..= `Gems: ${v4}`
		end

		ViewController:prompt({
			Override = true,
			Subject = "Skill Tree Migration",
			Description = description,
			Icon = "rbxassetid://13691899952",
			Buttons = {
				{
					Text = "Close",
					Color = Color3.fromRGB(39, 39, 39),
					Clicked = function()
						ViewController:closePrompt()
						TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
					end
				}
			}
		})
	end)

	task.spawn(function()
		if RunService:IsStudio() then
			return
		end

		local tutorial = LocalPlayer:WaitForChild("Tutorial")
		local success, result = pcall(function()
			return channel2:InvokeServer("ShouldPlayIntro")
		end)

		if not success then
			warn(`Failed to check tutorial intro state: {result}`)
		end

		if tutorial.Value < tonumber(Enum2.TutorialStage.Game) or success and result == true then
			ViewController:queueView("Tutorial")
		end

		tutorial.Changed:Connect(function(p)
			if p < tonumber(Enum2.TutorialStage.Game) then
				ViewController:queueView("Tutorial")
			end
		end)
	end)

	task.spawn(function()
		InventoryController:init()

		local towers = {}

		for _, child in ReplicatedStorage:WaitForChild("Content").Tower:GetChildren() do
			local tower = ItemController:tower(child.Name)
			local price = tower.info.Price

			if InventoryController:owns(tower) or not price then
				continue
			end

			if not (price.Type == tostring(Enum2.CurrencyType.Free) or price.Type == tostring(Enum2.CurrencyType.Robux) or price.Type == "Robux") then
				continue
			end

			if not (price.Eligible and price.Eligible(LocalPlayer)) then
				continue
			end

			table.insert(towers, tower)
		end

		if #towers < 1 then
			return
		end

		TypedPromise.new(function(callback, _, callback2)
			local v2 = nil
			v2 = ViewController:onViewChange(function(p)
				if p ~= "" and p ~= "Hotbar" then
					return
				end

				if v2 then
					v2()
					v2 = nil
				end

				callback()
			end)

			callback2(function()
				if v2 then
					v2()
				end
			end)
		end):andThen(function()
			return TypedPromise.delay(2)
		end):andThen(function()
			return TypedPromise.each(towers, function(p)
				return showUnboxing(p)
			end)
		end)
	end)

	task.spawn(function()
		local function showConfirm(fn, fn2)
			ViewController:prompt({
				Override = true,
				Subject = "Are you sure?",
				Description = "Are you sure you want to ignore the refund? You will not be able to refund your Mercenary Base later.",
				Icon = "rbxassetid://13691899952",
				Buttons = {
					{
						Text = "Yes",
						Color = Color3.fromRGB(10, 220, 80),
						Clicked = function()
							ViewController:closePrompt()
							ViewController:setView("Hotbar")
							fn()
						end
					},
					{
						Text = "No",
						Color = Color3.fromRGB(39, 39, 39),
						Clicked = function()
							ViewController:closePrompt()
							fn2()
						end
					}
				}
			})
		end

		local function showPrompt()
			ViewController:setView("MercRefund")
			ViewController:prompt({
				Override = true,
				Subject = "Mercenary Base Refund",
				Description = "You are eligible for a refund of your Mercenary Base. Would you like to proceed?",
				Icon = "rbxassetid://13691899952",
				Buttons = {
					{
						Text = "Yes",
						Color = Color3.fromRGB(10, 220, 80),
						Clicked = function()
							Network.Channel("MercRefund"):InvokeServer("Teleport")
							ViewController:closePrompt()
							ViewController:setView("Hotbar")
						end
					},
					{
						Text = "No",
						Color = Color3.fromRGB(39, 39, 39),
						Clicked = function()
							ViewController:closePrompt()

							showConfirm(function()
								Network.Channel("MercRefund"):InvokeServer("Cancel")
							end, function()
								showPrompt()
							end)
						end
					}
				}
			})
		end

		if LocalPlayer:GetAttribute("ShowMercenaryBaseRefund") then
			showPrompt()
		end

		LocalPlayer:GetAttributeChangedSignal("ShowMercenaryBaseRefund"):Connect(function()
			if LocalPlayer:GetAttribute("ShowMercenaryBaseRefund") then
				showPrompt()
			end
		end)
	end)

	LocalPlayer.CharacterAdded:Connect(function()
		if workspace:WaitForChild("Music").Value ~= LOBBY_MUSIC then
			local music = workspace:WaitForChild("Music")
			music.Value = LOBBY_MUSIC
		end
	end)

	task.spawn(function()
		if workspace:WaitForChild("Music").Value == "" then
			local music = workspace:WaitForChild("Music")
			music.Value = LOBBY_MUSIC
		end
	end)
end

task.spawn(initialize)

return nil