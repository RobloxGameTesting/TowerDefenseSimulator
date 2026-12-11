local Chat = game:GetService("Chat")
local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)

local PlayerController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.PlayerController)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local SharedDailyRewards = require(ReplicatedStorage.Shared.Modules.SharedDailyRewards)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local UnboxingController = require(ReplicatedStorage.Client.Controllers.Shared.UnboxingController)
local UserPolicies = require(ReplicatedStorage.Shared.Modules.UserPolicies)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local rad = Math.rad(35)

local rad2 = Math.rad(45)
local v = rad2 / 2 - Math.rad(1)
local v2 = { IDLE = 0, ACTIVE = 1 }

local random = Random.new()
local LocalPlayer = Players.LocalPlayer
local v3 = nil
local v4 = {}
local v5 = 70
local clones = {}
local v6 = SpringClass.new(0, 0.7, 5)
local v7 = SpringClass.new(0, 0.7, 10)
local channel = NewNetwork.Channel("DailySpin")
local v8 = 0
local dailySpinWheel = workspace:WaitForChild("Lobby"):WaitForChild("DailySpinWheel")

local parent = dailySpinWheel.Parent

local root = dailySpinWheel.Wheel.Model.Root
local arrowPointingDown = dailySpinWheel.Wheel.ArrowPointingDown
local interact = dailySpinWheel.Interaction.Prompt.Interact
local highlight = dailySpinWheel.Highlight
local spin = dailySpinWheel.Wheel.Body.EmitPoint_SpinEffect.Spin
local frame = dailySpinWheel.Wheel.Frame
local surfaceGui = dailySpinWheel.SurfaceGui
local v9 = {}
local v10 = {}
local parent2 = Create("Folder", { Name = "Display", Parent = dailySpinWheel })

local v11 = 0
local v12 = 0
local v13 = 0
local v14 = true

local function setPaidRandomItemPolicyState(flag: boolean)
	v14 = flag
	dailySpinWheel.Parent = parent
	interact.Enabled = v8 == 0
	spin.Enabled = true

	for _, v15 in clones do
		v15.Container.Frame.Chance.Visible = true
	end
end

v14 = true
dailySpinWheel.Parent = parent
interact.Enabled = v8 == v2.IDLE
spin.Enabled = true

for _, v15 in clones do
	v15.Container.Frame.Chance.Visible = true
end

UserPolicies(LocalPlayer):andThen(function(p)
	v14 = p.ArePaidRandomItemsRestricted ~= false
	dailySpinWheel.Parent = parent
	interact.Enabled = v8 == v2.IDLE
	spin.Enabled = true

	for _, v15 in clones do
		v15.Container.Frame.Chance.Visible = true
	end
end):catch(function()
	v14 = true
	dailySpinWheel.Parent = parent
	interact.Enabled = v8 == v2.IDLE
	spin.Enabled = true

	for _, v15 in clones do
		v15.Container.Frame.Chance.Visible = true
	end
end)

local function animateNeon(instance)
	local clone = instance:Clone()
	clone:ClearAllChildren()
	clone.CFrame = instance.CFrame

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = clone
	weldConstraint.Part1 = instance
	weldConstraint.Parent = clone

	clone.Material = Enum.Material.Neon
	clone.Parent = instance

	TweenService:Create(clone, TweenInfo.new(0.4, Enum.EasingStyle.Sine), {
		Size = clone.Size * 1.2,
		Transparency = 1
	}):Play()

	Debris:AddItem(clone, 0.4)
end

local function getRewardKey(value)
	local v15 = {}

	for k, v16 in value.value do
		v15[k] = tostring(v16)
	end

	return `{value.type}:{tbl.concat(v15, ":")}`
end

local function updateShownRewardKeys(items)
	local set = {}
	local flag = false

	for _, item in items do
		set[getRewardKey(item.value)] = true
		flag = true
	end

	local v15

	if flag then
		v15 = HttpService:JSONEncode(set)
	end

	LocalPlayer:SetAttribute("DailySpinShownRewardKeys", v15)
end

local function getDisplayChances(list, total: number)
	local displayChances = {}
	local v15 = {}
	local total2 = 0

	if total <= 0 then
		return displayChances
	end

	for i = 1, 8 do
		local item = list[i]

		if not item then
			continue
		end

		local v16 = SharedDailyRewards.SpinRewardWeights[item.rarity] / total * 10000

		local floor = Math.floor(v16)

		displayChances[i] = floor
		total2 += floor
		tbl.insert(v15, {
			index = i,
			remainder = v16 - floor
		})
	end

	tbl.sort(v15, function(p, p2): boolean
		if p.remainder == p2.remainder then
			return p.index < p2.index
		end

		return p.remainder > p2.remainder
	end)

	for i = 1, 10000 - total2 do
		local v16 = v15[i]

		if not v16 then
			break
		end

		local index = v16.index
		displayChances[index] += 1
	end

	return displayChances
