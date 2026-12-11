local LevelPreviewNavigation = {}

function LevelPreviewNavigation.createInitialState()
	return { level = 0, path = nil, choosingPath = false, lastPath = 1 }
end

local function hasBranch(p): boolean -- 6 equivalent calls inferred from this helper
	return p.branchLevel ~= nil and p.pathCount > 1
end

local function getPreferredPath(data, p) -- 2 equivalent calls inferred from this helper
	return (math.clamp(data.path or data.lastPath or 1, 1, (math.max(p.pathCount, 1))))
end

function LevelPreviewNavigation.next(data, p)
	if data.choosingPath then
		return data
	end

	if math.max(p.maxLevel, 0) <= data.level then
		return {
			level = 0,
			path = nil,
			choosingPath = false,
			lastPath = data.path or data.lastPath
		}
	end

	local branchLevel = p.branchLevel

	if hasBranch(p) and branchLevel and data.level == branchLevel - 1 then -- inferred equivalent call
		return {
			level = data.level,
			path = nil,
			choosingPath = true,
			lastPath = data.path or data.lastPath
		}
	end

	local level = data.level + 1
	local path

	if branchLevel and branchLevel <= level then
		path = getPreferredPath(data, p) -- inferred equivalent call
	end

	return { level = level, path = path, choosingPath = false, lastPath = data.lastPath }
end

function LevelPreviewNavigation.previous(data, p)
	local branchLevel = p.branchLevel

	if data.choosingPath then
		return { level = data.level, path = nil, choosingPath = false, lastPath = data.lastPath }
	end

	if data.level <= 0 then
		local level = math.max(p.maxLevel, 0)
		local branch = hasBranch(p) -- inferred equivalent call
		local path

		if branch and branchLevel and branchLevel <= level then
			path = getPreferredPath(data, p) -- inferred equivalent call
		end

		return {
			level = level,
			path = path,
			choosingPath = false,
			lastPath = path or data.lastPath
		}
	else
		if hasBranch(p) and branchLevel and data.level == branchLevel then -- inferred equivalent call
			return {
				level = branchLevel - 1,
				path = nil,
				choosingPath = true,
				lastPath = data.path or data.lastPath
			}
		end

		local level = data.level - 1
		local path

		if branchLevel and branchLevel <= level then
			path = data.path
		end

		return {
			level = level,
			path = path,
			choosingPath = false,
			lastPath = data.path or data.lastPath
		}
	end
end

function LevelPreviewNavigation.selectPath(p, p2, p3: number)
	local branchLevel = p2.branchLevel

	if p.choosingPath and hasBranch(p2) and branchLevel and not (p3 < 1 or p2.pathCount < p3) then -- inferred equivalent call
		return { level = branchLevel, path = p3, choosingPath = false, lastPath = p3 }
	end

	return p
end

function LevelPreviewNavigation.getIndicatorCount(p)
	return math.max(p.maxLevel, 0) + 1 + (hasBranch(p) and 1 or 0) -- inferred equivalent call
end

function LevelPreviewNavigation.getIndicatorIndex(p, p2)
	local branchLevel = p2.branchLevel

	if not (hasBranch(p2) and branchLevel) then -- inferred equivalent call
		return (math.clamp(p.level + 1, 1, LevelPreviewNavigation.getIndicatorCount(p2)))
	end

	if p.choosingPath then
		return branchLevel + 1
	end

	local v = branchLevel <= p.level and 1 or 0
	return (math.clamp(p.level + 1 + v, 1, LevelPreviewNavigation.getIndicatorCount(p2)))
end

return LevelPreviewNavigation