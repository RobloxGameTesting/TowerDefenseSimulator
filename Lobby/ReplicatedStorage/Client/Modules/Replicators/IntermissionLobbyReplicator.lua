local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = ReplicatedStorage:WaitForChild("Client")

local ViewController = require(Client.Interfaces.LegacyInterface.Controllers.ViewController)

local Charm = require(ReplicatedStorage.Packages.Charm)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local IntermissionStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.IntermissionStore)
local LobbyBoard = require(ReplicatedStorage.Client.Modules.LobbyBoard)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

local PVPIntermissionStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.PVPIntermissionStore)
local PointerArrow = require(ReplicatedStorage.Client.Modules.PointerArrow)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local v = false
local v2 = false
local v3 = false

local channel = Network.Channel("LobbyVoting")

local VoteIcon = ReplicatedStorage.Assets.UI.VoteIcon

local Totems = ReplicatedStorage.Assets.Totems
local Crown = ReplicatedStorage.Assets.Models.Crown
local v4 = Maid.new()
local v5 = Maid.new()

local v6 = false
task.spawn(function()
	local success, result = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(Players.LocalPlayer.UserId, 10518590)
	end)

	if success and result then
		v6 = true
	end
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p, p2, p3)
	if p == Players.LocalPlayer and p2 == 10518590 and p3 then
		v6 = true
	end
end)

local v7 = nil
task.spawn(function()
	local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
	v7 = PlayerReplicator.GetLocalPlayer():expect()
end)

local function hasVIPAccess()
	local replicator = v7 and v7.Replicator

	return v6 or replicator and (replicator:Get("LegacyVIP") or replicator:Get("VIPPlus"))
end

v4:Mark(v5)

local random = Random.new()

local v8 = {}

Players.PlayerAdded:Connect(function(player)
	v8[player] = Maid.new()
end)
local v9 = {}
local v10 = {}

for _, v11 in Players:GetPlayers() do
	v8[v11] = Maid.new()
end

Players.PlayerRemoving:Connect(function(player)
	if v8[player] then
		v8[player]:Sweep()
		v8[player] = nil
	end
end)

local v11 = {
	Color3.new(253 / 255, 41 / 255, 67 / 255),
	Color3.new(1 / 255, 162 / 255, 1),
	Color3.new(2 / 255, 184 / 255, 87 / 255),
	BrickColor.new("Bright violet").Color,
	BrickColor.new("Bright orange").Color,
	BrickColor.new("Bright yellow").Color,
	BrickColor.new("Light reddish violet").Color,
	BrickColor.new("Brick yellow").Color
}

local function loadInventory() -- 1 equivalent call inferred from this helper
	ViewController:setView("Inventory")
end

local function removeInventory() -- 1 equivalent call inferred from this helper
	ViewController:setView("")
end

local function getNameValue(name: string)
	local nameValue = 0

	for i = 1, #name do
		local v12 = string.byte((string.sub(name, i, i)))
		local v13 = #name - i + 1

		if #name % 2 == 1 then
			v13 -= 1
		end

		if v13 % 4 >= 2 then
			v12 = -v12
		end

		nameValue += v12
	end

	return nameValue
end

local function getNameColor(userId: number) -- 2 equivalent calls inferred from this helper
	local playerByUserId = Players:GetPlayerByUserId(userId)

	if playerByUserId and playerByUserId.Team ~= nil then
		return playerByUserId.TeamColor.Color
	end

	return v11[(getNameValue(playerByUserId.Name) + 0) % #v11 + 1]
end

local function setMapSelectEnabled(flag: boolean) -- 3 equivalent calls inferred from this helper
	IntermissionStore.setMapOverrideVisible(flag)
end

UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Escape then
		setMapSelectEnabled(false) -- inferred equivalent call
	end
end)
setMapSelectEnabled(false) -- inferred equivalent call
local v12 = {}
local v13 = nil

