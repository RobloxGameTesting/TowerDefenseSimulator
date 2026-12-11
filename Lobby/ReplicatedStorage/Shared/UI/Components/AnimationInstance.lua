return function(data)
	local v = data.Track

	if not v then
		v = Instance.new("Animation")
		v.AnimationId = string.format("rbxassetid://%d", data.Id or 0)
	end

	local track = data.Target:LoadAnimation(v)
	track.Looped = data.Looped or true

	if not data.Track then
		track.Destroying:Connect(function()
			v:Destroy()
		end)
	end

	if data.TimePosition then
		track.TimePosition = data.TimePosition
	end

	track:Play(0)

	if data.Paused then
		track:AdjustSpeed(0)
		track.TimePosition = data.TimePosition or 0
	end

	return track
end