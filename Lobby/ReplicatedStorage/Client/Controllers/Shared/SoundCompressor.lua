local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MusicController = require(ReplicatedStorage.Client.Controllers.Shared.MusicController)

local Charm = require(ReplicatedStorage.Packages.Charm)
local EnemiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.EnemiesStore)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local v = {
	Dialog = {
		{ Attack = 0.08, Release = 0.02, Threshold = 20, MaxImpact = 0.19 }
	}
}

local v2 = { Yapping = true }

local v3 = false

local lerped = 1

local function getDialogVolume(groupAudios) -- 1 equivalent call inferred from this helper
	for k in groupAudios do
		if k.Name == "Yapping" then
			return k.Volume
		end
	end

	return 1
end

local function isDialogAudioActive(threshold: number, p: number): boolean
	if p <= 0 then
		return false
	end

	for _, sound in CollectionService:GetTagged("Dialog") do
		if sound:IsA("Sound") and (sound.IsPlaying or threshold < sound.PlaybackLoudness * p) then
			return true
		end
	end

	return false
end

local v4 = {
	Dialog = function(data)
		local groupAudios = MusicController.GroupAudios

		local dialogAudioActive = isDialogAudioActive(data.Threshold, getDialogVolume(groupAudios)) -- inferred equivalent call

		if dialogAudioActive or v3 then
			lerped = Math.lerp(lerped, data.MaxImpact, data.Attack)
		else
			lerped = Math.lerp(lerped, 1, data.Release)
		end

		for k, groupAudio in groupAudios do
			if v2[k.Name] or k.Volume == 0 then
				continue
			end

			if k.Name == "Music" and v3 and not dialogAudioActive then
				k.Volume = groupAudio - 0
			else
				k.Volume = groupAudio * lerped - 0
			end
		end
	end
}
local SoundCompressor = {
	init = function()
		Charm.listen(EnemiesStore.getState, function(list)
			v3 = #list > 0
		end)

		Scheduler.add("SoundCompressor", RunService.Heartbeat, function()
			for k, v5 in v do
				if not v4[k] then
					continue
				end

				for _, v6 in v5 do
					v4[k](v6)
				end
			end
		end)
	end
}

task.spawn(SoundCompressor.init)

return SoundCompressor