local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AudioPreloader = require(ReplicatedStorage.Shared.Modules.AudioPreloader)
local SessionAudioPayload = require(ReplicatedStorage.Shared.Modules.SessionAudioPayload)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)

local v = { "Troops", "Units", "NewEnemies", "Enemies" }

local function dialogueVoicesEnabled(): boolean
	local success, result = pcall(function()
		return SettingsController.Game:Get("Dialog")
	end)

	return not success or result ~= false
end

local function queuePayload(p)
	local clone = table.clone(p.Priority)
	table.move(p.Rest, 1, #p.Rest, #clone + 1, clone)
	local success, result = pcall(function()
		return SettingsController.Game:Get("Dialog")
	end)

	if success and result == false then
		clone = SessionAudioPayload.withoutVoices(p, clone)
	end

	AudioPreloader:queue(clone)
end

local function watchSessionAudio()
	local replicatorFolder = SessionAudioPayload.getReplicatorFolder(60)

	if not replicatorFolder then
		return
	end

	local function refresh() -- 1 equivalent call inferred from this helper
		local v2 = SessionAudioPayload.read(replicatorFolder)

		if v2 then
			queuePayload(v2)
		end
	end

	replicatorFolder:GetAttributeChangedSignal(SessionAudioPayload.STATE_NAME):Connect(refresh)
	refresh() -- inferred equivalent call
end

local function watchModelFolder(instance, childName: string)
	local child = instance:WaitForChild(childName, 60)

	if not child then
		return
	end

	child.DescendantAdded:Connect(function(sound)
		if sound:IsA("Sound") then
			AudioPreloader:queue({ sound.SoundId })
		end
	end)

	AudioPreloader:queue(AudioPreloader.collectSoundIds(child))
end

task.spawn(watchSessionAudio)

task.spawn(function()
	local assets = ReplicatedStorage:WaitForChild("Assets", 60)

	if not assets then
		return
	end

	for _, v2 in v do
		task.spawn(watchModelFolder, assets, v2)
	end
end)

return nil