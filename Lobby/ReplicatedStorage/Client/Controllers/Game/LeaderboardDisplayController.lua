local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardOrder = require(ReplicatedStorage.Shared.Modules.LeaderboardOrder)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Sift = require(ReplicatedStorage.Packages.Sift)
local LeaderboardDisplayController = {}

local v = {}
local v2 = {}
local v3 = {}
local v4 = {}
local channel = NewNetwork.Channel("Leaderboard")
local updateBoardModel

local function onDailyLeaderboardModelAdded(instance)
	local triumphs = instance:FindFirstChild("Triumphs")

	if not triumphs then
		return
	end

	local displayGui = triumphs:FindFirstChild("DisplayGui")

	if not displayGui then
		return
	end

	displayGui.ResetOnSpawn = false
	displayGui.Adornee = displayGui.Parent
	displayGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local day = displayGui:FindFirstChild("Day")

	if day then
		day.Text = `{DateTime.now():FormatUniversalTime("dddd", "en-us")} Highscore`
	end

	local container = displayGui:FindFirstChild("Container")
	local bin = container and container:FindFirstChild("Bin")
	local template = bin and bin:FindFirstChild("Template")

	if not template then
		return
	end

	template.Visible = false
	v[instance] = { template = template, scrollingFrame = bin, items = {} }

	updateBoardModel(instance, v, v3)
end

local function onMonthlyLeaderboardModelAdded(instance)
	local triumphs = instance:FindFirstChild("Triumphs")

	if not triumphs then
		return
	end

	local displayGui = triumphs:FindFirstChild("DisplayGui")

	if not displayGui then
		return
	end

	displayGui.ResetOnSpawn = false
	displayGui.Adornee = displayGui.Parent
	displayGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local month = displayGui:FindFirstChild("Month")

	if month then
		local now = DateTime.now()
		month.Text = `{now:FormatUniversalTime("MMMM", "en-us")} {now:FormatUniversalTime("YYYY", "en-us")}`
	end

	local container = displayGui:FindFirstChild("Container")
	local bin = container and container:FindFirstChild("Bin")
	local template = bin and bin:FindFirstChild("Template")

	if not template then
		return
	end

	template.Visible = false
	v2[instance] = { template = template, scrollingFrame = bin, items = {} }

	updateBoardModel(instance, v2, v4)
end

updateBoardModel = function(p, p2, items)
	if not p2[p] then
		return
	end

	local items2 = p2[p].items

	for k, item in items do
		local v5 = typeof(item.value) ~= "table" and {} or item.value

		if items2[item.key] then
			local item2 = items2[item.key]
			item2.LayoutOrder = k
			item2.Title.Rank.Text = `#{k}`
			item2.Stats.Level.Value.Text = v5.level or 0
			item2.Stats.Triumphs.Value.Text = item.sortKey
		else
			local clone = p2[p].template:Clone()
			clone.Name = "PlayerId:#" .. item.key
			clone.LayoutOrder = k
			clone.Title.Rank.Text = `#{k}`
			clone.Title.Username.Text = `Player#{item.key}`

			task.spawn(function()
				pcall(function()
					clone.Title.Username.Text = Players:GetNameFromUserIdAsync((tonumber(item.key)))
				end)
			end)

			clone.Icon.Image = `rbxthumb://type=AvatarHeadShot&id={item.key}&w=150&h=150`
			clone.Stats.Level.Value.Text = v5.level or 0
			clone.Stats.Triumphs.Value.Text = item.sortKey
			clone.Parent = p2[p].scrollingFrame
			clone.Visible = true

			items2[item.key] = clone
		end
	end

	for k, item in items2 do
		if Sift.Array.findWhere(items, function(p3): boolean
			return p3.key == k
		end) then
			continue
		end

		item:Destroy()
		items2[k] = nil
	end
end

local function updateDailyBoards() -- 3 equivalent calls inferred from this helper
	for k in v do
		updateBoardModel(k, v, v3)
	end
end

local function updateMonthlyBoards() -- 3 equivalent calls inferred from this helper
	for k in v2 do
		updateBoardModel(k, v2, v4)
	end
end

function LeaderboardDisplayController.init()
	CollectionService:GetInstanceAddedSignal("DailyTriumphLeaderboard"):Connect(onDailyLeaderboardModelAdded)

	for _, v5 in CollectionService:GetTagged("DailyTriumphLeaderboard") do
		onDailyLeaderboardModelAdded(v5)
	end

	CollectionService:GetInstanceAddedSignal("MonthlyTriumphLeaderboard"):Connect(onMonthlyLeaderboardModelAdded)

	for _, v5 in CollectionService:GetTagged("MonthlyTriumphLeaderboard") do
		onMonthlyLeaderboardModelAdded(v5)
	end

	CollectionService:GetInstanceRemovedSignal("DailyTriumphLeaderboard"):Connect(function(p)
		v[p] = nil
	end)

	CollectionService:GetInstanceRemovedSignal("MonthlyTriumphLeaderboard"):Connect(function(p)
		v2[p] = nil
	end)

	channel:onEvent("LeaderboardDailyUpdated", function(options)
		v3 = options or {}
		table.sort(v3, LeaderboardOrder.isBefore)
		updateDailyBoards() -- inferred equivalent call
	end)

	channel:onEvent("LeaderboardMonthlyUpdated", function(options)
		v4 = options or {}
		table.sort(v4, LeaderboardOrder.isBefore)
		updateMonthlyBoards() -- inferred equivalent call
	end)

	channel:onEvent("LeaderboardDailyKeyUpdated", function(p: string, p2)
		if not p2 then
			return
		end

		local where = Sift.Array.findWhere(v3, function(p3): boolean
			return p3.key == p
		end)

		if where then
			v3[where] = p2
		else
			table.insert(v3, p2)
		end

		table.sort(v3, LeaderboardOrder.isBefore)
		updateDailyBoards() -- inferred equivalent call
	end)

	channel:onEvent("LeaderboardMonthlyKeyUpdated", function(p: string, p2)
		if not p2 then
			return
		end

		local where = Sift.Array.findWhere(v4, function(p3): boolean
			return p3.key == p
		end)

		if where then
			v4[where] = p2
		else
			table.insert(v4, p2)
		end

		table.sort(v4, LeaderboardOrder.isBefore)
		updateMonthlyBoards() -- inferred equivalent call
	end)

	task.spawn(function()
		local v5 = channel:invokeServer("Request")

		if not v5 then
			return
		end

		v3 = v5.Daily or {}
		v4 = v5.Monthly or {}

		table.sort(v3, LeaderboardOrder.isBefore)
		table.sort(v4, LeaderboardOrder.isBefore)
		updateDailyBoards() -- inferred equivalent call
		updateMonthlyBoards() -- inferred equivalent call
	end)
end

task.spawn(LeaderboardDisplayController.init)
return LeaderboardDisplayController