local function refreshVotes()
	local v14 = {}

	for _, v15 in v9 do
		if v15.name then
			v14[v15.name] = 0
		end
	end

	for _, v15 in v12 do
		local map = v15.map
		v14[map] += 1
	end

	local v15 = 0
	local v16 = nil

	for k, text in pairs(v14) do
		local v17 = v10[k]

		if v17 then
			v17._countUI.Value.Text = text
		end

		if not (v15 < text) then
			continue
		end

		v16 = k
		v15 = text
	end

	if not v16 then
		v5:Sweep()
	elseif v16 and v13 ~= v16 then
		v5:Sweep()
		local v17 = v10[v16]
		v13 = v16

		if v17 then
			local clone = Crown:Clone()
			clone:PivotTo(v17.model.Hitboxes.Top.CFrame)

			local v18 = { progress = 0 }
			local total = 0

			local size = clone.Size
			clone.Size = Vector3.new(0, 0, 0)

			clone.Parent = workspace.Trash

			spr.target(clone, 0.6, 1, {
				Size = size * 2
			})

			spr.target(v18, 0.5, 1, { progress = 1 })

			local cframe = clone.CFrame
			local v19 = (v17.model.Hitboxes.Top.CFrame + Vector3.new(0, 8, 0)) * CFrame.Angles(0, 9.42477796076938, 0)

			v5:Mark(RunService.Heartbeat:Connect(function(dt)
				total += dt
				clone.CFrame = cframe:Lerp(v19, v18.progress) * CFrame.Angles(0, total * 2, 0)
			end))

			v5:Mark(function()
				spr.target(clone, 1, 4, { Transparency = 1, Size = Vector3.new(0, 0, 0) })
				task.delay(2, function()
					clone:Destroy()
				end)
			end)
		end
	end
end

local Time = ReplicatedStorage.State.Timer.Time

local function updateTimer() -- 1 equivalent call inferred from this helper
	IntermissionStore.setVoteTimeLeft(Time.Value)
end

updateTimer() -- inferred equivalent call
Time.Changed:Connect(updateTimer)

