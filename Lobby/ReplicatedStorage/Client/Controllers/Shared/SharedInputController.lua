local Chat = game:GetService("Chat")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local HotKey = require(ReplicatedStorage.Client.Modules.HotKey)
local Mobile = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Mobile)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)

local SharedInputController = {
	init = function()
		local Render = require(ReplicatedStorage.Shared.Modules.Render)
		local Raycast = require(ReplicatedStorage.Shared.Modules.Raycast)

		local CommunicationAvailability = require(ReplicatedStorage.Client.Modules.CommunicationAvailability)

		local CommunicationController = require(ReplicatedStorage.Client.Controllers.Game.CommunicationController)
		local Profiles = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Elements.Profiles)
		local Buttons = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Buttons)

		local PlayerHoverHintStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.PlayerHoverHintStore)

		local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

		local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
		local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
		local Network = require(ReplicatedStorage.Shared.Modules.Network)

		local v = workspace:WaitForChild("Type").Value == "Lobby"

		local emotesMenu = Enum.CoreGuiType.EmotesMenu
		local backpack = Enum.CoreGuiType.Backpack
		local playerList = Enum.CoreGuiType.PlayerList

		local localPlayer = Players.LocalPlayer

		local whitelist = Raycast.new("Whitelist")

		local function _updateCharacter(character) -- 1 equivalent call inferred from this helper
			if character then
				whitelist:Add(character)
			end
		end

		local function _createTarget(player) -- 1 equivalent call inferred from this helper
			player.CharacterAdded:Connect(_updateCharacter)
			_updateCharacter(player.Character) -- inferred equivalent call
		end

		local v2 = false
		local v3 = nil

		for _, v4 in pairs(Players:GetPlayers()) do
			_createTarget(v4) -- inferred equivalent call
		end

		Players.PlayerAdded:Connect(_createTarget)

		ViewController:init()

		local emitter = ViewController:getEmitter("ShowWheel")

		Mobile.Signals.Emote:Connect(function()
			emitter:Emit("Show", "Emotes", false)
		end)

		Mobile.Signals.Sticker:Connect(function()
			emitter:Emit("Show", "Stickers", false)
		end)

		Mobile.Signals.Communication:Connect(function()
			if not CommunicationAvailability.canUse() then
				return
			end

			CommunicationController.toggle()
		end)

		local v4 = SpringClass.new(16, 1, 15)
		v4.t = 16

		localPlayer:SetAttribute("SprintEnabled", true)
		localPlayer:SetAttribute("Sprinting", false)

		local function setSprint(sprinting) -- 2 equivalent calls inferred from this helper
			if not localPlayer:GetAttribute("SprintEnabled") then
				v2 = false
				return
			end

			localPlayer:SetAttribute("Sprinting", sprinting)
			v4.t = sprinting and 50 or 16
		end

		Scheduler.add("CharacterMovement", RunService.Heartbeat, function()
			local character = localPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			local cutsceneMovementLocked = localPlayer:GetAttribute("CutsceneMovementLocked") == true

			if character and character:GetAttribute("Emoting") and not cutsceneMovementLocked then
				return
			end

			local sprintEnabled = localPlayer:GetAttribute("SprintEnabled")
			local v5 = cutsceneMovementLocked or character and character:GetAttribute("MovementLocked")

			if humanoid then
				if v5 then
					humanoid.WalkSpeed = 0
					humanoid.JumpPower = 0
				elseif sprintEnabled then
					humanoid.WalkSpeed = v4.p
					humanoid.JumpPower = 50
				else
					humanoid.WalkSpeed = 16
					humanoid.JumpPower = 50
				end
			end
		end)

		Mobile.Signals.Run:Connect(function()
			v2 = not v2
			setSprint(v2) -- inferred equivalent call
		end)

		HotKey.new("Sprint", Enum.KeyCode.ButtonL3).Pressed:Connect(function(p)
			v2 = p
			setSprint(v2) -- inferred equivalent call
		end)

		Chat:RegisterChatCallback(Enum.ChatCallbackType.OnCreatingChatWindow, function()
			return { BubbleChatEnabled = true }
		end)

		StarterGui:SetCoreGuiEnabled(emotesMenu, false)
		StarterGui:SetCoreGuiEnabled(backpack, false)
		StarterGui:SetCoreGuiEnabled(playerList, false)

		if SharedGameConstants.GAME_ID ~= game.GameId then
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Captures, false)
		end

		Network.Channel("Chat"):On("Message", function(p: string)
			TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXGeneral"):DisplaySystemMessage(p)
		end)

		TextChatService:WaitForChild("ChatInputBarConfiguration"):GetPropertyChangedSignal("IsFocused"):Connect(function()
			Network.Channel("Chat"):FireServer("Typing", TextChatService.ChatInputBarConfiguration.IsFocused)
		end)

		local function findRoot(hit) -- 1 equivalent call inferred from this helper
			local model = hit:FindFirstAncestorOfClass("Model")
			return model and model:FindFirstChild("HumanoidRootPart")
		end

		if Profiles.ShouldShow() and v then
			local flag = false

			local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if gameProcessed then
					return
				end

				local userInputType = input.UserInputType

				if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
					if flag then
						flag = false
						Profiles.Disable()
					elseif v3 then
						flag = true
						Profiles.Enable(v3)
					end
				end
			end)

			Render:Add("Profiles", Enum.RenderPriority.Last, function()
				local v5 = whitelist:CastMouse()

				if not v5 then
					return
				end

				local hit = v5.Hit

				if hit then
					hit = findRoot(hit) -- inferred equivalent call
				end

				local playerFromCharacter = hit and Players:GetPlayerFromCharacter(hit.Parent)

				if playerFromCharacter and playerFromCharacter ~= localPlayer then
					if UserInputService.MouseEnabled then
						PlayerHoverHintStore.setVisible(not hit:FindFirstChild("Profile"))
					end

					v3 = playerFromCharacter
				else
					v3 = nil
					PlayerHoverHintStore.setVisible(false)
				end
			end)

			Profiles.stopSignal:Connect(function()
				PlayerHoverHintStore.setVisible(false)
				inputBeganConnection:Disconnect()
				Render:Remove("Profiles")
			end)
		end

		Render:Add("Buttons", Enum.RenderPriority.Last, Buttons.Update)
	end
}

task.spawn(SharedInputController.init)

return SharedInputController