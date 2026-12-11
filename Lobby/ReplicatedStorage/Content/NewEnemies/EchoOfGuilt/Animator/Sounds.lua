local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Sounds = {}

local v = {
	HarshSunIntro = 127288457519358,
	HarshSunLoop = 113441668434246,
	SolarFlare = 106135145652236,
	HeatWaveLoop = 107510816371016,
	HeatWaveSlam = 136898129797843,
	ReinforcementsTransient = 136915481179219,
	Reinforcements = 134686499450143
}

local v2 = { HarshSunLoop = true, HeatWaveLoop = true }

local v3 = { HarshSunIntro = 0.6, HarshSunLoop = 0.35 }

function Sounds.warm(parent)
	local result = {}

	for k, v4 in v do
		local audioPlayer = Instance.new("AudioPlayer")
		audioPlayer.Name = k .. "Resident"
		audioPlayer.Asset = `rbxassetid://{v4}`
		audioPlayer.Parent = parent
		table.insert(result, audioPlayer)
	end

	return result
end

function Sounds:play(name: string, parent, startTime: number)
	local attachment = Instance.new("Attachment")
	attachment.Name = name .. "Audio"
	attachment.Parent = parent
	local looped = v2[name] == true
	local create = EasySound.Create
	local v4 = {
		id = v[name],
		name = name,
		parent = attachment,
		looped = looped,
		volume = v3[name],
		startTime = 0,
		soundGroupName = "Enemies"
	}

	if looped then
		startTime = nil
	end

	v4.startTime = startTime
	local v5 = create(v4)

	self[v5] = attachment

	if not looped then
		v5.Ended:Once(function()
			task.defer(Sounds.stop, self, v5)
		end)
	end

	v5:Play()
	return v5
end

function Sounds:stop(instance)
	local v4 = self[instance]

	if not v4 then
		return
	end

	self[instance] = nil
	instance:Destroy()
	v4:Destroy()
end

function Sounds.fade(instance, volume: number, duration: number, p: number)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, p),
		{ Volume = volume }
	)

	tween:Play()
	return function()
		tween:Cancel()
	end
end

return Sounds