end

local function updateSpinWheel(list)
	if v8 == 1 then
		v3 = list
		return
	end

	updateShownRewardKeys(list)
	local total = 0

	for i = 1, 8 do
		local item = list[i]

		if item then
			total += SharedDailyRewards.SpinRewardWeights[item.rarity]
		end
	end

	local displayChances = getDisplayChances(list, total)

	for i = 1, 8 do
		local item = list[i]
		local v15 = clones[i]

		v4[i] = item and item.value

		if item then
			if not v15.Enabled then
				v15.Enabled = true
			end

			local v16 = nil
			local value = item.value
			local v17 = nil

			if value.type == "Currency" then
				v17 = Icons[value.value[1]]
			elseif value.type == "Consumable" then
				v17 = Asset("Consumables", value.value[1]).Icon
			elseif value.type == "Crate" then
				v17 = Asset("NewCrates", value.value[1]).Icon
			elseif value.type == "Skin" then
				local asset = Asset("Troops", value.value[1])
				local v18 = asset.Properties.SkinData and asset.Properties.SkinData[value.value[2]]

				v17 = v18 and v18.Icon or asset.Properties.Preview.Icon
			elseif value.type == "Tower" then
				v17 = Asset("Troops", value.value[1]).Properties.Preview.Icon
			end

			if value.value then
				for j = #value.value, 1, -1 do
					local v18 = value.value[j]

					if typeof(v18) == "number" then
						v16 = v18
						break
					end
				end
			end

			v15.Container.Frame.Icon.Image = typeof(v17) == "number" and `rbxassetid://{v17}` or v17 or ""

			v15.Container.Frame.Chance.Text = string.format("%.2f%%", (displayChances[i] or 0) / 100)
			v15.Container.Frame.Chance.Visible = true
			v15.Container.Frame.Value.Text = v16 and `x{v16}` or ""
		else
			v15.Enabled = false
		end
	end
end

local function resetWheelState()
	if v8 ~= 1 then
		return
	end

	v8 = 0

	if v3 then
		updateSpinWheel(v3)
		v3 = nil
	end
end

local function presentReward(kind: string, rarity: number, value)
	local item = value[1]
	local v15 = { unpack(value, 2) }

	local metadataForReward, v16 = UnboxingController.GetMetadataForReward(kind, item, unpack(v15))
	v16.rewardSound = ""

	if kind == "Crate" then
		v16.rewardScale = 0.25

		if v15[1] and v15[1] > 1 then
			v16.name = `x{v15[1]} {v16.name} Crates`
		end
	end

	v16.exclusivity = Enum2.CrateItemRarity.ToString(rarity)
	v16.exclusivityColor = SharedDailyRewards.CrateItemRarityColors[rarity] or Color3.new(1, 1, 1)

	return Promise.new(function(callback)
		local finished = v16.finished
		function v16.finished()
			if finished then
				finished()
			end

			callback()
		end

		UnboxingController.Present(metadataForReward, v16)
	end)
end

local function normalizeAngle(p) -- 3 equivalent calls inferred from this helper
	return p % (2 * Math.pi)
end

local function getWheelTick(angle: number) -- 2 equivalent calls inferred from this helper
	return Math.floor((normalizeAngle(angle) - v) / rad2) % 8 -- inferred equivalent call
end

local function getWheelTickDelta(wheelTick: number, wheelTick2: number) -- 1 equivalent call inferred from this helper
	local abs = Math.abs(wheelTick - wheelTick2)
	return Math.min(abs, 8 - abs)
end

local function getWheelSegment(cframe: CFrame)
	local _, _, v15 = (cframe * CFrame.Angles(0, 0, -Math.pi)):ToEulerAnglesXYZ()
	return (Math.abs(Math.floor((v15 - v) / rad2) - 4) - 1) % 8 + 1
end

local function setHighlightedSegment(adornee) -- 2 equivalent calls inferred from this helper
	if not adornee then
		return
	end

	highlight.Adornee = adornee
	highlight.OutlineColor = adornee.Color:lerp(Color3.new(1, 1, 1), 0.8)
end

