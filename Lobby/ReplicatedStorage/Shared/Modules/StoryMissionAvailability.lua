local v = { LOCK_REASON = "This mission is not available yet." }

function v.isMissionReleased(p, p2: number, p3: number): boolean
	local mission = p.Missions[p2]

	if not mission then
		return false
	end

	local startsAt = mission.StartsAt
	return startsAt == nil or typeof(startsAt) == "DateTime" and startsAt.UnixTimestamp <= p3
end

function v.getMissionLockReason(p, p2: number, p3: number): nil | string
	if v.isMissionReleased(p, p2, p3) then
		return nil
	end

	return "This mission is not available yet."
end

return table.freeze(v)