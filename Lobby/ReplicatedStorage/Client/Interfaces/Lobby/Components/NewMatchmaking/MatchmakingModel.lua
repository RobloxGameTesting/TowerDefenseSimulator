local MatchmakingEvent = require(script.Parent.MatchmakingEvent)
local MatchmakingEventSchedule = require(script.Parent.MatchmakingEventSchedule)
local MatchmakingSections = require(script.Parent.MatchmakingSections)

local MatchmakingModel = {}

local v = { "Event", "Story", "Survival", "PVP", "Arcade", "Sandbox" }

local v2 = {
	Arcade = "Arcade",
	Hardcore = "Survival",
	Halloween2026 = "Event",
	halloween2026 = "Event",
	PVP = "PVP",
	PvP = "PVP",
	Sandbox = "Sandbox",
	["Special Modes"] = "Arcade",
	Story = "Story",
	StoryMode = "Story",
	Survival = "Survival",
	Trials = "Arcade"
}

MatchmakingModel.SECTION_ORDER = MatchmakingSections.allIds

local v3 = { Badlands = true, PizzaParty = true, PollutedWasteland = true }

MatchmakingModel.SQUAD_SIZE_OPTIONS = {
	{
		id = "solo",
		title = "Solo",
		subtitle = "1 Player",
		playerCount = 1,
		backgroundImage = 97114317696329,
		foregroundImage = 139606842766700
	},
	{
		id = "duo",
		title = "Duo",
		subtitle = "2 Players",
		playerCount = 2,
		backgroundImage = 97114317696329,
		foregroundImage = 132540015709205
	},
	{
		id = "trio",
		title = "Trio",
		subtitle = "3 Players",
		playerCount = 3,
		backgroundImage = 97114317696329,
		foregroundImage = 82763221350924
	},
	{
		id = "quad",
		title = "Quad",
		subtitle = "4 Players",
		playerCount = 4,
		backgroundImage = 97114317696329,
		foregroundImage = 91192473479229
	},
	{
		id = "five",
		title = "Squads",
		subtitle = "5 Players",
		playerCount = 5,
		backgroundImage = 97114317696329,
		foregroundImage = 91192473479229
	},
	{
		id = "six",
		title = "Mega",
		subtitle = "6 Players",
		playerCount = 6,
		backgroundImage = 97114317696329,
		foregroundImage = 91192473479229
	}
}

MatchmakingModel.EVENT_MODE = MatchmakingEvent

MatchmakingModel.EVENT_ENABLED = MatchmakingEventSchedule.isEventEnabled(MatchmakingEvent)

