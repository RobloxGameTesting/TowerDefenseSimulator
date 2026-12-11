local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local AudioUtil = require(ReplicatedStorage.Shared.Modules.AudioUtil)

local v = {
	"Ambience",
	"Communication",
	"Cutscene",
	"DJ",
	"Emotes",
	"Enemies",
	"Music",
	"Towers",
	"Yapping",
	"Stickers"
}

local v2 = {}

local function ensureCompatibilitySoundGroup(name: string)
	if v2[name] then
		return v2[name]
	end

	local soundGroup = SoundService:FindFirstChild(name)

	if soundGroup and soundGroup:IsA("SoundGroup") then
		v2[name] = soundGroup
		return soundGroup
	end

	local soundGroup2 = Instance.new("SoundGroup")
	soundGroup2.Name = name
	soundGroup2.Parent = SoundService
	v2[name] = soundGroup2
	return soundGroup2
end

local SoundSettingController = {
	init = function()
		if not RunService:IsClient() then
			return
		end

		local audioDeviceOutput = AudioUtil.createAudioDeviceOutput()
		local soundGroupLink = AudioUtil.createSoundGroupLink(audioDeviceOutput, "master")
		soundGroupLink.Volume = 1

		for _, childName in v do
			if not AudioUtil.getSoundGroup(childName) then
				AudioUtil.createSoundGroupLink(audioDeviceOutput, childName, soundGroupLink)
			end

			if v2[childName] then
				local _ = v2[childName]
			else
				local soundGroup = SoundService:FindFirstChild(childName)

				if soundGroup and soundGroup:IsA("SoundGroup") then
					v2[childName] = soundGroup
				else
					local soundGroup2 = Instance.new("SoundGroup")
					soundGroup2.Name = childName
					soundGroup2.Parent = SoundService
					v2[childName] = soundGroup2
				end
			end
		end

		local function bridgeVolume(childName: string)
			local soundGroup = SoundService:FindFirstChild(childName)

			if not (soundGroup and soundGroup:IsA("SoundGroup")) then
				return
			end

			local v3 = { childName }

			local function apply() -- 1 equivalent call inferred from this helper
				for _, v4 in v3 do
					local soundGroup2 = AudioUtil.getSoundGroup(v4)

					if soundGroup2 then
						soundGroup2.Volume = soundGroup.Volume
					end
				end
			end

			apply() -- inferred equivalent call
			soundGroup:GetPropertyChangedSignal("Volume"):Connect(apply)
		end

		for _, v3 in v do
			bridgeVolume(v3)
		end
	end
}

task.spawn(SoundSettingController.init)
return SoundSettingController