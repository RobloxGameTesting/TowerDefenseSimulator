local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

local NavigationController = require(ReplicatedStorage.Client.Controllers.Shared.NavigationController)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

local StoreController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.StoreController)

local ItemController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ItemController)

local PlayerController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.PlayerController)

local InventoryController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.InventoryController)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local DialogController = require(ReplicatedStorage.Client.Controllers.Shared.DialogController)

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Tutorial")

local DialogStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.DialogStore)
local SpotlightStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SpotlightStore)

local TutorialController = {}
TutorialController.Started = false
local v = {
	{
		Name = "Intro",
		View = "Hotbar",
		DialogOnly = true,
		Dialog = {
			Text = "Welcome back from bootcamp! You are now officially TDS certified! Let's get to recruiting your first tower!",
			Voice = "rbxassetid://124491177612162",
			Speaker = "Commander",
			Emotion = "Teach",
			RichText = true
		}
	},
	{
		Name = "Inventory",
		View = "Hotbar",
		Dialog = {
			Text = "To view your towers, select the <font color=\"#ff8e3c\">ITEMS</font> button in your hotbar!",
			Voice = "rbxassetid://136874044359634",
			Speaker = "Commander",
			Emotion = "Teach",
			RichText = true
		}
	},
	{
		Name = "tower:Demoman",
		Timeout = 120,
		Dialog = {
			Text = "Welcome to your inventory! This is where you can purchase and equip all your towers moving forward. To inspect a tower, select the <font color=\"#ff8e3c\">DEMOMAN</font> icon.",
			Voice = "rbxassetid://136751828957217",
			Speaker = "Commander",
			Emotion = "Teach",
			RichText = true
		},
		Events = {
			SelectItem = { "Towers", "Demoman" }
		}
	},
	{
		Name = "DisplayAction",
		Dialog = {
			Text = "Next select the <font color=\"#ff8e3c\">PURCHASE BUTTON</font>. It will show the price of 200 coins.",
			Voice = "rbxassetid://120233970778942",
			Speaker = "Commander",
			Emotion = "Teach",
			RichText = true
		}
	},
	{
		Name = "PromptPurchase",
		Components = { "PromptPurchase", "CancelPurchase" },
		Dialog = {
			Text = "Select <font color=\"#ff8e3c\">CONFIRM</font> to purchase your first tower!",
			Voice = "rbxassetid://134249880462796",
			Speaker = "Commander",
			Emotion = "Teach",
			RichText = true
		}
	},
	{
		Name = "DisplayAction",
		Dialog = {
			Text = "To equip your new tower, select <font color=\"#ff8e3c\">EQUIP</font> the button.",
			Voice = "rbxassetid://88858096080070",
			Speaker = "Commander",
			Emotion = "Teach",
			RichText = true
		}
	}
}

function TutorialController.ShowDestination(destination: Vector3, ringOffset: Vector3?, arrowOffset: Vector3?)
	NavigationController.showDestination({
		destination = destination,
		ringOffset = ringOffset,
		arrowOffset = arrowOffset
	}):await()
end

function TutorialController.OwnsTower(p: string)
	InventoryController:init()

	return InventoryController:owns((ItemController:tower(p)))
end

function TutorialController.CanAffordTower(p: string)
	ItemController:init()
	PlayerController:init()

	return StoreController:canAfford((ItemController:tower(p)))
end

function TutorialController.CanDoLobbyTutorial()
	return not TutorialController.OwnsTower("Demoman") and TutorialController.CanAffordTower("Demoman")
end

function TutorialController.ShowDialog(data)
	local guid = HttpService:GenerateGUID(false)

	DialogStore.add({
		id = guid,
		OverrideSetting = true,
		dialog = {
			Text = data.Text,
			Speaker = data.Speaker,
			Emotion = data.Emotion,
			Hidden = data.Hidden,
			Flip = data.Flip,
			RichText = data.RichText,
			Voice = data.Voice
		}
	})

	return function()
		DialogStore.remove(guid)
	end
end

