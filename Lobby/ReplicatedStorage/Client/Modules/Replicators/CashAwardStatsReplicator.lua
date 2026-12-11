local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CashAwardStatsReplicator = {}

local CaptureEditor = require(ReplicatedStorage.Client.Controllers.Shared.DebugController.Tools.CaptureEditor)
local ClientItemPickupData = require(ReplicatedStorage.Shared.Data.SharedData.ClientItemPickupData)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local channel = Network.Channel("Cash")

local ItemPickups = ReplicatedStorage.Assets.ItemPickups

local v = {}

local function makeCounter()
	local cashCounter = Instance.new("Attachment")
	cashCounter.Name = "CashCounter"
	cashCounter.Parent = workspace.Terrain

	local clone = ItemPickups.BaseItemPickupUI:Clone()

	clone.Parent = cashCounter
	clone.ClipsDescendants = false

	local clone2 = ItemPickups.ItemPickupUI:Clone()
	clone2.Parent = cashCounter

	return cashCounter, clone, clone2
end

local function makeCounterVisible(ui, flag: boolean)
	local v2 = flag and 0.2 or 0.4
	TweenService:Create(ui.Icon, TweenInfo.new(v2), {
		ImageTransparency = flag and 0 or 1
	}):Play()

	TweenService:Create(ui.Value, TweenInfo.new(v2), {
		TextTransparency = flag and 0 or 1
	}):Play()

	TweenService:Create(ui.Value.UIStroke, TweenInfo.new(v2), {
		Transparency = flag and 0 or 1
	}):Play()

	if flag then
		TweenService:Create(ui.UIScale, TweenInfo.new(v2, Enum.EasingStyle.Back), { Scale = 0.5 }):Play()
		return
	end

	local attachment = ui:FindFirstAncestorOfClass("Attachment")
	TweenService:Create(attachment, TweenInfo.new(v2), {
		WorldCFrame = attachment.WorldCFrame * CFrame.new(0, 0.1, 0)
	}):Play()

	Debris:AddItem(attachment, v2)
end

function CashAwardStatsReplicator.IncrementCounter(p, p2: number, position: Vector3)
	if CaptureEditor.toggleCashUI and CaptureEditor.toggleCashUI:get() then
		return
	end

	local v2 = v[p]
	local cashCounter

	if v2 then
		local _ui = v2.ui
		local _billboard = v2.billboard
		cashCounter = v2.attachment
	end

	if not v2 then
		local icon = ClientItemPickupData[Enum2.ItemPickupType.Cash].Icon
		cashCounter = Instance.new("Attachment")
		cashCounter.Name = "CashCounter"
		cashCounter.Parent = workspace.Terrain

		local clone = ItemPickups.BaseItemPickupUI:Clone()

		clone.Parent = cashCounter
		clone.ClipsDescendants = false

		local clone2 = ItemPickups.ItemPickupUI:Clone()
		clone2.Parent = cashCounter

		if typeof(icon) == "number" then
			icon = string.format("rbxassetid://%d", icon)
		end

		clone2.Icon.Image = icon
		clone2.UIScale.Scale = 0
		clone2.Parent = clone.Frame

		v2 = {
			ui = clone2,
			billboard = clone,
			attachment = cashCounter,
			amount = 0,
			delta = 0
		}

		v[p] = v2
	end

	v2.delta = 0
	v2.amount += p2
	v2.ui.Value.Text = `+{v2.amount}`
	cashCounter.WorldCFrame = CFrame.new(position)

	makeCounterVisible(v2.ui, true)
end

channel:On("PickUp", function(items)
	for _, list in items do
		local v2, v3 = unpack(list)
		local guid = HttpService:GenerateGUID(false)

		CashAwardStatsReplicator.IncrementCounter(guid, v3, v2)
	end
end)

RunService.Heartbeat:Connect(function(dt: number)
	local v2 = dt * GameState.TimeScale

	for k, v3 in v do
		v3.delta += v2

		if not (v3.delta > 0.8) then
			continue
		end

		makeCounterVisible(v3.ui, false)
		v[k] = nil
	end
end)

return CashAwardStatsReplicator