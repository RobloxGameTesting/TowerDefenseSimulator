local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI
local React = require(ui.React)

local joinBindings = React.joinBindings
local useCallback = React.useCallback

local function modifyNumberTransparency(p: number, p2: number) -- 2 equivalent calls inferred from this helper
	local v = 1 - (1 - p2) * (1 - p)

	if v < 0.01 then
		return 0
	end

	return if v > 0.99 then 1 else v
end

local function modifyNumberSequenceTransparency(p: number, sequence)
	local numberSequenceKeypoints = table.create(#sequence.Keypoints)

	for _, keypoint in pairs(sequence.Keypoints) do
		local time = keypoint.Time
		local envelope = keypoint.Envelope
		table.insert(
			numberSequenceKeypoints,
			NumberSequenceKeypoint.new(time, modifyNumberTransparency(p, keypoint.Value), envelope) -- inferred equivalent call
		)
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

return function(object)
	if object then
		return useCallback(function(value)
			local v = value or 0

			if typeof(v) == "number" then
				return object:map(function(p: number)
					return modifyNumberTransparency(p, v) -- inferred equivalent call
				end)
			end

			if typeof(v) == "NumberSequence" then
				return object:map(function(p: number)
					return modifyNumberSequenceTransparency(p, v)
				end)
			end

			if type(v) ~= "table" or not v.getValue then
				return nil
			end

			local v2 = typeof(v:getValue()) == "number" and modifyNumberTransparency or modifyNumberSequenceTransparency

			return joinBindings({ object, v }):map(function(list)
				return v2(list[1], list[2])
			end)
		end, { object })
	end

	return function(p)
		return p
	end
end