local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local AudioUtil = require(ReplicatedStorage.Shared.Modules.AudioUtil)
local Communication = require(ReplicatedStorage.Shared.Data.Communication)

local CommunicationAvailability = require(ReplicatedStorage.Client.Modules.CommunicationAvailability)
local CommunicationConfig = require(ReplicatedStorage.Shared.Data.CommunicationConfig)

local CommunicationStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CommunicationStore)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local ToastController = require(ReplicatedStorage.Client.Controllers.Shared.ToastController)

local CommunicationController = {}

local channel = NewNetwork.Channel("Communication")
local v = workspace.Type.Value == "Game"
local towerReplicatorModule = nil

local CameraFocus = CommunicationConfig.CameraFocus
local BindName = CameraFocus.BindName
local TweenTime = CameraFocus.TweenTime
local HoldTime = CameraFocus.HoldTime
local SoundGroup = CommunicationConfig.SoundGroup
local LocalPlayer = Players.LocalPlayer

local v2 = 0
local v3 = nil
local v4 = nil
local completedConnection = nil
local id = nil
local flag = false
local v5 = nil

local function getTowerReplicatorModule() -- 1 equivalent call inferred from this helper
	if not towerReplicatorModule then
		local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)
		towerReplicatorModule = TowerReplicator
	end

	return towerReplicatorModule
end

local function getAttachmentPosition(humanoidRootPart) -- 2 equivalent calls inferred from this helper
	local height = humanoidRootPart:FindFirstChild("Height") or humanoidRootPart:FindFirstChild("HeightOffset")

	if height and height:IsA("Attachment") then
		return height.WorldPosition
	end

	return nil
end

local function getModelPosition(instance)
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart") or instance.PrimaryPart

	if not humanoidRootPart then
		return instance:GetPivot().Position
	end

	return getAttachmentPosition(humanoidRootPart) or humanoidRootPart.Position -- inferred equivalent call
end

local function isOtherPlayerSuggestion(p): boolean -- 2 equivalent calls inferred from this helper
	return p ~= nil and p.sourceUserId ~= LocalPlayer.UserId
end

local function shouldHideSuggestion(p): boolean -- 1 equivalent call inferred from this helper
	return SettingsController.Game:Get("Hide suggestions") == true and p ~= nil and p.sourceUserId ~= LocalPlayer.UserId
end

local function getVisibleSuggestions(result)
	if SettingsController.Game:Get("Hide suggestions") ~= true then
		return result
	end

	local result2 = {}

	for _, item in result do
		if not isOtherPlayerSuggestion(item) then -- inferred equivalent call
			table.insert(result2, item)
		end
	end

	return result2
end

function CommunicationController.getSuggestionPosition(p)
	local data = p and p.data

	if data and typeof(data.position) == "Vector3" then
		return data.position
	end

	local towerUID = p and (p.towerUID or data and data.towerUID)

	if not (towerUID and v) then
		return nil
	end

	local towerByUID = getTowerReplicatorModule().getTowerByUID(towerUID) -- inferred equivalent call

	if towerByUID and towerByUID.Model then
		local model = towerByUID.Model
		local humanoidRootPart = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
		local v6

		if not humanoidRootPart then
			return model:GetPivot().Position
		end

		v6 = getAttachmentPosition(humanoidRootPart) -- inferred equivalent call
		return v6 or humanoidRootPart.Position
	end

	return nil
end

local function playSuggestionSound(p)
	if p.targetUserId ~= LocalPlayer.UserId then
		return
	end

	local typeSound = Communication.getTypeSound(p.type)

	if not typeSound then
		return
	end

	AudioUtil.playSoundOneShot(typeSound, SoundGroup, { volume = 1 })
end

local function showSentSuggestionNotification(data)
	if data.sourceUserId ~= LocalPlayer.UserId then
		return
	end

	local data2 = data.data or {}
	local v6 = nil

	if data.type == Communication.Type.UseAbility then
		v6 = `use {data2.abilityName or "an ability"}`
	elseif data.type == Communication.Type.UseConsumable then
		v6 = `use {data2.consumableName or "a consumable"}`
	end

	if not v6 then
		return
	end

	Notification.Create({
		Text = `Suggested {data.targetName or "a teammate"} to {v6}.`
	})
end

