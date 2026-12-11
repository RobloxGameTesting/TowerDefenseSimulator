local StoryFirstClearReward = {}

function StoryFirstClearReward.isFirstClear(p, p2: number, p3: number): boolean
	if typeof(p) ~= "table" then
		return false
	end

	local storyMode = p.StoryMode

	if typeof(storyMode) ~= "table" then
		return true
	end

	local chapters = storyMode.Chapters

	if typeof(chapters) ~= "table" then
		return true
	end

	local chapter = chapters[p2]

	if typeof(chapter) ~= "table" then
		return true
	end

	local missions = chapter.Missions
	return typeof(missions) ~= "table" or missions[p3] == nil
end

function StoryFirstClearReward.getAmount(p, p2: number, p3: number, flag: boolean, p4: number)
	if flag and StoryFirstClearReward.isFirstClear(p, p2, p3) then
		return p4
	end

	return 0
end

return StoryFirstClearReward