local function withEventEntries(list)
	if not MatchmakingModel.EVENT_ENABLED then
		return list
	end

	local result = table.create(#MatchmakingEvent.nights + #list)

	for _, night in MatchmakingEvent.nights do
		if MatchmakingEventSchedule.hasNight(MatchmakingEvent.eventNight, night.night) then
			table.insert(result, {
				id = night.id,
				title = night.title or MatchmakingEvent.title,
				subtitle = night.subtitle,
				image = night.image or MatchmakingEvent.image,
				imageOffset = night.imageOffset or MatchmakingEvent.imageOffset,
				imageScale = night.imageScale or MatchmakingEvent.imageScale,
				difficultyArtwork = night.difficultyArtwork,
				replayCutscene = night.replayCutscene,
				lockedImage = MatchmakingEvent.lockedNightImages[night.night],
				tag = MatchmakingEvent.tag,
				locked = false,
				maxPlayers = MatchmakingEvent.maxPlayers,
				scaleType = night.scaleType,
				queue = {
					difficulty = night.difficulty,
					mode = night.mode,
					night = night.night,
					requirements = { maxPartySize = MatchmakingEvent.maxPlayers }
				}
			})
		end
	end

	for _, item in list do
		table.insert(result, item)
	end

	return result
end

MatchmakingModel.MODE_GROUPS = {
	Event = withEventEntries({}),
	Survival = {
		{
			id = "easy",
			title = "Easy",
			subtitle = "For new players",
			image = 122888714711215,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			locked = false,
			queue = {
				difficulty = "Easy",
				mode = "survival",
				requirements = { maxPartySize = 4 }
			}
		},
		{
			id = "casual",
			title = "Casual",
			subtitle = "For the casual players",
			image = 109434392368552,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			locked = false,
			queue = {
				difficulty = "Casual",
				mode = "survival",
				requirements = { maxPartySize = 4 }
			}
		},
		{
			id = "intermediate",
			title = "Intermediate",
			subtitle = "A balanced Experience",
			image = 111774195338037,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			locked = false,
			queue = {
				difficulty = "Intermediate",
				mode = "survival",
				requirements = { maxPartySize = 4, minLevel = 5 }
			}
		},
		{
			id = "molten",
			title = "Molten",
			subtitle = "For a molten experience",
			image = 119348057943352,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			locked = false,
			queue = {
				difficulty = "Molten",
				mode = "survival",
				requirements = { maxPartySize = 4, minLevel = 15 }
			}
		},
		{
			id = "fallen",
			title = "Fallen",
			subtitle = "For the experienced player",
			image = 131185187085184,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			locked = false,
			queue = {
				difficulty = "Fallen",
				mode = "survival",
				requirements = { maxPartySize = 4, minLevel = 30 }
			}
		},
		{
			id = "frost",
			title = "Frost",
			subtitle = "For a frosty experience",
			image = 95455129490904,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			locked = false,
			queue = {
				difficulty = "Frost",
				mode = "survival",
				requirements = { maxPartySize = 4, minLevel = 60 }
			}
		},
		{
			id = "hardcore",
			title = "Hardcore",
			subtitle = "Hardcore mode",
			image = 81166307256300,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			locked = false,
			maxPlayers = 3,
			queue = {
				difficulty = "Easy",
				mode = "hardcore",
				requirements = { maxPartySize = 3, minLevel = 50 }
			}
		},
		{
			id = "voidcore",
			title = "Voidcore",
			subtitle = "Only for the best",
			image = 139538982655951,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			locked = false,
			maxPlayers = 3,
			queue = {
				difficulty = "Hard",
				mode = "hardcore",
				requirements = { maxPartySize = 3, minLevel = 50, requiresVoidcoreAccess = true }
			}
		}
	},
	Story = {},
	PVP = {
		{
			id = "casual-1v1",
			title = "1v1",
			subtitle = "A quick head-to-head match",
			image = 109843754242349,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1.2,
			locked = false,
			artworkDescriptor = { type = "PVP", ranked = false, teamSize = 1 },
			queue = {
				difficulty = "Casual",
				mode = "pvp",
				requirements = {
					allowedPartySizes = { 1, 2 },
					minLevel = 25,
					requiresPvpEnabled = true
				},
				targetPlayerCount = 2
			}
		},
		{
			id = "casual-2v2",
			title = "2v2",
			subtitle = "Team up for a casual match",
			image = 109843754242349,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1.2,
			locked = false,
			artworkDescriptor = { type = "PVP", ranked = false, teamSize = 2 },
			queue = {
				difficulty = "Casual",
				mode = "pvp",
				requirements = {
					allowedPartySizes = { 1, 2, 4 },
					minLevel = 25,
					requiresPvpEnabled = true
				},
				targetPlayerCount = 4
			}
		},
		{
			id = "ranked-1v1",
			title = "Ranked 1v1",
			subtitle = "Climb the ranks on your own",
			image = 109843754242349,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1.2,
			locked = false,
			artworkDescriptor = { type = "PVP", ranked = true, teamSize = 1 },
			queue = {
				difficulty = "Ranked",
				mode = "pvp",
				requirements = {
					allowedPartySizes = { 1 },
					minLevel = 25,
					requiresPvpEnabled = true
				},
				targetPlayerCount = 2
			}
		},
		{
			id = "ranked-2v2",
			title = "Ranked 2v2",
			subtitle = "Coordinate and climb together",
			image = 109843754242349,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1.2,
			locked = false,
			artworkDescriptor = { type = "PVP", ranked = true, teamSize = 2 },
			queue = {
				difficulty = "Ranked",
				mode = "pvp",
				requirements = {
					allowedPartySizes = { 1, 2 },
					minLevel = 25,
					requiresPvpEnabled = true
				},
				targetPlayerCount = 4
			}
		}
	},
	Arcade = {
		{
			id = "pizza-party",
			title = "Pizza Party",
			subtitle = "Survive the midnight shift",
			image = 90476859795973,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1.25,
			locked = false,
			queue = {
				mode = "halloween",
				requirements = { maxPartySize = 4, minLevel = 25 }
			}
		},
		{
			id = "badlands-ii",
			title = "Badlands II",
			subtitle = "Defend the desert frontier",
			image = 84070807773453,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1.2,
			locked = false,
			queue = {
				mode = "badlands",
				requirements = { maxPartySize = 4, minLevel = 25 }
			}
		},
		{
			id = "polluted-wasteland",
			title = "Polluted Wasteland II",
			subtitle = "Enter the toxic exclusion zone",
			image = 76881718117739,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1.2,
			locked = false,
			queue = {
				mode = "polluted",
				requirements = { maxPartySize = 4, minLevel = 50 }
			}
		}
	},
	Sandbox = {
		{
			id = "sandbox-solo",
			title = "Solo",
			subtitle = "A private sandbox for one",
			image = 86222648616019,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 0.5,
			artworkDescriptor = { type = "Sandbox" },
			locked = false,
			queue = {
				mode = "sandbox",
				requirements = {
					levelBypassEntitlement = "SandboxAdmin",
					maxPartySize = 1,
					minPartySize = 1,
					minLevel = 250,
					requiresSandboxEnabled = true
				},
				targetPlayerCount = 1
			}
		},
		{
			id = "sandbox-duo",
			title = "Duo",
			subtitle = "Experiment with a partner",
			image = 132890174210992,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			artworkDescriptor = { type = "Sandbox" },
			locked = false,
			queue = {
				mode = "sandbox",
				requirements = {
					levelBypassEntitlement = "SandboxAdmin",
					maxPartySize = 2,
					minPartySize = 2,
					minLevel = 250,
					requiresSandboxEnabled = true
				},
				targetPlayerCount = 2
			}
		},
		{
			id = "sandbox-trio",
			title = "Trio",
			subtitle = "Bring a three-player squad",
			image = 136976245980452,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			artworkDescriptor = { type = "Sandbox" },
			locked = false,
			queue = {
				mode = "sandbox",
				requirements = {
					levelBypassEntitlement = "SandboxAdmin",
					maxPartySize = 3,
					minPartySize = 3,
					minLevel = 250,
					requiresSandboxEnabled = true
				},
				targetPlayerCount = 3
			}
		},
		{
			id = "sandbox-quad",
			title = "Quad",
			subtitle = "The classic four-player party",
			image = 94748862987156,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 1,
			artworkDescriptor = { type = "Sandbox" },
			locked = false,
			queue = {
				mode = "sandbox",
				requirements = {
					levelBypassEntitlement = "SandboxAdmin",
					maxPartySize = 4,
					minPartySize = 4,
					minLevel = 250,
					requiresSandboxEnabled = true
				},
				targetPlayerCount = 4
			}
		},
		{
			id = "sandbox-squads",
			title = "Squads",
			subtitle = "A larger five-player sandbox",
			image = 101215858621228,
			imageOffset = UDim2.fromScale(0, -0.2),
			imageScale = 0.6,
			artworkDescriptor = { type = "Sandbox" },
			locked = false,
			queue = {
				mode = "sandbox",
				requirements = {
					levelBypassEntitlement = "SandboxAdmin",
					maxPartySize = 5,
					minPartySize = 5,
					minLevel = 250,
					requiredEntitlement = "SandboxAdmin",
					requiresSandboxEnabled = true
				},
				targetPlayerCount = 5
			}
		},
		{
			id = "sandbox-mega",
			title = "Mega",
			subtitle = "Maximum room for experiments",
			image = 79739189350815,
			imageOffset = UDim2.fromScale(0, 0),
			imageScale = 0.7,
			artworkDescriptor = { type = "Sandbox" },
			locked = false,
			queue = {
				mode = "sandbox",
				requirements = {
					levelBypassEntitlement = "SandboxAdmin",
					maxPartySize = 6,
					minPartySize = 6,
					minLevel = 250,
					requiredEntitlement = "SandboxAdmin",
					requiresSandboxEnabled = true
				},
				targetPlayerCount = 6
			}
		}
	}
}

function MatchmakingModel.getPopularCategoryCounts(options)
	local popularCategoryCounts = {
		Arcade = 0,
		Event = 0,
		PVP = 0,
		Sandbox = 0,
		Story = 0,
		Survival = 0
	}

	for k, v4 in options or {} do
		if type(v4) ~= "table" then
			continue
		end

		for k2, v5 in v4 do
			if type(v5) ~= "number" or v5 <= 0 then
				continue
			end

			local v6 = v3[k2] and "Arcade" or v2[k]

			if k == "Survival" then
				v6 = k2 == "Trial" and "Arcade" or string.match(k2, "^Chapter%d+Mission%d+$") and "Story" or v6
			end

			if v6 then
				popularCategoryCounts[v6] += v5
			end
		end
	end

	return popularCategoryCounts
end

function MatchmakingModel.getMostPopularCategory(p)
	local popularCategoryCounts = MatchmakingModel.getPopularCategoryCounts(p)
	local v4 = 0
	local mostPopularCategory = nil

	for _, v5 in v do
		local popularCategoryCount = popularCategoryCounts[v5]

		if not (v4 < popularCategoryCount) then
			continue
		end

		mostPopularCategory = v5
		v4 = popularCategoryCount
	end

	return mostPopularCategory
end

function MatchmakingModel.findMode(p, p2: string?, p3)
	for _, v4 in (p3 or MatchmakingModel.MODE_GROUPS)[p] do
		if v4.id == p2 then
			return v4
		end
	end

	return nil
end

function MatchmakingModel.findEventNightEntries(p: string?, p2: number?, p3)
	local eventNightEntries = {}

	if not (p and p2) then
		return eventNightEntries
	end

	for _, v4 in (p3 or MatchmakingModel.MODE_GROUPS).Event do
		local queue = v4.queue

		if queue and queue.mode == p and queue.night == p2 then
			table.insert(eventNightEntries, v4)
		end
	end

	return eventNightEntries
end

function MatchmakingModel.createEventDifficultyEntries(list)
	local clones = table.create(#list)

	for _, item in list do
		local clone = table.clone(item)
		clone.title = item.subtitle
		clone.subtitle = item.title
		table.insert(clones, clone)
	end

	return clones
end

function MatchmakingModel.findSquadSize(p: string?)
	for _, v4 in MatchmakingModel.SQUAD_SIZE_OPTIONS do
		if v4.id == p then
			return v4
		end
	end

	return nil
end

function MatchmakingModel.resolveSquadMode(p, p2: string?, p3)
	if p ~= "Event" and p ~= "Survival" and p ~= "Arcade" then
		return nil
	end

	local mode = MatchmakingModel.findMode(p, p2, p3)
	return if mode and not mode.locked then mode else nil
end

local function hasEntitlement(data, p: string) -- 2 equivalent calls inferred from this helper
	return p == "SandboxAdmin" and data.hasSandboxAdmin
end

function MatchmakingModel.getQueueAvailability(data, data2)
	if data.locked then
		return { locked = true, lockReason = data.lockReason }
	end

	local queue = data.queue
	local night = queue and queue.night
	local releasesAt

	if night and data2.unreleasedEventNights then
		releasesAt = data2.unreleasedEventNights[night]
	end

	if releasesAt then
		return {
			locked = true,
			lockReason = "Not released yet.",
			nightLocked = true,
			releasesAt = releasesAt
		}
	end

	if night and data2.unlockedEventNight and data2.unlockedEventNight < night then
		return {
			locked = true,
			lockReason = `Complete Night {night - 1} to unlock.`,
			nightLocked = true
		}
	end

	local requirements = queue and queue.requirements

	if not (queue and requirements) then
		return { locked = false }
	end

	if requirements.unavailableReason then
		return { locked = true, lockReason = requirements.unavailableReason }
	end

	if requirements.requiresPvpEnabled and not data2.pvpEnabled then
		return { locked = true, lockReason = "PVP is currently unavailable." }
	end

	if requirements.requiresSandboxEnabled and not data2.sandboxEnabled then
		return { locked = true, lockReason = "Sandbox is currently unavailable." }
	end

	if not data2.isPartyLeader then
		return { locked = true, lockReason = "Only the party leader can start matchmaking." }
	end

	if requirements.requiredEntitlement and not hasEntitlement(data2, requirements.requiredEntitlement) then -- inferred equivalent call
		return { locked = true, lockReason = "Purchase \"Admin Gamepass\" to unlock." }
	end

	if requirements.requiresVoidcoreAccess and not data2.hasVoidcoreAccess then
		return { locked = true, lockReason = "Complete Hardcore to unlock." }
	end

	if
		requirements.minLevel
		and data2.playerLevel < requirements.minLevel
		and not (requirements.levelBypassEntitlement and hasEntitlement(data2, requirements.levelBypassEntitlement)) -- inferred equivalent call
	then
		local lockReason

		if requirements.levelBypassEntitlement == "SandboxAdmin" then
			lockReason = `Reach level {requirements.minLevel} or own the Admin Gamepass to unlock.`
		else
			lockReason = `Reach level {requirements.minLevel} to unlock.`
		end

		return { locked = true, lockReason = lockReason }
	end

	if
		requirements.allowedPartySizes and not table.find(requirements.allowedPartySizes, data2.partySize)
		or requirements.maxPartySize and data2.partySize > requirements.maxPartySize
	then
		return { locked = true, lockReason = "Party size too big." }
	end

	if requirements.minPartySize and data2.partySize < requirements.minPartySize then
		return { locked = true, lockReason = "Not enough party members" }
	end

	return { locked = false }
end

function MatchmakingModel.formatReleaseCountdown(p: number)
	local v4 = math.max(0, (math.floor(p)))
	local v5 = math.floor(v4 / 86400)
	local v6 = math.floor(v4 % 86400 / 3600)
	local v7 = math.floor(v4 % 3600 / 60)

	if v5 > 0 then
		return `{v5}D {v6}H {v7}M`
	end

	return `{v6}H {v7}M {v4 % 60}S`
end

function MatchmakingModel.applyAvailability(p, p2)
	local result = {}

	for _, v4 in MatchmakingModel.SECTION_ORDER do
		local v5 = p[v4]
		local clones = table.create(#v5)

		for k, v6 in v5 do
			local clone = table.clone(v6)
			local queueAvailability = MatchmakingModel.getQueueAvailability(clone, p2)
			clone.locked = queueAvailability.locked
			clone.lockReason = queueAvailability.lockReason
			clone.releasesAt = queueAvailability.releasesAt

			if not queueAvailability.nightLocked then
				clone.lockedImage = nil
			end

			clones[k] = clone
		end

		result[v4] = clones
	end

	return result
end

function MatchmakingModel.buildQueueRequest(p, p2: number?)
	local queue = p.queue

	if not queue then
		return nil
	end

	local targetPlayerCount = queue.targetPlayerCount or p2

	if targetPlayerCount then
		return {
			difficulty = queue.difficulty,
			mode = queue.mode,
			night = queue.night,
			playerCount = targetPlayerCount,
			story = queue.story
		}
	end

	return nil
end

function MatchmakingModel.findSection(items, p: string?)
	for _, item in items do
		if item.id == p then
			return item
		end
	end

	return nil
end

function MatchmakingModel.findMission(p, p2: string)
	for _, mission in p.missions do
		if mission.id == p2 then
			return mission
		end
	end

	return nil
end

function MatchmakingModel.findStoryEntry(p, p2: string)
	for _, entry in p.entries do
		if entry.id == p2 then
			return entry
		end
	end

	return nil
end

function MatchmakingModel.createStoryModeEntry(p, data)
	local v4 = math.clamp(math.floor(data.maxPlayers or 4), 1, 4)

	return {
		id = `{p.id}/{data.id}`,
		title = data.title,
		subtitle = p.title,
		image = data.mapImage,
		locked = data.locked,
		lockReason = data.lockReason,
		maxPlayers = v4,
		queue = {
			mode = "story",
			requirements = { maxPartySize = v4 },
			story = { chapter = data.chapterNumber, mission = data.missionNumber },
			targetPlayerCount = v4 == 1 and 1 or nil
		}
	}
end

function MatchmakingModel.firstUnlockedId(items)
	for _, item in items do
		if item.locked ~= true then
			return item.id
		end
	end

	return nil
end

function MatchmakingModel.resolveStoryEntrySelection(items, p: string?, p2: string?)
	local v4

	if p then
		v4 = MatchmakingModel.findSection(items, p)
	end

	if v4 and v4.locked then
		v4 = nil
	end

	if not v4 then
		for _, item in items do
			if not item.locked then
				v4 = item
				break
			end
		end
	end

	if not v4 then
		return nil, nil
	end

	local v5

	if p2 then
		v5 = MatchmakingModel.findStoryEntry(v4, p2)
	end

	if v5 and v5.locked then
		v5 = nil
	end

	if not v5 then
		for _, entry in v4.entries do
			if not entry.locked then
				return v4, entry
			end
		end
	end

	return v4, v5
end

function MatchmakingModel.resolveStorySelection(items, p: string?, p2: string?)
	local v4

	if p then
		v4 = MatchmakingModel.findSection(items, p)
	end

	if v4 and v4.locked then
		v4 = nil
	end

	if not v4 then
		for _, item in items do
			if not item.locked then
				v4 = item
				break
			end
		end
	end

	if not v4 then
		return nil, nil
	end

	local v5

	if p2 then
		v5 = MatchmakingModel.findMission(v4, p2)
	end

	if v5 and v5.locked then
		v5 = nil
	end

	if not v5 then
		for _, mission in v4.missions do
			if not mission.locked then
				return v4, mission
			end
		end
	end

	return v4, v5
end

return MatchmakingModel