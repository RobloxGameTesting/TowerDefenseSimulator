local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
require(ReplicatedStorage.Shared.Data.MusicTracks)
local MusicPlayback = {}

function MusicPlayback.configure(p, data)
	local startPosition = data.StartPosition or 0
	local loopEnd = data.LoopEnd or p.TimeLength

	p.PlaybackRegionsEnabled = false
	p.PlaybackRegion = NumberRange.new(startPosition, loopEnd)
	p.LoopRegion = NumberRange.new(data.LoopPoint or 0, loopEnd)
	p.TimePosition = startPosition
	p.PlaybackRegionsEnabled = data.LoopPoint ~= nil or data.LoopEnd ~= nil or data.StartPosition ~= nil
end

function MusicPlayback.fadeIn(instance, duration: number)
	instance.Volume = 0
	local tween = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Volume = 0.6
	})

	tween:Play()
	return tween
end

function MusicPlayback.fadeOut(instance, duration: number)
	local tween = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Volume = 0
	})

	tween:Play()
	return tween
end

return MusicPlayback