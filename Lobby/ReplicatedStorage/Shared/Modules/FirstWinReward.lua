local FirstWinReward = {}

function FirstWinReward.isFirstWin(p, p2: string, p3: string, flag: boolean): boolean
	if not flag or typeof(p) ~= "table" then
		return false
	end

	local progressionStats = p.ProgressionStats
	local maps = progressionStats and progressionStats.Maps

	if typeof(maps) ~= "table" then
		return false
	end

	local formatted = `{p2}/{p3}`

	for _, map in maps do
		if typeof(map) ~= "table" then
			continue
		end

		local bestTime = map.bestTime

		if typeof(bestTime) == "table" and bestTime[formatted] ~= nil then
			return false
		end
	end

	return true
end

function FirstWinReward.getMultiplier(flag: boolean, p)
	if not flag or typeof(p) ~= "table" then
		return 1
	end

	local firstWinMultiplier = p.FirstWinMultiplier

	if
		typeof(firstWinMultiplier) == "number"
		and not (firstWinMultiplier < 1)
		and firstWinMultiplier == firstWinMultiplier
	then
		return firstWinMultiplier
	end

	return 1
end

return FirstWinReward