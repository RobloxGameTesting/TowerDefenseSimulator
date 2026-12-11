local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local Game = SettingsController.Game

local TowerPet = require(script.TowerPet)
local TowerPetsController = {}

local v = {}
local v2 = {}

local v3 = {}
local v4 = Game:Get("Show Tower Pets")
local v5 = FFlagController.get("tower_pets.enabled", false)
local v6 = false
local v7 = true
local v8 = {}

local v9 = {
	Mortar = true,
	Sniper = true,
	Turret = true,
	Ranger = true,
	Farm = true,
	["Pulse Trooper"] = true,
	["Spotlight Tech"] = true,
	["Star Cannon"] = true
}

local function removePets(p)
	for k, v10 in v8 do
		if not (not p or v10.Character == p) then
			continue
		end

		v8[k] = nil

		if v10.Promise then
			v10.Promise:cancel()
		end
	end

	if p then
		local v10 = v2[p]

		if not v10 then
			return
		end

		for _, v11 in v10 do
			v11:Destroy()
		end

		table.clear(v10)

		v2[p] = nil
	else
		for _, list in v2 do
			for _, item in list do
				item:Destroy()
			end

			table.clear(list)
		end

		table.clear(v2)
	end
end

local function renderPets(player, instance)
	local v10 = v8[player]

	if v10 and v10.Promise then
		v10.Promise:cancel()
	end

	if v6 and v4 and v3[player] and v7 then
		local v11 = { Character = instance }
		v8[player] = v11
		local promise = Promise.new(function(callback, callback2, callback3)
			local flag = false
			local v12 = nil

			callback3(function()
				flag = true

				if v12 then
					v12:cancel()
				end
			end)

			local v13 = v[player]

			if not v13 then
				callback()
				return
			end

			if not instance:WaitForChild("HumanoidRootPart", 3) then
				callback2("Character does not have a HumanoidRootPart")
				return
			end

			if flag or player.Character ~= instance or player.Parent ~= Players then
				callback()
				return
			end

			local v14 = v2[instance] or {}
			v2[instance] = v14

			for k, v15 in v14 do
				local v16 = v13[k]

				if not (not v16 or v16.Tower ~= v15.Tower or v16.Skin ~= v15.Skin) then
					continue
				end

				v15:Destroy()
				v14[k] = nil
			end

			for k, v15 in v13 do
				if v14[k] then
					v14[k].Angle = (k - 0.5) / #v13 * 3.141592653589793
				else
					v12 = TowerPet.fromAsset(instance, v15.Tower, v15.Skin)
					local v16, v17 = v12:await()
					v12 = nil

					if flag then
						if v16 then
							v17:Destroy()
						end

						return
					elseif v16 then
						v17.Angle = (k - 0.5) / #v13 * 3.141592653589793
						v14[k] = v17
					else
						warn(`Error: {v17}`)
					end
				end
			end

			callback()
		end)

		v11.Promise = promise

		promise:catch(function(p)
			warn(`Error rendering tower pets: {p}`)
		end):finally(function()
			if v8[player] == v11 then
				v8[player] = nil
			end
		end)

		return promise
	end

	if instance then
		removePets(instance)
	end

	return Promise.resolve()
end

function TowerPetsController.IsBlacklisted(p: string): boolean
	return v9[p] == true
end

function TowerPetsController.AddPet(player, tower: string, skin: string): boolean
	if TowerPetsController.IsBlacklisted(tower) then
		return false
	end

	local v10 = v[player]

	if not v10 then
		v10 = {}
		v[player] = v10
	end

	local flag = false

	for _, v11 in v10 do
		if v11.Tower == tower and v11.Skin == skin then
			flag = true
			break
		end
	end

	if flag then
		return false
	end

	table.insert(v[player], { Tower = tower, Skin = skin })

	if player.Character then
		renderPets(player, player.Character)
	end

	return true
end

function TowerPetsController.RemovePet(player, p: string, p2: string)
	if not v[player] then
		return
	end

	local v10 = false

	for i = #v[player], 1, -1 do
		local v11 = v[player][i]

		if not (v11.Tower == p and v11.Skin == p2) then
			continue
		end

		table.remove(v[player], i)
		v10 = true
	end

	if v10 and player.Character then
		renderPets(player, player.Character)
	end

	return v10
end

local function refreshPets()
	if not (v6 and v4 and v7) then
		removePets()

		return
	end

	for _, v10 in Players:GetPlayers() do
		if v10.Character then
			renderPets(v10, v10.Character)
		end
	end
end

function TowerPetsController.SetEnabled(flag: boolean)
	v7 = flag
	refreshPets()
end

function TowerPetsController.ClearPets(player)
	if not v[player] then
		return
	end

	v[player] = {}

	if player.Character then
		renderPets(player, player.Character)
	end
end

function TowerPetsController.init()
	local v10, v11 = PlayerReplicator.GetLocalPlayer():await()

	if not v10 then
		warn(`Error occured while initializing: failed to get local player\n{tostring(v11)}`)

		return
	end

	FFlagController.Updated:Connect(function()
		local v12 = v5()

		if v6 ~= v12 then
			v6 = v12
			refreshPets()
		end
	end)
	v6 = v5()

	Game:On("Show Tower Pets", function(p)
		if v4 == p then
			return
		end

		v4 = p

		refreshPets()
	end)
	v4 = Game:Get("Show Tower Pets")

	local function onCharacterAdded(player, character) -- 2 equivalent calls inferred from this helper
		if v[player] then
			renderPets(player, character)
		end

		character.Destroying:Once(function()
			removePets(character)
		end)
	end

	local function onPlayerAdded(player)
		player.CharacterRemoving:Connect(removePets)
		player.CharacterAdded:Connect(function(character)
			onCharacterAdded(player, character) -- inferred equivalent call
		end)

		if player.Character then
			onCharacterAdded(player, player.Character) -- inferred equivalent call
		end

		local function updatePets(pets)
			if type(pets) ~= "table" then
				return
			end

			local clone = table.clone(pets)

			for i = #clone, 1, -1 do
				local v12 = clone[i]

				if TowerPetsController.IsBlacklisted(v12.Tower) then
					table.remove(clone, i)
				end
			end

			v[player] = clone

			if player.Character then
				renderPets(player, player.Character)
			end
		end

		PlayerReplicator.WaitForPlayer(player):andThen(function(p)
			v3[player] = p.Replicator:Get("EquipTowerPets") ~= false

			p.Replicator:GetStateChangedSignal("EquipTowerPets"):Connect(function(p2)
				v3[player] = p2

				if player.Character then
					renderPets(player, player.Character)
				end
			end)

			p.Replicator:GetStateChangedSignal("Pets"):Connect(updatePets)
			updatePets(p.Replicator:Get("Pets") or {})
		end):timeout(10)
	end

	for _, v12 in Players:GetPlayers() do
		task.spawn(onPlayerAdded, v12)
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(function(player)
		local v12 = v8[player]

		if v12 then
			removePets(v12.Character)
		end

		if player.Character then
			removePets(player.Character)
		end

		v[player] = nil
		v3[player] = nil
	end)
end

task.spawn(TowerPetsController.init)

return TowerPetsController