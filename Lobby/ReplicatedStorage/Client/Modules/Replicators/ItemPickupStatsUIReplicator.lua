local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ItemPickupStatsUIReplicator = {}

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local ClientItemPickupData = require(ReplicatedStorage.Shared.Data.SharedData.ClientItemPickupData)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local LocalPlayer = Players.LocalPlayer

local ItemPickups = ReplicatedStorage.Assets.ItemPickups

local attachment = Instance.new("Attachment")
attachment.Parent = workspace.Terrain

local v = {}

local clone = ItemPickups.BaseItemPickupUI:Clone()
clone.Parent = attachment
clone.ClipsDescendants = false

local clone2 = ItemPickups.ItemPickupUI:Clone()
clone2.Parent = attachment

local function makeCounterVisible(ui, flag: boolean)
	local v2 = flag and 0.4 or 0.6
	spr.target(ui.UIScale, 1, flag and 6 or 4, {
		Scale = flag and 0.5 or 0
	})
	TweenService:Create(ui.Icon, TweenInfo.new(v2), {
		ImageTransparency = flag and 0 or 1
	}):Play()
	TweenService:Create(ui.Value, TweenInfo.new(v2), {
		TextTransparency = flag and 0 or 1
	}):Play()
	TweenService:Create(ui.Value.UIStroke, TweenInfo.new(v2), {
		Transparency = flag and 0 or 1
	}):Play()
end

function ItemPickupStatsUIReplicator.IncrementCounter(p: number, p2: number)
	local v2 = ClientItemPickupData[p]
	assert(v2, "Invalid pickup type: " .. tostring(p))

	if not v[p] then
		local clone3 = clone2:Clone()

		local icon = v2.Icon

		if typeof(icon) == "number" then
			icon = string.format("rbxassetid://%d", icon)
		end

		clone3.Icon.Image = icon
		clone3.UIScale.Scale = 0
		clone3.Parent = clone.Frame

		v[p] = { ui = clone3, amount = 0, lastRunTime = os.clock(), enabled = true }
	end

	local v3 = v[p]

	v3.amount += p2
	v3.lastRunTime = os.clock()
	v3.enabled = true

	v3.ui.Value.Text = "+" .. v3.amount
	spr.bump(v3.ui.UIScale, 1, 6, { Scale = 4 })

	makeCounterVisible(v3.ui, true)
end

Scheduler.add("ItemPickupStatsUIReplicator", RunService.Heartbeat, function()
	local now = os.clock()

	local character = LocalPlayer.Character

	local primaryPart = character and character.PrimaryPart

	if primaryPart then
		attachment.WorldPosition = primaryPart.Position
	end

	for _, v2 in v do
		if not (now - v2.lastRunTime >= 4 and v2.enabled) then
			continue
		end

		v2.enabled = false
		v2.amount = 0
		makeCounterVisible(v2.ui, false)
	end
end)

return ItemPickupStatsUIReplicator