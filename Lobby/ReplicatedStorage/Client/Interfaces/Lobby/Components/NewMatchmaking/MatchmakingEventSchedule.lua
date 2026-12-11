local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Data.Nights.Types)

local MatchmakingEventSchedule = {}

local success, nights = pcall(require, ReplicatedStorage.Shared.Data.Nights)

if not success then
	warn(`[NewMatchmaking] Night schedule unavailable; ignoring event schedules: {nights}`)
end

function MatchmakingEventSchedule.getNights(p: string?)
	if p and success then
		return nights.Nights[p]
	end

	return nil
end

function MatchmakingEventSchedule.isEventEnabled(p)
	if not p.enabled then
		return false
	end

	if not (p.eventNight and success) then
		return true
	end

	local night = nights.Nights[p.eventNight]

	if night then
		return nights.isNightsActive(night)
	end

	warn(`[NewMatchmaking] No night schedule named "{p.eventNight}"; hiding the event.`)
	return false
end

function MatchmakingEventSchedule.hasNight(p: string?, p2: number): boolean
	local nights2 = MatchmakingEventSchedule.getNights(p)
	return nights2 == nil or nights2.nights[p2] ~= nil
end

function MatchmakingEventSchedule.getReleaseTimesFrom(p)
	local unixTimestamps = {}

	if not p then
		return unixTimestamps
	end

	for k, night in p.nights do
		if night.startsAt then
			unixTimestamps[k] = night.startsAt.UnixTimestamp
		end
	end

	return unixTimestamps
end

function MatchmakingEventSchedule.getReleaseTimes(p: string?)
	return MatchmakingEventSchedule.getReleaseTimesFrom(MatchmakingEventSchedule.getNights(p))
end

return MatchmakingEventSchedule