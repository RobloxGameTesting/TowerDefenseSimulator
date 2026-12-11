local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardOrder = require(ReplicatedStorage.Shared.Modules.LeaderboardOrder)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Sift = require(ReplicatedStorage.Packages.Sift)

local v = {
	Triumphs = { modelName = "TriumphMonthlyLeaderboard", partName = "Triumphs" },
	Experience = { modelName = "ExpMonthlyLeaderboard", partName = "Experience" }
}

local channel = NewNetwork.Channel("LobbyLeaderboard")
local v2 = {}
local v3 = {}
local LeaderboardsController = {}

for k in v do
	v2[k] = {}
	v3[k] = {}
end

local function updateMonthText(p) -- 2 equivalent calls inferred from this helper
	if not p then
		return
	end

	local now = DateTime.now()
	p.Text = `{now:FormatUniversalTime("MMMM", "en-us")} {now:FormatUniversalTime("YYYY", "en-us")}`
end

local function onLeaderboardModelAdded(p: string, model)
	local child = model:FindFirstChild(v[p].partName)

	if not child then
		return
	end

	local displayGui = child:FindFirstChild("DisplayGui")

	if not displayGui then
		return
	end

	displayGui.ResetOnSpawn = false
	displayGui.Adornee = displayGui.Parent
	displayGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local month = displayGui:FindFirstChild("Month")
	updateMonthText(month) -- inferred equivalent call
	local container = displayGui:FindFirstChild("Container")
	local bin = container and container:FindFirstChild("Bin")
	local template = bin and bin:FindFirstChild("Template")

	if template and bin then
		template.Visible = false
		v2[p][model] = {
			template = template,
			scrollingFrame = bin,
			items = {},
			monthTextLabel = month
		}
	end
end

local function updateBoardModel(p: string, p2)
	local v4 = v2[p][p2]

	if not v4 then
		return
	end

	local v5 = v3[p]
	local items = v4.items

	for k, v6 in v5 do
		if items[v6.key] then
			local item = items[v6.key]
			item.LayoutOrder = k
			item.Title.Rank.Text = `#{k}`
			item.Stats.Level.Value.Text = v6.value.level
			item.Stats[p].Value.Text = v6.sortKey
		else
			local clone = v4.template:Clone()
			clone.Name = "PlayerId:#" .. v6.key
			clone.LayoutOrder = k
			clone.Title.Rank.Text = `#{k}`
			clone.Title.Username.Text = `Player#{v6.key}`

			task.spawn(function()
				pcall(function()
					clone.Title.Username.Text = Players:GetNameFromUserIdAsync((tonumber(v6.key)))
				end)
			end)

			clone.Icon.Image = `rbxthumb://type=AvatarHeadShot&id={v6.key}&w=150&h=150`
			clone.Stats.Level.Value.Text = v6.value.level
			clone.Stats[p].Value.Text = v6.sortKey
			clone.Parent = v4.scrollingFrame
			clone.Visible = true

			items[v6.key] = clone
		end
	end

	for k, item in items do
		if Sift.Array.findWhere(v5, function(p3): boolean
			return p3.key == k
		end) then
			continue
		end

		item:Destroy()
		items[k] = nil
	end
end

local function updateAllBoards(p: string) -- 2 equivalent calls inferred from this helper
	for k in v2[p] do
		updateBoardModel(p, k)
	end
end

local function applyLeaderboardUpdate(p: string, options)
	v3[p] = options or {}

	for _, v4 in v2[p] do
		updateMonthText(v4.monthTextLabel) -- inferred equivalent call
	end

	updateAllBoards(p) -- inferred equivalent call
end

local function applyKeyUpdate(p: string, p2: string, p3)
	local v4 = v3[p]

	if not p3 then
		return
	end

	local where = Sift.Array.findWhere(v4, function(p4): boolean
		return p4.key == p2
	end)

	if where then
		v4[where] = p3
	else
		table.insert(v4, p3)
	end

	table.sort(v4, LeaderboardOrder.isBefore)
	updateAllBoards(p) -- inferred equivalent call
end

local function tryRegisterModel(k: string, model) -- 2 equivalent calls inferred from this helper
	if not model:IsA("Model") then
		return
	end

	onLeaderboardModelAdded(k, model)
	updateBoardModel(k, model)
end

function LeaderboardsController.init()
	local leaderboards = workspace:WaitForChild("Lobby"):FindFirstChild("Leaderboards")

	if not leaderboards then
		warn("Leaderboards folder not found in workspace.Lobby")
		return
	end

	for k, v4 in v do
		local child = leaderboards:FindFirstChild(v4.modelName)

		if child then
			tryRegisterModel(k, child) -- inferred equivalent call
		end

		leaderboards.ChildAdded:Connect(function(child2)
			if child2.Name == v4.modelName then
				tryRegisterModel(k, child2) -- inferred equivalent call
			end
		end)

		leaderboards.ChildRemoved:Connect(function(model)
			if model.Name == v4.modelName and model:IsA("Model") then
				v2[k][model] = nil
			end
		end)
	end

	channel:onEvent("TriumphsMonthlyUpdated", function(p)
		applyLeaderboardUpdate("Triumphs", p)
	end)

	channel:onEvent("ExperienceMonthlyUpdated", function(p)
		applyLeaderboardUpdate("Experience", p)
	end)

	channel:onEvent("TriumphsMonthlyKeyUpdated", function(p, p2)
		applyKeyUpdate("Triumphs", p, p2)
	end)

	channel:onEvent("ExperienceMonthlyKeyUpdated", function(p, p2)
		applyKeyUpdate("Experience", p, p2)
	end)

	task.spawn(function()
		local v4 = channel:invokeServer("Request")

		if not v4 then
			return
		end

		for k in v do
			applyLeaderboardUpdate(k, v4[k] or {})
		end
	end)
end

task.spawn(LeaderboardsController.init)
return LeaderboardsController