local function spinWheelToTarget(p: number)
	if v8 == 1 then
		return
	end

	v8 = 1

	EmitterManager.manualEmit(dailySpinWheel.Wheel.Body)

	local rotation = root.CFrame.Rotation
	local v15 = p - root.Orientation.Z % 360

	local v16 = (15 + random:NextInteger(10, 15)) * 360
	local number = random:NextNumber(12, 18)

	v11 = 0
	dailySpinWheel.Wheel.Body.SpinIntro:Play()

	ViewController:setView("Crate")
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FieldOfView = 70,
		CFrame = dailySpinWheel.Wheel.Body.CameraAttachment.WorldCFrame * CFrame.new(0, 0, -20) * CFrame.Angles(0, -Math.pi, 0)
	}):Play()

	v5 = 70
	v13 = Math.rad(v16 + v15)

	local lastTime = tick()

	while lastTime + number > tick() do
		local v17 = (tick() - lastTime) / number
		local v18 = 1 - Math.pow(1 - v17, 10)
		v12 = v13 * v18
		v5 = Math.lerp(70, 55, v18)

		root.CFrame = CFrame.new(root.Position) * rotation * CFrame.Angles(0, 0, v12)

		if v18 > 0.99995 then
			break
		end

		RunService.Heartbeat:Wait()
	end

	v12 = v13
	v5 = 55

	root.CFrame = CFrame.new(root.Position) * rotation * CFrame.Angles(0, 0, v12)
end

local function restoreSpinPresentation() -- 2 equivalent calls inferred from this helper
	workspace.CurrentCamera.FieldOfView = 70
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	PlayerCharacterReplicator.HideCharacters(false)
	Chat.BubbleChatEnabled = true
end

local function shortestAngleDifference(angle, angle2)
	return Math.atan2(Math.sin(angle - angle2), Math.cos(angle - angle2))
end

for i = 1, 8 do
	local clone = surfaceGui:Clone()
	local create = Create("Part", {
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
		Parent = parent2,
		Size = Vector3.new(5, 5, 0),
		Transparency = 1,
		Name = tostring(i),
		clone
	})

	clone.Container.Frame.Size = UDim2.fromScale(0.6, 0.6)
	clone.Container.Frame.Position = UDim2.fromScale(0.5, 0.5)

	v10[i] = dailySpinWheel.Wheel.Model:WaitForChild((tostring(i)))
	clones[i] = clone
	v9[i] = create
end

local cframe = root:GetPivot()
local cframe2 = root:GetPivot()

