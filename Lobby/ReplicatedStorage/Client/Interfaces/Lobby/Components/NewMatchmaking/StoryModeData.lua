local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)
local StoryMissionAvailability = require(ReplicatedStorage.Shared.Modules.StoryMissionAvailability)

require(script.Parent.MatchmakingModel)

local v = nil

local StoryModeData = {}

local function formatThresholdTime(time: number) -- 1 equivalent call inferred from this helper
	local v2 = math.max(math.floor(time), 0)
	local v3 = math.floor(v2 / 60)
	local v4 = v2 % 60

	return string.format("%02d:%02d", v3, v4)
end

local function formatStarRequirement(k: number, item)
	if k <= 1 then
		return "Complete the mission."
	end

	if not item then
		return "Requirement unavailable."
	end

	local time = item.Time
	local health = item.Health or item.HealthPercentage

	if time and health then
		return `Finish within {formatThresholdTime(time)} with at least {math.round(health * 100)}% base health remaining.` -- inferred equivalent call
	elseif time then
		local v2 = math.max(math.floor(time), 0)
		local v3 = math.floor(v2 / 60)
		local v4 = v2 % 60

		return `Finish within {string.format("%02d:%02d", v3, v4)}.`
	elseif health then
		return `Finish with at least {math.round(health * 100)}% base health remaining.`
	else
		return "Complete the mission."
	end
end

local function buildStarRequirements(starThresholds)
	local starRequirements = { "Complete the mission." }

	for k, item in starThresholds do
		starRequirements[k] = formatStarRequirement(k, item)
	end

	return starRequirements
end

local function getMissionStars(p, sortedChapterNumber: number, k: number) -- 1 equivalent call inferred from this helper
	local chapters = p and p.Chapters
	local v2 = chapters and chapters[sortedChapterNumber]
	local missions = v2 and v2.Missions
	local v3 = missions and missions[k]
	local stars = v3 and v3.Stars

	if type(stars) == "number" then
		return (math.max(math.floor(stars), 0))
	end

	return 0
end

local function isMissionCompleted(p, p2: number, p3: number): boolean -- 6 equivalent calls inferred from this helper
	local chapters = p and p.Chapters
	local v2 = chapters and chapters[p2]
	local missions = v2 and v2.Missions

	return missions ~= nil and missions[p3] ~= nil
end

local function isMissionStarted(p, sortedChapterNumber: number, beforeMission: number): boolean -- 1 equivalent call inferred from this helper
	if isMissionCompleted(p, sortedChapterNumber, beforeMission) then -- inferred equivalent call
		return true
	end

	local chapters = p and p.Chapters
	local v2 = chapters and chapters[sortedChapterNumber]
	local startedMissions = v2 and v2.StartedMissions
	return startedMissions ~= nil and startedMissions[beforeMission] == true
end

local function getCutsceneAfterMission(cutscene, missions) -- 1 equivalent call inferred from this helper
	local afterMission = cutscene.AfterMission

	if
		type(afterMission) ~= "number"
		or afterMission < 0
		or afterMission % 1 ~= 0
		or afterMission > 0 and missions[afterMission] == nil
	then
		return nil
	end

	return afterMission
end

