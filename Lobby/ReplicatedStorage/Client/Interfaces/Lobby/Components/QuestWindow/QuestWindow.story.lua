local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local parentModule = require(script.Parent)
local Quests = require(ReplicatedStorage.Shared.Data.Quests)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Tome = require(ReplicatedStorage.Shared.Tome)
local Tooltips = require(ReplicatedStorage.Client.Interfaces.Universal.Views.Tooltips)

local createElement = React.createElement
local useState = React.useState

local function quest(value, category, started, value2, value3, p, value4, p2)
	local v = Tome.create().name(value).description(p or `Complete {value}.`).withCategory(category).objective({
		id = "objective",
		type = "story",
		amount = value3 or 10,
		description = p or `Make progress on {value}.`,
		order = 1
	})

	for i = 2, value4 or 1 do
		v = v.objective({
			id = `objective_{i}`,
			type = "story",
			amount = 1,
			description = p or `Make progress on {value}.`,
			order = i
		})
	end

	local reward = v.reward({ type = "xp", amount = 100 }).reward({
		type = "currency",
		currency = "coins",
		amount = 250
	})

	local record = Quests.createRecord(reward, {
		id = string.lower(string.gsub(value, "%s+", "_")),
		category = category,
		started = started
	})

	record.progress.objectives.objective = value2 or 0

	if record.progress.objectives.objective >= record.tome.objectives[1].amount then
		for _, objective in record.tome.objectives do
			record.progress.objectives[objective.id] = objective.amount
		end

		record.progress.state = "COMPLETED"
	end

	if p2 then
		record.progress = Tome.markRewardsClaimed(record.tome, record.progress)
	end

	return record
end

local function mission(p, tower, started, p2, p3, description, p4, options)
	local v = options or {}
	local v2 = quest(p, "missions", started, p2, p3, description, p4, v.claimedRewards)

	if v.id then
		v2.id = v.id
		v2.tome.id = v.id
	end

	for _, objective in v2.tome.objectives do
		objective.description = description
		objective.filter = { tower = tower }
	end

	for k, v3 in v.progress or {} do
		v2.progress.objectives[k] = v3
	end

	v2.price = v.price
	v2.currency = v.currency or "coins"
	v2.order = v.order
	v2.productId = v.productId

	return v2
end

local function createState()
	local data = Quests.createData()
	local v = {}
	local serverTimeNow = workspace:GetServerTimeNow()
	local expires = serverTimeNow + 14400 + 1920 + 12
	local expires2 = serverTimeNow + 172800 + 25200 + 1080 + 41
	local expires3 = serverTimeNow + 432000 + 39600 + 240 + 3

	data.trackedQuestIds = { accelerator_lab = true, win_3_games = true, triumph_maps = true }

	data.trackedQuestId = "win_3_games"
	data.groups.daily = Quests.createGroup("daily")
	data.groups.seasonal = Quests.createGroup("seasonal")
	data.groups.weekly = Quests.createGroup("weekly")
	data.groups.missions = Quests.createGroup("missions")

	data.groups.daily.quests.win_3_games = quest("Win 3 Games", "daily", true, 2, 3)
	data.groups.daily.quests.defeat_bosses = quest("Defeat Bosses", "daily", true, 6, 6)
	data.groups.daily.quests.win_3_games.expires = expires
	data.groups.daily.quests.defeat_bosses.expires = expires
	data.groups.seasonal.quests.collect_snowflakes = quest(
		"Collect Snowflakes",
		"seasonal",
		true,
		4,
		10,
		"Collect Snowflakes."
	)
	data.groups.seasonal.quests.collect_snowflakes.expires = expires2
	data.groups.weekly.quests.triumph_maps = quest("Triumph Maps", "weekly", true, 8, 15)
	data.groups.weekly.quests.triumph_maps.order = 1
	data.groups.weekly.quests.triumph_maps.expires = expires3

	local record = Quests.createRecord(
		Tome.create().name("Accelerator Lab").description("Run Lab drills with Accelerator.").withCategory("weekly").objectiveMode("PARALLEL").objective({
			id = "damage",
			type = "quest_tower_match_damage",
			amount = 500000,
			description = "Deal 500,000 damage with Accelerator.",
			filter = { tower = "Accelerator" }
		}).objective({
			id = "kills",
			type = "quest_tower_match_kills",
			amount = 600,
			description = "Defeat 600 enemies with Accelerator.",
			filter = { tower = "Accelerator" }
		}).objective({
			id = "upgrade",
			type = "quest_tower_match_fully_upgraded",
			amount = 1,
			description = "Fully upgrade Accelerator in a valid match.",
			filter = { tower = "Accelerator" }
		}).reward({ type = "xp", amount = 300 }).reward({
			type = "currency",
			currency = "coins",
			amount = 600
		}),
		{ id = "accelerator_lab", category = "weekly", order = 2, started = true }
	)

	record.expires = expires3
	data.groups.weekly.quests.accelerator_lab = record

	local frozen_impact = mission("Frozen Impact", "Sledger", true, 2, 10, "Freeze 1200 Enemies with Sledger.", 4, {
		order = 1,
		price = 1200,
		productId = 568633322,
		progress = { objective = 1, objective_2 = 2 }
	})

	frozen_impact.tome.objectives[1].amount = 1
	frozen_impact.tome.objectives[2].amount = 10
	data.groups.missions.quests.frozen_impact = frozen_impact

	local signal_boost = mission("Signal Boost", "Commander", true, 3, 8, "Buff allies with Commander.", 3, {
		order = 2,
		price = 900,
		productId = 568633322,
		progress = { objective_2 = 1 }
	})

	data.groups.missions.quests.signal_boost = signal_boost

	local frozen_payday_claimable = mission(
		"Frozen Payday",
		"Sledger",
		true,
		10,
		10,
		"Freeze 1200 Enemies with Sledger.",
		4,
		{ id = "frozen_payday_claimable", order = 3, price = 1200 }
	)

	data.groups.missions.quests.frozen_payday_claimable = frozen_payday_claimable

	local frozen_impact_completed = mission(
		"Frozen Impact",
		"Sledger",
		true,
		10,
		10,
		"Freeze 1200 Enemies with Sledger.",
		4,
		{ claimedRewards = true, id = "frozen_impact_completed", order = 4, price = 1200 }
	)

	data.groups.missions.quests.frozen_impact_completed = frozen_impact_completed

	table.insert(
		v,
		mission("Molten Cleanup", "Pyromancer", false, 0, 12, "Burn enemies with Pyromancer.", 3, {
			order = 4,
			price = 800
		})
	)

	table.insert(
		v,
		mission("Rocket Barrage", "Rocketeer", false, 0, 4, "Complete waves using Rocketeer.", 3, {
			order = 5,
			price = 1200
		})
	)

	table.insert(
		v,
		mission("Ranger Watch", "Ranger", false, 0, 6, "Defeat hidden enemies with Ranger.", 3, {
			order = 6,
			price = 700
		})
	)

	table.insert(
		v,
		mission("Minigunner Sweep", "Minigunner", false, 0, 15, "Deal damage with Minigunner.", 4, {
			order = 7,
			price = 1500
		})
	)

	table.insert(
		v,
		mission("DJ Rotation", "DJ Booth", false, 0, 5, "Support towers with DJ Booth.", 3, {
			order = 8,
			price = 1000
		})
	)

	table.insert(
		v,
		mission("Do The Wave!", "Militant", false, 0, 3, "Deal damage with Militant.", 3, {
			order = 9,
			price = 525,
			productId = 3594835461
		})
	)

	table.insert(
		v,
		mission("Setup the Cones!", "Trapper", false, 0, 3, "Deal damage with Trapper.", 3, {
			order = 10,
			price = 525,
			productId = 3594835623
		})
	)

	table.insert(
		v,
		mission("What was that Ref?!", "Assassin", false, 0, 3, "Defeat enemies with Assassin.", 3, {
			order = 11,
			price = 525,
			productId = 3594835830
		})
	)

	local state = Quests.toClientState(data, v)
	local v2 = state.availableMissions and state.availableMissions[1]

	if v2 then
		table.insert(v2.quest.rewards, { type = "tower", tower = "Sledger", skin = "Fallen" })

		v2.locked = true
		v2.lockReason = "MISSING_TOWER"
	end

	return state
