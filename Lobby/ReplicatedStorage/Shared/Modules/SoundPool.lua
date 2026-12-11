local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local SoundPool = {}
SoundPool.__index = SoundPool

function SoundPool.new(data)
	local size = data.size or 4
	local players = table.create(size)

	for i = 1, size do
		local v = EasySound.Create({
			id = data.id,
			parent = data.parent,
			name = "SoundPoolPlayer",
			volume = data.volume,
			looped = false,
			destroyOnEnd = false,
			playbackSpeed = 1,
			audioGroup = data.audioGroup or "Towers",
			timeScaled = data.timeScaled ~= false
		})

		v.Looping = false
		players[i] = v
	end

	return (setmetatable({ _playIndex = 1, _players = players }, SoundPool))
end

function SoundPool:play(p)
	local player = self._players[self._playIndex]
	self._playIndex += 1

	if self._playIndex > #self._players then
		self._playIndex = 1
	end

	if p then
		if p.playbackSpeed then
			player:SetAttribute("PlaybackSpeed", p.playbackSpeed)
		end

		if p.volume then
			player.Volume = p.volume
		end
	end

	player.TimePosition = 0
	player:Play()
	return player
end

function SoundPool:destroy()
	for _, player in self._players do
		if player and player.Parent then
			EasySound.Destroy(player)
		end
	end

	self._players = {}
end

return SoundPool