function TutorialController.SelectComponent(value, p: number?): boolean | string
	local v2

	if typeof(value) == "table" then
		v2 = value[1] or value
	else
		v2 = value
	end

	SpotlightStore.select(v2)

	if not value then
		return true
	end

	if type(value) == "string" then
		if value == "" then
			return true
		end

		if p then
			if not SpotlightStore.waitWithTimeout(value, p) then
				return "TimedOut"
			end
		else
			SpotlightStore.wait(value)
		end

		return true
	else
		local v3 = {}

		for _, item in ipairs(value) do
			table.insert(v3, (Promise.new(function(callback, _, callback2)
				local connection = nil
				connection = SpotlightStore.connect(item, function()
					if connection.Connected then
						connection:Disconnect()
					end

					callback(item)
				end)

				callback2(function()
					if connection.Connected then
						connection:Disconnect()
					end
				end)
			end)))
		end

		local _, v4 = Promise.race(v3):await()
		return v4 == v2
	end
end

function TutorialController.SelectComponentWithDialog(p, p2, p3: number?)
	local v2 = TutorialController.ShowDialog(p2)
	local componentWithDialog = TutorialController.SelectComponent(p, p3)
	v2()

	return componentWithDialog
end

function TutorialController.StartTutorialFlow(): boolean
	TutorialController.Started = true

	ViewController:setView("Hotbar")
	local v2 = 1

	for k, v3 in v do
		if v3.Name == "tower:Demoman" then
			v2 = k
		end
	end

	local v3 = 1
	local flag = false
	local count = 0

	while v3 <= #v do
		local v4 = v[v3]
		v3 += 1

		if v4.Events then
			for k, list in v4.Events do
				SpotlightStore.fire(k, unpack(list))
			end
		end

		if v4.View then
			ViewController:setView(v4.View)
		end

		if v4.DialogOnly then
			local v5 = TutorialController.ShowDialog(v4.Dialog)
			local dialogDuration = v4.DialogDuration or DialogController.GetDialogDelay(v4.Dialog.Text)

			task.wait(dialogDuration)
			v5()
		else
			local componentWithDialog = TutorialController.SelectComponentWithDialog(
				v4.Components or v4.Name,
				v4.Dialog,
				v4.Timeout
			)

			if componentWithDialog == "TimedOut" then
				flag = true
				break
			end

			if not componentWithDialog then
				count += 1

				if count > 5 then
					flag = true
					break
				end

				v3 = v2
			end
		end
	end

	TutorialController.SelectComponent(nil)
	ViewController:setView("Hotbar")

	if flag then
		TutorialController.Started = false
		return false
	end

	local v4 = TutorialController.ShowDialog({
		Text = "Now you're ready for your first real battle! Use the matchmaking menu to join your first match!",
		Voice = "rbxassetid://130139723385409",
		Speaker = "Commander",
		Emotion = "Teach",
		RichText = true
	})

	task.wait(7)

	TutorialController.SelectComponent(nil)

	v4()

	if not channel:InvokeServer("Complete") then
		Notification.Create({
			Text = "Error occured while trying to end tutorial.",
			Color = Color3.fromRGB(255, 0, 0)
		})
	end

	TutorialController.Started = false
	return true
end

function TutorialController.Start()
	if TutorialController.Started == true then
		return false
	end

	TutorialController.Started = true

	local v2 = os.clock() + 15

	while ViewController:getCurrentView() ~= "Hotbar" and os.clock() < v2 do
		task.wait()
	end

	task.wait(5)

	local v3 = os.clock() + 10

	while
		not TutorialController.OwnsTower("Demoman")
		and not TutorialController.CanAffordTower("Demoman")
		and os.clock() < v3
	do
		task.wait(0.5)
	end

	if TutorialController.CanDoLobbyTutorial() then
		return TutorialController.StartTutorialFlow()
	end

	channel:FireServer("Complete")
	TutorialController.Started = false

	return false
end

function TutorialController.init()
	if workspace.Type.Value ~= "Lobby" or RunService:IsStudio() then
		return
	end

	local tutorial = Players.LocalPlayer:WaitForChild("Tutorial")

	if tutorial.Value == 2 or tutorial.Value == 3 then
		TutorialController.Start()
	end

	tutorial.Changed:Connect(function(p)
		if p == 2 or p == 3 then
			TutorialController.Start()
		end
	end)
end

task.spawn(TutorialController.init)
return TutorialController