end

local function StoryApp()
	local state, setState = useState(createState())

	return createElement(parentModule, {
		Actions = {
			RequestState = function()
				return state
			end,
			ClearError = function() end,
			StartMission = function(): boolean
				return true
			end,
			TrackQuest = function(p: string?): boolean
				setState(function(p2)
					local clone = table.clone(p2)
					local v = ClientAdapter.getTrackedQuestIdSet(p2)

					if p then
						if v[p] then
							v[p] = nil
						else
							v[p] = true
						end
					else
						v = {}
					end

					local trackedQuestIds = {}

					for k in v do
						table.insert(trackedQuestIds, k)
					end

					table.sort(trackedQuestIds)

					clone.trackedQuestIds = trackedQuestIds
					clone.trackedQuestId = trackedQuestIds[1]
					return clone
				end)

				return true
			end,
			CancelQuest = function(): boolean
				return true
			end,
			ClaimQuest = function(p: string): boolean
				setState(function(p2)
					local clone = table.clone(p2)
					local clone2 = table.clone(p2.groups)
					clone.groups = clone2

					for k, group in p2.groups do
						local clone3 = table.clone(group)
						clone2[k] = clone3

						for k2, v in group do
							if v.id == p or v.quest.id == p then
								local clone4 = table.clone(v)
								local clone5 = table.clone(v.quest)
								local clones = {}

								for k3, reward in v.quest.rewards do
									local clone6 = table.clone(reward)
									clone6.claimed = true
									clones[k3] = clone6
								end

								clone5.rewards = clones
								clone4.quest = clone5
								clone3[k2] = clone4
								return clone
							end
						end
					end

					return p2
				end)

				return true
			end,
			PurchaseMission = function(): boolean
				return true
			end
		},
		Error = nil,
		Loaded = true,
		PendingAction = nil,
		Scale = 0.9,
		State = state,
		Visible = true,
		OnClose = function() end,
		OnPurchaseMission = function() end,
		OnSkipMission = function() end
	})
end

return function(parent)
	local element = createElement(StoryApp)
	local questWindowStoryTooltips = parent:FindFirstChild("QuestWindowStoryTooltips")

	if questWindowStoryTooltips then
		questWindowStoryTooltips:Destroy()
	end

	local questWindowStoryTooltips2 = Instance.new("Frame")
	questWindowStoryTooltips2.Name = "QuestWindowStoryTooltips"
	questWindowStoryTooltips2.BackgroundTransparency = 1
	questWindowStoryTooltips2.BorderSizePixel = 0
	questWindowStoryTooltips2.Position = UDim2.fromScale(0, 0)
	questWindowStoryTooltips2.Size = UDim2.fromScale(1, 1)
	questWindowStoryTooltips2.ZIndex = 10000
	questWindowStoryTooltips2.Parent = parent

	local root = ReactRoblox.createRoot(parent)
	local root2 = ReactRoblox.createRoot(questWindowStoryTooltips2)
	root:render(element)
	root2:render(createElement(Tooltips))

	return function()
		root:unmount()
		root2:unmount()
		questWindowStoryTooltips2:Destroy()
	end
end