local function stopCameraFocus()
	v2 += 1

	if v3 then
		v3:Cancel()
		v3 = nil
	end

	if completedConnection then
		completedConnection:Disconnect()
		completedConnection = nil
	end

	if flag then
		RunService:UnbindFromRenderStep(BindName)
		flag = false
	end

	if v4 then
		v4:Destroy()
		v4 = nil
	end

	local currentCamera = workspace.CurrentCamera

	if currentCamera and v5 then
		currentCamera.CameraType = v5.cameraType
		currentCamera.CameraSubject = v5.cameraSubject
	end

	v5 = nil
	id = nil
end

function CommunicationController.open(flag2: boolean?)
	if CommunicationAvailability.canUse() then
		CommunicationStore.setOpen(true, flag2)
	else
		CommunicationStore.setOpen(false)
	end
end

function CommunicationController.close()
	CommunicationStore.setOpen(false)
end

function CommunicationController.toggle(flag2: boolean?)
	if CommunicationAvailability.canUse() then
		CommunicationStore.toggle(flag2)
	else
		CommunicationStore.setOpen(false)
	end
end

function CommunicationController.requestSuggestion(p)
	if v and CommunicationAvailability.canUse() then
		CommunicationController.close()
		channel:fireServer("RequestSuggestion", p)
	end
end

function CommunicationController.dismiss(p: string)
	if p == id then
		stopCameraFocus()
	end

	CommunicationStore.dismissNotification(p)
	channel:fireServer("DismissSuggestion", p)
end

function CommunicationController.focusSuggestion(p)
	if not p then
		return
	end

	stopCameraFocus()

	CommunicationStore.focusSuggestion(p.id)

	local suggestionPosition = CommunicationController.getSuggestionPosition(p)
	local currentCamera = workspace.CurrentCamera

	if not (suggestionPosition and currentCamera) then
		return
	end

	local cframe = CFrame.lookAt(suggestionPosition + Vector3.new(0, 35, 38), suggestionPosition)
	local v6 = v2 + 1
	v2 = v6
	id = p.id

	v5 = { cameraType = currentCamera.CameraType, cameraSubject = currentCamera.CameraSubject }

	local cframeValue = Instance.new("CFrameValue")
	cframeValue.Value = currentCamera.CFrame
	v4 = cframeValue

	currentCamera.CameraType = Enum.CameraType.Scriptable

	RunService:BindToRenderStep(BindName, Enum.RenderPriority.Camera.Value + 1, function()
		if workspace.CurrentCamera ~= currentCamera or v6 ~= v2 then
			return
		end

		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CFrame = cframeValue.Value
	end)
	flag = true

	local tween = TweenService:Create(
		cframeValue,
		TweenInfo.new(TweenTime, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
		{ Value = cframe }
	)

	v3 = tween
	completedConnection = tween.Completed:Connect(function(p2)
		if v6 ~= v2 or p2 ~= Enum.PlaybackState.Completed then
			return
		end

		task.delay(HoldTime, function()
			if v6 == v2 then
				stopCameraFocus()
			end
		end)
	end)

	tween:Play()
end

local function connectGameEvents()
	channel:onEvent("SuggestionCreated", function(p)
		if shouldHideSuggestion(p) then -- inferred equivalent call
			return
		end

		CommunicationStore.addSuggestion(p)
		playSuggestionSound(p)
		showSentSuggestionNotification(p)
	end)

	channel:onEvent("SuggestionRemoved", function(p)
		if p == id then
			stopCameraFocus()
		end

		CommunicationStore.removeSuggestion(p)
	end)

	channel:onEvent("SuggestionRejected", function(p)
		if p.reason == "This tower is already max level!" then
			Notification.Create({ Text = p.reason, Color = Color3.fromRGB(255, 0, 0) })
		else
			ToastController.showToast({
				title = "Communication",
				description = p.reason or "Could not send suggestion.",
				duration = 4
			})
		end
	end)

	channel:onEvent("CooldownUpdated", function(p, p2)
		CommunicationStore.updateCooldown(p, p2)
	end)

	SettingsController.Game:On("Hide suggestions", function(p)
		if p ~= true then
			return
		end

		local v6 = id and CommunicationStore.getState().suggestions[id]

		if v6 and isOtherPlayerSuggestion(v6) then -- inferred equivalent call
			stopCameraFocus()
		end

		CommunicationStore.removeSuggestions(isOtherPlayerSuggestion)
	end)

	task.defer(function()
		local success, result = pcall(function()
			return channel:invokeServer("RequestSnapshot")
		end)

		if success and typeof(result) == "table" then
			CommunicationStore.setSuggestions(getVisibleSuggestions(result))
		end
	end)
end

if v then
	task.spawn(connectGameEvents)
end

return CommunicationController