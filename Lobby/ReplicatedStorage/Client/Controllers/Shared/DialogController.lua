local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Dialogue")

local DialogStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.DialogStore)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local LocalPlayer = Players.LocalPlayer

local DialogController = {}

local function getWordCount(value: string) -- 2 equivalent calls inferred from this helper
	local count = 0

	for _ in string.gmatch(value, "%S+") do
		count += 1
	end

	return (math.max(5, count))
end

function DialogController.GetDialogDelay(list: string)
	return #list * 0.02 + getWordCount(list) / 3 -- inferred equivalent call
end

local function canQueueDialog(p): boolean -- 1 equivalent call inferred from this helper
	return p.OverrideSetting == true or SettingsController.Game:Get("Dialog") ~= false
end

local function shouldForceDialog(p) -- 1 equivalent call inferred from this helper
	local forceDialogUserIds = p.ForceDialogUserIds
	return forceDialogUserIds and forceDialogUserIds[tostring(LocalPlayer.UserId)] == true
end

function DialogController.Queue(dialog, p: number?)
	if not canQueueDialog(dialog) then -- inferred equivalent call
		return
	end

	local v = #dialog.Text * 0.02
	local v2 = getWordCount(dialog.Text) / 3 -- inferred equivalent call

	local current = DialogStore.getCurrent()

	local duration = p or v + v2

	if duration < v then
		duration += v
	end

	DialogStore.add({
		id = HttpService:GenerateGUID(false),
		duration = duration,
		dialog = dialog,
		OverrideSetting = dialog.OverrideSetting,
		skipLast = current and current.duration == 1e999
	})
end

local v = GameState.Replicator:Get("GameOver") == true

function DialogController.init()
	GameState.Replicator:GetStateChangedSignal("GameOver"):Connect(function(p)
		v = p == true

		if v then
			DialogStore.clear()
		end
	end)

	SettingsController.Game:On("Dialog", function(flag: boolean)
		if flag == false then
			DialogStore.clearDisabled()
		end
	end)

	channel:On("Skip", function(flag: boolean)
		DialogStore.skip(flag)
	end)

	channel:On("Show", function(p)
		if v then
			return
		end

		if shouldForceDialog(p) then -- inferred equivalent call
			p.Dialog.OverrideSetting = true
		end

		DialogController.Queue(p.Dialog, p.Duration)
	end)

	channel:On("Enable", function(items)
		for _, item in items do
			DialogController.Queue(item, item.Wait)
		end
	end)

	channel:On("Clear", function(_)
		DialogStore.clear()
	end)
end

DialogController.init()
return DialogController