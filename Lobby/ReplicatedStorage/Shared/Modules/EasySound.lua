local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AudioPreloader = require(ReplicatedStorage.Shared.Modules.AudioPreloader)
local AudioUtil = require(ReplicatedStorage.Shared.Modules.AudioUtil)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SpatialAudio = require(ReplicatedStorage.Shared.Modules.SpatialAudio)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local function resolveNumericId(value)
	if typeof(value) == "number" then
		return value
	end

	local v = tonumber(value)

	if v then
		return v
	end

	local match = tostring(value):match("rbxassetid://(%d+)")
	assert(match, "EasySound: Could not resolve numeric sound id from '" .. tostring(value) .. "'")
	local v2 = tonumber(match)
	assert(v2, "EasySound: extracted numeric id was nil")
	return v2
end

local function resolveAnchor(parent, position: Vector3?)
	if parent then
		if parent:IsA("BasePart") or parent:IsA("Attachment") then
			return parent, false
		end
	elseif position then
		local tempSoundAnchor = Instance.new("Attachment")
		tempSoundAnchor.Name = "TempSoundAnchor"
		tempSoundAnchor.WorldCFrame = CFrame.new(position)
		tempSoundAnchor.Parent = workspace
		return tempSoundAnchor, true
	end

	return nil, nil
end

local EasySound = {}

local v = {}
local nows = {}

local _ = false

function EasySound:Play(p: number?)
	_ = true
	local v2 = EasySound.Create(self)
	_ = false
	local function doPlay() -- 1 equivalent call inferred from this helper
		if v2.Parent then
			v2:Play()
		end
	end

	if p then
		TimescaleUtilities.Delay(p, doPlay)
		return v2
	end

	doPlay() -- inferred equivalent call
	return v2
end

function EasySound.Create(data)
	local emitter = data.emitter
	local distanceAttenuation

	if emitter and (emitter.RollOffMode == nil or emitter.RollOffMode == Enum.RollOffMode.Linear) then
		local rollOffMinDistance = emitter.RollOffMinDistance or 5
		local rollOffMaxDistance = emitter.RollOffMaxDistance or 55

		local v2 = type(rollOffMinDistance) == "number"
			and rollOffMinDistance >= 0
			and type(rollOffMaxDistance) == "number"
			and rollOffMinDistance < rollOffMaxDistance
			and rollOffMaxDistance < 1e999
		assert(v2, "emitter distances must be finite with 0 <= RollOffMinDistance < RollOffMaxDistance")

		distanceAttenuation = SpatialAudio.linear(rollOffMinDistance, rollOffMaxDistance)
	end

	local playbackSpeed = data.playbackSpeed or 1

	local v2 = data.timeScaled == nil or data.timeScaled
	local audioGroup = data.audioGroup or data.soundGroupName
	local position = data.position

	local anchor, v3 = resolveAnchor(data.parent, position)

	local id = data.id
	local v4

	if typeof(id) == "number" then
		v4 = id
	else
		v4 = tonumber(id)

		if not v4 then
			local match = tostring(id):match("rbxassetid://(%d+)")
			assert(match, "EasySound: Could not resolve numeric sound id from '" .. tostring(id) .. "'")
			v4 = tonumber(match)
			assert(v4, "EasySound: extracted numeric id was nil")
		end
	end

	local v5

	if anchor then
		v5 = AudioUtil.createSpatialSound(v4, anchor, audioGroup, {
			preset = "close",
			distanceAttenuation = distanceAttenuation
		})
	else
		v5 = AudioUtil.createSound(v4, audioGroup)
	end

	v5.Name = data.name or v5.Name
	v5.Volume = data.volume or 1
	v5.Looping = data.looped or false

	v5:SetAttribute("TimeScaleEnabled", v2)

	if not v5.Looping then
		local now = os.clock()
		local v6 = v[v4] or 0
		local v7 = nows[v4]

		local v8 = not (v6 > 0) and 1 or 1 / math.sqrt((math.min(v6 + 1, 12)))

		if v7 and now - v7 < 0.035 then
			v8 *= 0.75
		end

		v5.Volume = (data.volume or 1) * v8

		v[v4] = v6 + 1
		nows[v4] = now

		if not v5.Looping then
			v5.Ended:Once(function()
				local v9 = v[v4]

				if v9 then
					if v9 <= 1 then
						v[v4] = nil
					else
						v[v4] = v9 - 1
					end
				end
			end)
		end
	end

	v5.PlaybackSpeed = playbackSpeed * (v2 and GameState and GameState.TimeScale or 1)

	if data.startTime then
		v5.TimePosition = data.startTime
	end

	if v2 then
		v5:SetAttribute("PlaybackSpeed", playbackSpeed)
		AudioUtil.bindTimeScale(v5, playbackSpeed)
	end

	if v3 or data.destroyOnEnd then
		local function destroyTempAnchor() -- 1 equivalent call inferred from this helper
			if v3 and anchor and anchor.Parent then
				anchor:Destroy()
			end
		end
		v5.Ended:Once(function()
			if v2 then
				v5:SetAttribute("PlaybackSpeed", nil)
			end

			AudioUtil.cleanupAudioPlayer(v5)
			destroyTempAnchor() -- inferred equivalent call
		end)
	end

	return v5
end

function EasySound.Preload(p)
	AudioPreloader:queue(p)
end

function EasySound:Destroy()
	if self and self:IsDescendantOf(game) then
		AudioUtil.cleanupAudioPlayer(self)
	end
end

EasySound.bindTimeScale = AudioUtil.bindTimeScale

return EasySound