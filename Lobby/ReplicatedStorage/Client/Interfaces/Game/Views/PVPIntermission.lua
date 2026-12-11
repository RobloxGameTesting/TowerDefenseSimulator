local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Modules = ReplicatedStorage.Client.Modules
local Components = Interfaces.Game.Components
local Hooks = Interfaces.Hooks

require(ReplicatedStorage.Client.Interfaces.Components.Button)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local PlayerReplicator = require(Modules.Replicators.PlayerReplicator)
require(ReplicatedStorage.Client.Interfaces.Components.Prompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ViewController = require(Interfaces.LegacyInterface.Controllers.ViewController)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useAttribute = require(ReplicatedStorage.Client.Interfaces.Hooks.useAttribute)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local PVPTowerInventoryHeader = require(Components.PVP.PVPTowerInventoryHeader)
local PVPTowerInventory = require(Components.PVP.PVPTowerInventory)

local useCache = require(Hooks.useCache)
require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useState = React.useState
local useGameStateValue = require(Hooks.useGameStateValue)
local usePlayerReplicatorValue = require(Hooks.usePlayerReplicatorValue)
local usePlayerTeams = require(Hooks.usePlayerTeams)
require(Hooks.useReactBindings)

local createElement = React.createElement
local useCallback = React.useCallback
local useBinding = React.useBinding
local useEffect = React.useEffect

local LocalPlayer = Players.LocalPlayer
local channel = Network.Channel("Inventory")
local channel2 = NewNetwork.Channel("PVP")

local function withIntermissionLogic(callback)
	return function()
		local banning = useGameStateValue("Banning")
		local v = useGameStateValue("EquippingPVPTowers")
		local v2 = useGameStateValue("GameMode", "")
		local v3 = useGameStateValue("Ranked")

		local v4 = useViewEnabled("Inventory") or banning
		local v5 = useViewEnabled("Banning")

		if v3 then
			if v and not banning then
				ViewController:setView("Inventory")
			elseif v5 or not banning then
				if not (v or v5) then
					ViewController:setView("Hotbar")
				end
			else
				ViewController:setView("Banning")
			end
		end

		if v2 == "PVP" and v4 then
			return createElement(callback, { banning = banning })
		end

		return nil
	end
end

local function getLocalReplicator() -- 2 equivalent calls inferred from this helper
	return PlayerReplicator.GetLocalPlayerRaw()
end

local function fastEquipTower(p: string)
	local localReplicator = getLocalReplicator() -- inferred equivalent call

	if not localReplicator then
		return
	end

	local equippedPVPTowers = localReplicator.EquippedPVPTowers
	local clone = tbl.clone(localReplicator.EquippedPVPTowers)
	local v = tbl.find(localReplicator.EquippedPVPTowers, p)

	if v then
		tbl.remove(clone, v)
	else
		tbl.insert(clone, p)

		while #clone > 4 do
			tbl.remove(clone, 1)
		end
	end

	localReplicator.Replicator:Set("EquippedPVPTowers", clone)

	local v2, v3 = channel:InvokeServer(v and "Unequip" or "Equip", "PVPTower", p)

	if not v2 then
		ViewController:notifyError(v3 or "failed to equip tower")
		localReplicator.Replicator:Set("EquippedPVPTowers", equippedPVPTowers)
	end

	return v2, not v
end

local function fastEquipConsumable(p: string)
	local localReplicator = getLocalReplicator() -- inferred equivalent call

	if not localReplicator then
		return
	end

	local equippedPVPConsumables = localReplicator.EquippedPVPConsumables
	local clone = tbl.clone(localReplicator.EquippedPVPConsumables)
	local v = tbl.find(localReplicator.EquippedPVPConsumables, p)

	if v then
		tbl.remove(clone, v)
	else
		tbl.insert(clone, p)

		while #clone > 4 do
			tbl.remove(clone, 1)
		end
	end

	localReplicator.Replicator:Set("EquippedPVPConsumables", clone)

	local v2, v3 = channel:InvokeServer(v and "Unequip" or "Equip", "Pvpconsumable", p)

	if not v2 then
		ViewController:notifyError(v3 or "failed to equip tower")
		localReplicator.Replicator:Set("EquippedPVPConsumables", equippedPVPConsumables)
	end

	return v2, not v
end

local function onUnequip(p: string, p2: string)
	local v, v2

	if p == "Towers" then
		v, v2 = fastEquipTower(p2)
	elseif p == "Consumables" then
		v, v2 = fastEquipConsumable(p2)
	else
		return
	end

	if not v then
		ViewController:notifyError(v2 or "failed to unequip tower")
	end
end

local function PVPIntermission(p)
	local v = usePlayerTeams()
	local v2 = v[Enum2.Team.Red] or {}
	local v3 = v[Enum2.Team.Blue] or {}

	local towerInventory = useCache("Inventory.Troops", {})
	local equippedTowers = usePlayerReplicatorValue(LocalPlayer, "EquippedPVPTowers", {})
	local equippedConsumables = usePlayerReplicatorValue(LocalPlayer, "EquippedPVPConsumables", {})
	local banning = p.banning

	local _ = useGameStateValue("Gamemode") == "PVP"
	local v4 = useGameStateValue("Ranked") == true
	local bannedTowers = useGameStateValue("BannedTowers", {})
	local bansPerPlayer = useGameStateValue("BansPerPlayer", {})
	local v5 = useAttribute(workspace, "PVPCountdownEnds", 0)
	local timer, v6 = useBinding(0)

	local v7 = useSound("Error")
	local v8 = useSound("Equip")
	local v9 = useSound("Unequip")

	local function closeView()
		ViewController:setView("Hotbar")
	end

	useEffect(function()
		local serverTimeNow = workspace:GetServerTimeNow()

		if not v5 or v5 <= serverTimeNow then
			return
		end

		local v10 = true

		local thread = task.spawn(function()
			while v10 and v5 > workspace:GetServerTimeNow() do
				v6(v5 - workspace:GetServerTimeNow())
				task.wait(0.5)
			end

			v10 = false
		end)

		return function()
			v10 = false

			if thread then
				task.cancel(thread)
			end
		end
	end, { v5 })

	local v10 = {
		Size = UDim2.fromScale(0.5, 0.7),
		Position = UDim2.fromScale(0.5, 0.55),
		AnchorPoint = Vector2.new(0.5, 0.5),
		redPlayers = tbl.map(v2, function(_, p2)
			return p2.UserId
		end),
		bluePlayers = tbl.map(v3, function(_, p2)
			return p2.UserId
		end),
		towerInventory = towerInventory,
		equippedTowers = equippedTowers,
		equippedConsumables = equippedConsumables,
		banningTowers = banning,
		bannedTowers = bannedTowers,
		bansPerPlayer = bansPerPlayer,
		consumableClicked = useCallback(function(p2)
			local v10, v11 = fastEquipConsumable(p2)

			if not v10 then
				v7()
			elseif v11 then
				v8()
			else
				v9()
			end
		end, { equippedConsumables }),
		towerClicked = useCallback(function(p2)
			if banning then
				if not tbl.find(bannedTowers, p2) then
					ViewController:prompt({
						Override = true,
						Subject = "Ban Tower",
						Description = `Are you sure you want to ban the "{p2}" Tower?`,
						Icon = "rbxassetid://108137113182163",
						Buttons = {
							{
								Text = "Confirm",
								Color = Color3.fromRGB(220, 52, 10),
								Clicked = function()
									ViewController:closePrompt()
									channel2:fireServer("BanTower", p2)
								end
							},
							{
								Text = "Cancel",
								Color = Color3.fromRGB(39, 39, 39),
								Clicked = function()
									ViewController:closePrompt()
								end
							}
						}
					})
					return
				end

				ViewController:notifyError("This tower is already banned!")
				v7()
			elseif tbl.find(bannedTowers, p2) then
				ViewController:notifyError("This tower is banned!")
				v7()
			else
				local v10, v11 = fastEquipTower(p2)

				if not v10 then
					v7()
				elseif v11 then
					v8()
				else
					v9()
				end
			end
		end, { equippedTowers, banning, bannedTowers }),
		hotbarClicked = onUnequip,
		leaveClicked = not banning and closeView
	}

	if not v4 then
		timer = nil
	end

	local v11 = {
		timer = timer,
		title = banning and "BAN YOUR TOWERS" or "EQUIP YOUR TOWERS!",
		color = 0,
		backgroundColor = 0
	}
	local color

	if banning then
		color = Color3.fromRGB(255, 92, 92)
	else
		color = Color3.fromRGB(255, 255, 255)
	end

	v11.color = color
	local backgroundColor

	if banning then
		backgroundColor = Color3.fromRGB(255, 255, 255)
	else
		backgroundColor = Color3.fromRGB(12, 12, 12)
	end

	v11.backgroundColor = backgroundColor
	return createElement(PVPTowerInventory, v10, {
		header = createElement(PVPTowerInventoryHeader, v11)
	})
end

return function()
	local banning = useGameStateValue("Banning")
	local v = useGameStateValue("EquippingPVPTowers")
	local v2 = useGameStateValue("GameMode", "")
	local v3 = useGameStateValue("Ranked")

	local v4 = useViewEnabled("Inventory") or banning
	local v5 = useViewEnabled("Banning")

	if v3 then
		if v and not banning then
			ViewController:setView("Inventory")
		elseif v5 or not banning then
			if not (v or v5) then
				ViewController:setView("Hotbar")
			end
		else
			ViewController:setView("Banning")
		end
	end

	if v2 == "PVP" and v4 then
		return createElement(PVPIntermission, { banning = banning })
	end

	return nil
end