RunService.Heartbeat:Connect(function(dt: number)
	local cframe3 = workspace.CurrentCamera.CFrame
	local v15 = v8 == 0
	local v16 = v8 == 1
	local v17

	if v15 then
		v17 = cframe3.LookVector:Dot((cframe2.Position - cframe3.Position).Unit) >= 0
		cframe2 = cframe * CFrame.Angles(0, 0, -Math.rad(5) * dt)

		if v17 then
			root:PivotTo(cframe2)
		end
	else
		v17 = true
	end

	if not v17 then
		cframe = cframe2
		return
	end

	if v16 then
		workspace.CurrentCamera.FieldOfView = v5 + v6.p
	end

	local _, _, v18 = cframe2:ToEulerAnglesXYZ()
	local _, _, v19 = cframe:ToEulerAnglesXYZ()

	local v20 = v10[getWheelSegment(cframe2)]
	local angle = normalizeAngle(v18) -- inferred equivalent call
	local angle2 = normalizeAngle(v19) -- inferred equivalent call
	local wheelTick = getWheelTick(angle) -- inferred equivalent call
	local wheelTick2 = getWheelTick(angle2) -- inferred equivalent call
	local v21 = Math.deg(Math.abs(shortestAngleDifference(angle, angle2)) / dt)

	if not (v21 < Math.huge) then
		v7.init(0, 0, 0)
		v21 = 0
	end

	local wheelTickDelta = getWheelTickDelta(wheelTick, wheelTick2) -- inferred equivalent call
	local clamped = Math.clamp((v21 - 100) / 200, 0, 1)
	spin.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, Math.lerp(0.8, 1, 1 - clamped), Math.lerp(0, 0.05, clamped)),
		NumberSequenceKeypoint.new(1, 1)
	})
	setHighlightedSegment(v20) -- inferred equivalent call

	if wheelTickDelta > 0 and v16 then
		local v22 = v7.v + Math.min(40, v21 / 10)

		local clone = dailySpinWheel.Wheel.Body.SpinTick:Clone()
		clone.Volume = random:NextNumber(clone.Volume * 0.8, clone.Volume * 1.2)
		clone.PlaybackSpeed = random:NextNumber(clone.PlaybackSpeed * 0.8, clone.PlaybackSpeed * 1.2)
		clone.PlayOnRemove = true
		clone.Parent = arrowPointingDown
		clone:Destroy()

		if v13 - v12 <= rad2 * 3 then
			v11 = Math.min(v11 + 1, 3)
			v6.v += 50

			if v20 then
				animateNeon(v20)
			end

			dailySpinWheel.Wheel.Body[`Bump{v11}`]:Play()

			if v20 then
				v20.EmitPoint_WheelSection.Tick_Wheel:Emit(1)
			end
		end

		v7.v = v22
	end

	if v16 and wheelTickDelta > 0 then
		EmitterManager.manualEmit(dailySpinWheel.Wheel.ArrowPointingDown)
	end

	arrowPointingDown.Motor6D.Transform = CFrame.Angles(
		-Math.clamp(v7.p, -Math.rad(15), Math.rad(15)) + (v16 and Math.sin(tick() * 50) * Math.rad(3) * Math.min(v21 / 2000, 1) or 0),
		0,
		0
	)

	cframe = cframe2
	cframe2 = root:GetPivot()

	local v22 = {}
	local v23 = {}

	for i = 1, 8 do
		local v24 = v9[i]
		local uiAttachment = v10[i].UIAttachment

		v22[#v22 + 1] = v24
		v23[#v23 + 1] = CFrame.new(uiAttachment.WorldPosition) * frame:GetPivot().Rotation * CFrame.Angles(0, -Math.pi / 2, 0) * CFrame.new(0, 0, -0.16)
	end

	workspace:BulkMoveTo(v22, v23, Enum.BulkMoveMode.FireCFrameChanged)
end)

interact.PromptShown:Connect(function()
	channel:fireUnreliableServer("WheelPromptShow")
	LocalPlayer:SetAttribute("DailySpinShown", true)
end)

interact.PromptHidden:Connect(function()
	LocalPlayer:SetAttribute("DailySpinShown", nil)
end)

interact.Triggered:Connect(function(player)
	if not (player == LocalPlayer and v8 ~= 1 and ViewController:getCurrentView() ~= "Crate") then
		return
	end

	if PlayerController:getSpinTickets() < 1 then
		if v14 then
			Notification.Error("Spin tickets cannot be purchased for your account.")
			return
		end

		ViewController:getEmitter("Shop"):Emit("Select", "Tickets")
		ViewController:setView("Shop")
	else
		interact.Enabled = false
		ViewController:setView("Loading")

		local lastTime = tick()
		local v15, v16 = channel:invokeServer("RedeemSpin")

		local v17 = tick() - lastTime

		if v17 < 0.5 then
			task.wait(0.5 - v17)
		end

		ViewController:setView("Hotbar")

		if v15 then
			local reward = v16.reward
			local v18 = -1

			for k, v19 in v4 do
				if tbl.deepCompare(v19, reward) then
					v18 = k
					break
				end
			end

			local success, result = pcall(function()
				local v19

				if v18 > 0 then
					local v20 = rad2 - rad
					local v21 = random:NextNumber(-v20, v20) / 2

					local v22 = (v18 - 1) * rad2 + v21

					PlayerCharacterReplicator.HideCharacters(true)
					Chat.BubbleChatEnabled = false

					spinWheelToTarget(Math.deg(v22))
					v19 = v10[getWheelSegment(root:GetPivot())]
					setHighlightedSegment(v19) -- inferred equivalent call
				end

				EmitterManager.manualEmit(v19 or dailySpinWheel.Wheel.Model)
				dailySpinWheel.Wheel.Body.Confetti:Play()

				if reward.type == "Currency" then
					task.wait(2)

					local v20 = (reward.value[1] == "Timescale" or reward.value[1] == "Spin") and " Tickets" or ""

					local create = Notification.Create
					local text

					if reward.value[2] then
						text = `You have received {reward.value[2]} {reward.value[1]}{v20}!`
					else
						text = `You have received {reward.value[1]} {reward.type}{v20}!`
					end

					create({ Text = text })
				else
					task.wait(1.9)
					Sound("SpinReward"):Play(true)
					task.wait(0.1)

					v5 = 70
					presentReward(reward.type, v16.rarity, reward.value):await()
				end
			end)

			if not success then
				warn(`Daily spin presentation failed: {result}`)
			end

			restoreSpinPresentation() -- inferred equivalent call
			updateSpinWheel(v16.newItems)

			local success2, result2 = pcall(resetWheelState)

			if not success2 then
				warn(`Daily spin wheel refresh failed: {result2}`)
			end

			ViewController:setView("Hotbar")
			interact.Enabled = true
		else
			Notification.Error(v16 or "An error occured while spinning the wheel, please try again!")

			interact.Enabled = true
		end
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	if v8 == 1 then
		restoreSpinPresentation() -- inferred equivalent call
	end
end)

updateSpinWheel({})
channel:onEvent("OnDailyRewardItems", updateSpinWheel)

return {}