local function onIntermissionLobby(instance)
	v2 = GameState.Replicator:Get("GameMode") == "PVP"
	v3 = GameState.Replicator:Get("Ranked") == true
	v = false

	local children = instance:WaitForChild("Boards"):GetChildren()

	for _, child in ipairs(children) do
		local v14 = tonumber(string.match(child.Name, "%d+"))
		local v15 = LobbyBoard.new(child, v14)

		if v14 == 2 then
			task.delay(10, function()
				if not v and workspace:FindFirstChild("IntermissionLobby") then
					PointerArrow.new(workspace.IntermissionLobby.VoteTarget.Position)
				end
			end)
		end

		v9[v14] = v15

		if v15.name then
			v10[v15.name] = v15
		end

		v15:BindToDestroy(function()
			v9[v14] = nil

			if v15.name then
				v10[v15.name] = nil
			end
		end)

		v15:BindSetMapChange(function(p, p2)
			if p2 then
				v10[p2] = nil
			end

			v10[p] = v15
		end)

		v15:BindClearVotes(function(p)
			if v8[p] then
				v8[p]:Sweep()
			end
		end)

		v15:BindPromptTrigger(function(p, player)
			if p and player.Character then
				channel:FireServer("Vote", p, player.Character:GetPivot().Position)
			end
		end)
	end

	IntermissionStore.setIntermissionVisible(true)

	v4:Mark(function()
		pcall(function()
			instance:Destroy()
		end)
	end)

	v4:Mark(function()
		IntermissionStore.setIntermissionVisible(false)
	end)

	v4:Mark(function()
		PointerArrow.clear()
	end)

	v4:Mark(IntermissionStore.OverrideMap:Connect(function(p)
		local v14, v15 = channel:InvokeServer("Override", p)

		local color = Color3.fromRGB(0, 236, 0)
		local text = "Map changed to " .. p

		if not v14 then
			color = Color3.fromRGB(236, 0, 0)
			text = v15
		end

		Notification.Create({ Text = text, Color = color })
		setMapSelectEnabled(false) -- inferred equivalent call
	end))

	v4:Mark(channel:On("Ready", function(p: number, p2: number)
		IntermissionStore.setTotalPlayers(p2)
		IntermissionStore.setReadyPlayers(p)
	end))

	v4:Mark(channel:On("Veto", function(p: number, p2: number)
		IntermissionStore.setTotalVetoPlayers(p2)
		IntermissionStore.setVetoPlayers(p)
		IntermissionStore.setIsReady(false)
	end))

	local v14, v15, v16, v17 = channel:InvokeServer("GetVoteStats")
	IntermissionStore.setTotalVetoPlayers(v17)
	IntermissionStore.setVetoPlayers(v16)
	IntermissionStore.setTotalPlayers(v15)
	IntermissionStore.setReadyPlayers(v14)
	IntermissionStore.setIsReady(false)

	local function onViewChange(p)
		IntermissionStore.setIntermissionVisible(p ~= "Inventory")
	end

	v4:Mark(ViewController:onViewChange(onViewChange))

	v4:Mark(Charm.listen(function()
		return PVPIntermissionStore.getState().Enabled
	end, function(p)
		IntermissionStore.setIntermissionVisible((p and "Inventory" or "N/A") ~= "Inventory")
	end))

	v4:Mark(IntermissionStore.LoadInventory:Connect(loadInventory))

	v4:Mark(function()
		removeInventory() -- inferred equivalent call
		IntermissionStore.setIntermissionVisible(false)
	end)

	v4:Mark(IntermissionStore.Ready:Connect(function()
		channel:FireServer("Ready")
	end))

	v4:Mark(IntermissionStore.Veto:Connect(function()
		channel:FireServer("Veto")
	end))

	v4:Mark(channel:On("Override", function(p, p2: number, p3: string)
		local v18 = v9[p2]
		assert(v18, "No board with id " .. p2)

		v18:SetMap(p3, p)
	end))

	v4:Mark(channel:On("Vote", function(p, p2: number, p3)
		if p then
			if p2 then
				if p == Players.LocalPlayer then
					v = true
					PointerArrow.clear()
				end

				local v18 = v9[p2]
				assert(v18, "No board with id " .. p2)

				v12[p] = p3

				for _, v19 in v9 do
					if p == Players.LocalPlayer then
						v19.Prompt.Enabled = v18 ~= v19
					end

					v19:RemoveVote(p)
				end

				local v19 = v8[p]

				v19:Sweep()

				if p3 == nil then
					refreshVotes()
					return
				end

				local clone = Totems:FindFirstChild(p3.skin):Clone()
				local primaryPart = clone.PrimaryPart

				for _, part in clone:GetDescendants() do
					if not part:IsA("BasePart") then
						continue
					end

					part.CanCollide = false
					part.CanTouch = false
					part.Massless = true
				end

				local numberValue = Instance.new("NumberValue")
				numberValue.Parent = clone

				numberValue.Value = 0
				numberValue.Changed:Connect(function(p4)
					clone:ScaleTo((math.max(0.001, p4)))

					if clone:FindFirstChild("Beam") then
						clone.Beam:ScaleTo((math.max(0.001, p4 * 0.25)))
					end
				end)

				clone:PivotTo(CFrame.new(p3.position))
				spr.target(numberValue, 1, 4, { Value = 1 })

				local v20 = SpringClass.new(0, random:NextNumber(0.2, 0.5), 12)
				local v21 = SpringClass.new(0, 1, random:NextNumber(10, 14))
				local v22 = SpringClass.new(
					random:NextNumber(-1.5707963267948966, 1.5707963267948966),
					random:NextNumber(0.2, 0.5),
					random:NextNumber(5, 8)
				)

				local clone2 = VoteIcon:Clone()
				clone2.Container.TextLabel.Visible = p == Players.LocalPlayer
				clone2.Container.Icon.Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=420&h=420"
				local uiStroke = clone2.Container.Icon.UIStroke
				uiStroke.Color = getNameColor(p.UserId) -- inferred equivalent call
				clone2.Parent = primaryPart

				clone2.Container.Size = UDim2.new(0, 0, 0, 0)

				spr.target(clone2.Container, 1, 6, { Size = UDim2.fromScale(1, 0.9) })

				v20.t = 0
				v21.t = random:NextNumber(-12.566370614359172, 12.566370614359172)
				v22.t = 0

				v20.v = 40

				v19:Mark(RunService.Heartbeat:Connect(function()
					clone:PivotTo(CFrame.new(p3.position + Vector3.new(0, math.abs(v20.p), 0)) * CFrame.Angles(v22.p, v21.p, 0))
				end))
				v19:Mark(task.delay(0.25, function()
					for _, descendant in primaryPart:GetDescendants() do
						if descendant:IsA("ParticleEmitter") then
							local emitCountRNG = descendant:GetAttribute("EmitCountRNG")
							local emitCount = descendant:GetAttribute("EmitCount")

							if emitCountRNG then
								descendant:Emit(random:NextNumber(emitCountRNG.Min, emitCountRNG.Max))
							elseif emitCount then
								descendant:Emit(emitCount)
							end
						elseif descendant:IsA("Sound") then
							local playbackSpeedRNG = descendant:GetAttribute("PlaybackSpeedRNG")

							if playbackSpeedRNG then
								descendant.PlaybackSpeed = random:NextNumber(playbackSpeedRNG.Min, playbackSpeedRNG.Max)
							end

							descendant:Play()
						end
					end
				end))

				primaryPart.Color = getNameColor(p.UserId) -- inferred equivalent call

				v19:Mark(function()
					spr.target(numberValue, 1, 4, { Value = 0 })

					spr.target(clone2.Container.Icon, 1, 4, {
						ImageTransparency = 1,
						BackgroundTransparency = 1
					})

					spr.target(clone2.Container.Icon.UIStroke, 1, 4, { Transparency = 1 })

					spr.target(clone2.Container.TextLabel, 1, 4, { TextTransparency = 1 })

					spr.target(clone2.Container.TextLabel.UIStroke, 1, 4, { Transparency = 1 })

					spr.target(clone2.Container, 1, 4, { Size = UDim2.new(0, 0, 0, 0) })

					task.delay(2, function()
						clone:Destroy()
					end)
				end)

				v18:AddVote(p)

				clone.Parent = workspace.Trash
				refreshVotes()
			else
				for _, v18 in v9 do
					v18:RemoveVote(p)
					v12[p] = nil
				end

				v8[p]:Sweep()
				refreshVotes()

				if p == Players.LocalPlayer then
					for _, v18 in v9 do
						v18.Prompt.Enabled = true
					end
				end

				refreshVotes()
			end
		else
			for _, v18 in pairs(v9) do
				v18:ClearVotes()
			end

			for _, v18 in v9 do
				v18.Prompt.Enabled = true
			end

			v12 = {}
			refreshVotes()
		end
	end))

	if not (v2 and v3) then
		local proximityPrompt = Instance.new("ProximityPrompt")
		proximityPrompt.MaxActivationDistance = 10
		proximityPrompt.RequiresLineOfSight = false
		proximityPrompt.HoldDuration = 0.1
		proximityPrompt.ObjectText = "Override Map"
		proximityPrompt.Style = Enum.ProximityPromptStyle.Custom
		proximityPrompt.Parent = instance:WaitForChild("MapVote")

		proximityPrompt.Triggered:Connect(function(player)
			if player ~= Players.LocalPlayer then
				return
			end

			local replicator = v7 and v7.Replicator

			if
				v6
				or replicator and (replicator:Get("LegacyVIP") or replicator:Get("VIPPlus"))
				or GameState.IsPrivateServer
			then
				IntermissionStore.setMapOverrideVisible(true)
				return
			end

			Notification.Create({
				Text = "you need to be a VIP user to override maps!",
				Color = Color3.fromRGB(236, 0, 0)
			})

			MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, 10518590)
		end)

		local proximityPrompt2 = Instance.new("ProximityPrompt")
		proximityPrompt2.MaxActivationDistance = 10
		proximityPrompt2.RequiresLineOfSight = false
		proximityPrompt2.HoldDuration = 0.1
		proximityPrompt2.ObjectText = "Open Inventory"
		proximityPrompt2.Style = Enum.ProximityPromptStyle.Custom
		proximityPrompt2.Parent = instance:WaitForChild("Inventory")

		proximityPrompt2.Triggered:Connect(function(player)
			if player ~= Players.LocalPlayer then
				return
			end

			loadInventory() -- inferred equivalent call
		end)
	end

	v4:Mark(function()
		IntermissionStore.setMapOverrideVisible(false)
	end)
end

CollectionService:GetInstanceAddedSignal("IntermissionLobby"):Connect(onIntermissionLobby)
CollectionService:GetInstanceRemovedSignal("IntermissionLobby"):Connect(function()
	v4:Sweep()

	for _, v14 in v9 do
		v14:Destroy()
	end

	for _, v14 in pairs(v8) do
		v14:Sweep()
	end

	table.clear(v9)
end)

for _, v14 in ipairs(CollectionService:GetTagged("IntermissionLobby")) do
	task.defer(onIntermissionLobby, v14)
end

return {}