local function cloneRewards(rewardPreview)
	local clones = table.create(rewardPreview and #rewardPreview or 0)

	for k, v2 in rewardPreview or {} do
		clones[k] = table.clone(v2)
	end

	return clones
end

local function getMapImage(map: string?, image) -- 1 equivalent call inferred from this helper
	local v2 = map and NewMaps(map)

	if v2 and v2.ImageID and v2.ImageID > 0 then
		return v2.ImageID
	end

	if v2 and v2.MapId and v2.MapId > 0 then
		return `rbxthumb://type=Asset&id={v2.MapId}&w=420&h=420`
	end

	return image
end

local function getMapDisplayName(p: string?)
	local v2 = p and NewMaps(p)
	local displayName = v2 and v2.DisplayName
	return if displayName and displayName ~= "" then displayName else p
end

local function getSortedChapterNumbers(items) -- 1 equivalent call inferred from this helper
	local sortedChapterNumbers = {}

	for k in items do
		table.insert(sortedChapterNumbers, k)
	end

	table.sort(sortedChapterNumbers)

	return sortedChapterNumbers
end

local function isChapterUnlockedForParty(p, sortedChapterNumber: number) -- 1 equivalent call inferred from this helper
	if not p then
		return true
	end

	local chapter = p.chapters[sortedChapterNumber]
	return chapter ~= nil and chapter.unlockedForParty
end

local function isMissionUnlockedForParty(p, sortedChapterNumber: number, k: number): boolean -- 1 equivalent call inferred from this helper
	if not p then
		return true
	end

	local chapter = p.chapters[sortedChapterNumber]

	if not (chapter and chapter.unlockedForParty) then
		return false
	end

	local missions = chapter.missions
	return missions ~= nil and missions[k] == true
end

function StoryModeData.buildSections(items, p, p2: number?, p3: number?, p4)
	local sortedChapterNumbers = getSortedChapterNumbers(items) -- inferred equivalent call
	local sections = table.create(#sortedChapterNumbers)
	local v2 = p3 or workspace:GetServerTimeNow()

	for k, sortedChapterNumber in sortedChapterNumbers do
		local v3 = items[sortedChapterNumber]
		local v4 = items[sortedChapterNumber - 1]
		local v5 = v4 and #v4.Missions or 0
		local v6 = p2 == nil or sortedChapterNumber <= p2
		local v7

		if sortedChapterNumber <= 1 then
			v7 = true
		elseif v5 > 0 then
			v7 = isMissionCompleted(p, sortedChapterNumber - 1, v5) -- inferred equivalent call
		else
			v7 = false
		end

		local chapterUnlockedForParty = isChapterUnlockedForParty(p4, sortedChapterNumber) -- inferred equivalent call
		local v8 = v6 and v7 and chapterUnlockedForParty
		local title = v3.Title or `Chapter {sortedChapterNumber}`
		local title2

		if v4 then
			title2 = v4.Title or `Chapter {sortedChapterNumber - 1}`
		end

		local lockReason

		if not v8 then
			lockReason = not v6 and "This chapter is not available here."
				or v7 and "Locked for other party members."
				or not title2 and "Complete the previous chapter to unlock."
				or `Complete {title2} to unlock.`
		end

		local missions = table.create(#v3.Missions)
		local count = 0

		for k2, mission in v3.Missions do
			local missionCompleted = isMissionCompleted(p, sortedChapterNumber, k2) -- inferred equivalent call

			if missionCompleted then
				count += 1
			end

			local mission2 = v3.Missions[k2 - 1]
			local lockReason2 = StoryMissionAvailability.getMissionLockReason(v3, k2, v2)
			local v9 = lockReason2 == nil
			local v10

			if v7 then
				if v9 then
					if k2 <= 1 then
						v10 = true
					else
						v10 = isMissionCompleted(p, sortedChapterNumber, k2 - 1) -- inferred equivalent call
					end
				else
					v10 = v9
				end
			else
				v10 = v7
			end

			local missionUnlockedForParty = isMissionUnlockedForParty(p4, sortedChapterNumber, k2) -- inferred equivalent call
			local v11 = v6 and v10 and chapterUnlockedForParty and missionUnlockedForParty
			local title3 = mission.Title or `Mission {k2}`
			local title4

			if mission2 then
				title4 = mission2.Title or `Mission {k2 - 1}`
			end

			if v11 then
				lockReason2 = nil
			elseif v9 then
				if v6 and v7 then
					if k2 > 1 then
						lockReason2 = isMissionCompleted(p, sortedChapterNumber, k2 - 1) -- inferred equivalent call
							and "Locked for other party members."
							or not title4 and "Complete the previous mission to unlock."
							or `Complete {title4} to unlock.`
					else
						lockReason2 = "Locked for other party members."
					end
				else
					lockReason2 = lockReason
				end
			end

			local unixTimestamp

			if not (v9 or typeof(mission.StartsAt) ~= "DateTime") then
				unixTimestamp = mission.StartsAt.UnixTimestamp
			end

			local map = mission.Map
			local v12 = map and NewMaps(map)
			local mapDisplayName = v12 and v12.DisplayName

			if mapDisplayName then
				if mapDisplayName == "" then
					mapDisplayName = map
				end
			else
				mapDisplayName = map
			end

			local starThresholds = mission.StarThresholds

			local v13 = {
				chapterNumber = sortedChapterNumber,
				id = mission.Id or `chapter-{sortedChapterNumber}-mission-{k2}`,
				kind = "Mission",
				locked = not v11,
				lockReason = lockReason2,
				map = mission.Map,
				mapDisplayName = mapDisplayName,
				mapImage = getMapImage(mission.Map, mission.Image or v3.Image or 102445581890397), -- inferred equivalent call
				maxPlayers = mission.MaxPlayers or v3.MaxPlayers,
				missionNumber = k2,
				rewards = cloneRewards(mission.RewardPreview),
				starRequirements = 0,
				suggestedTowers = 0,
				stars = 0,
				subtitle = 0,
				title = 0,
				unlocksAt = 0,
				xpMultiplier = 0
			}
			local starRequirements

			if starThresholds then
				starRequirements = buildStarRequirements(starThresholds)
			end

			v13.starRequirements = starRequirements

			v13.suggestedTowers = mission.SuggestedTowers
			local stars

			if starThresholds then
				if missionCompleted then
					stars = math.max(getMissionStars(p, sortedChapterNumber, k2), 1) -- inferred equivalent call
				else
					stars = 0
				end
			end

			v13.stars = stars

			v13.subtitle = mission.Description or mapDisplayName or v3.Description or `Mission {k2}`
			v13.title = title3
			v13.unlocksAt = unixTimestamp
			v13.xpMultiplier = mission.XPMultiplier or 1
			missions[k2] = v13
		end

		local cutscenes = v3.Cutscenes or {}
		local cutscenes2 = table.create(#cutscenes)

		local v9 = table.create(#missions + #cutscenes)

		for k2, entry in missions do
			table.insert(v9, {
				entry = entry,
				order = k2 * 100
			})
		end

		for k2, cutscene in cutscenes do
			if cutscene.Hidden then
				continue
			end

			local cutsceneAfterMission = getCutsceneAfterMission(cutscene, v3.Missions) -- inferred equivalent call
			local beforeMission = cutscene.BeforeMission
			local v10

			if type(beforeMission) == "number" and beforeMission > 0 and beforeMission % 1 == 0 then
				v10 = v3.Missions[beforeMission] ~= nil
			else
				v10 = false
			end

			local unlockOnMissionStart = cutscene.UnlockOnMissionStart == true
			local v11

			if unlockOnMissionStart then
				if v10 then
					v11 = isMissionStarted(p, sortedChapterNumber, beforeMission) -- inferred equivalent call
				else
					v11 = v10
				end
			elseif cutsceneAfterMission == nil then
				v11 = false
			elseif cutsceneAfterMission == 0 then
				v11 = true
			else
				v11 = isMissionCompleted(p, sortedChapterNumber, cutsceneAfterMission) -- inferred equivalent call
			end

			local v12 = v8 and v11
			local v13

			if unlockOnMissionStart then
				v13 = beforeMission
			else
				v13 = cutsceneAfterMission
			end

			local v14

			if v13 and v13 > 0 then
				v14 = v3.Missions[v13]
			end

			local title3

			if v14 then
				title3 = v14.Title or `Mission {v13}`
			end

			local lockReason2

			if not v12 then
				if v8 then
					if unlockOnMissionStart and title3 then
						lockReason2 = `Start {title3} to unlock.`
					elseif unlockOnMissionStart then
						lockReason2 = "This cutscene is unavailable."
					elseif cutsceneAfterMission == nil then
						lockReason2 = "This cutscene is unavailable."
					elseif not title3 then
						lockReason2 = "Complete the previous mission to unlock."
					else
						lockReason2 = `Complete {title3} to unlock.`
					end
				else
					lockReason2 = lockReason
				end
			end

			local entry = {
				afterMission = cutsceneAfterMission or 0,
				chapterNumber = sortedChapterNumber,
				cutsceneNumber = k2,
				id = `chapter-{sortedChapterNumber}-cutscene-{k2}`,
				kind = "Cutscene",
				locked = not v12,
				lockReason = lockReason2,
				mapImage = cutscene.Image or v3.Image or 102445581890397,
				subtitle = cutscene.Description or "Cutscene",
				title = cutscene.Title or `Cutscene {k2}`,
				tutorialIntro = cutscene.TutorialIntro == true
			}

			table.insert(cutscenes2, entry)
			local order

			if v10 then
				order = beforeMission * 100 - 1 + k2 / 100
			else
				order = (cutsceneAfterMission or 0) * 100 + k2
			end

			table.insert(v9, { entry = entry, order = order })
		end

		table.sort(v9, function(a, b): boolean
			return a.order < b.order
		end)

		local entries = table.create(#v9)

		for k2, v10 in v9 do
			entries[k2] = v10.entry
		end

		sections[k] = {
			chapterNumber = sortedChapterNumber,
			completedMissions = count,
			cutscenes = cutscenes2,
			entries = entries,
			id = v3.Id or `chapter-{sortedChapterNumber}`,
			image = v3.Image or 102445581890397,
			locked = not v8,
			lockReason = lockReason,
			missions = missions,
			title = title,
			totalMissions = #v3.Missions
		}
	end

	return sections
end

function StoryModeData.getNextUnlockAt(items)
	local unlocksAt = nil

	for _, item in items do
		for _, mission in item.missions do
			if mission.unlocksAt and (unlocksAt == nil or mission.unlocksAt < unlocksAt) then
				unlocksAt = mission.unlocksAt
			end
		end
	end

	return unlocksAt
end

function StoryModeData.getDefinitions()
	if v then
		return v
	end

	local modules = {}

	for _, moduleScript in Content("Gamemodes"):WaitForChild("StoryMode"):WaitForChild("Chapters"):GetChildren() do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local v2 = tonumber(string.match(moduleScript.Name, "%d+"))

		if v2 then
			local module = require(moduleScript)
			modules[v2] = module
		else
			warn(`[NewMatchmaking] Ignoring Story Mode module "{moduleScript.Name}" without a chapter number`)
		end
	end

	v = modules

	return modules
end

function StoryModeData.getSections(p, p2: number?, p3: number?, p4)
	return StoryModeData.buildSections(StoryModeData.getDefinitions(), p, p2, p3, p4)
end

return StoryModeData