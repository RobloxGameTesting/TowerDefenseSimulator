local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({})
local signal2, v2 = Charm.signal({})
local signal3, v3 = Charm.signal({})

local function addUnique(callback, callback2, p) -- 4 equivalent calls inferred from this helper
	local v4 = callback()

	if table.find(v4, p) then
		return
	end

	local clone = table.clone(v4)
	table.insert(clone, p)
	callback2(clone)
end

local function removePlayer(callback, callback2, p)
	local v4 = callback()
	local index = table.find(v4, p)

	if not index then
		return
	end

	local clone = table.clone(v4)
	table.remove(clone, index)
	callback2(clone)
end

local function getCore(p: string) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return StarterGui:GetCore(p)
	end)
	return if success then result else nil
end

local function connectCoreEvent(p: string, onEvent) -- 2 equivalent calls inferred from this helper
	local core = getCore(p) -- inferred equivalent call
	pcall(function()
		core.Event:Connect(onEvent)
	end)
end

local function getBlockedUserIds()
	if LocalPlayer.UserId <= 0 then
		return nil
	end

	local core = getCore("GetBlockedUserIds") -- inferred equivalent call
	return if typeof(core) == "table" then core else nil
end

local function syncBlockedPlayers()
	local result

	if not (LocalPlayer.UserId <= 0) then
		local v4
		v4 = "GetBlockedUserIds"
		local success
		success, result = pcall(function()
			return StarterGui:GetCore(v4)
		end)

		if not success then
			result = nil
		end

		if typeof(result) ~= "table" then
			result = nil
		end
	end

	if not result then
		return
	end

	local v4 = {}

	for _, v5 in Players:GetPlayers() do
		if v5 ~= LocalPlayer and table.find(result, v5.UserId) then
			table.insert(v4, v5)
		end
	end

	v3(v4)
end

local function fn(p)
	addUnique(signal3, v3, p) -- inferred equivalent call
end

connectCoreEvent("PlayerBlockedEvent", fn) -- inferred equivalent call

local function fn2(p)
	removePlayer(signal3, v3, p)
end

connectCoreEvent("PlayerUnblockedEvent", fn2) -- inferred equivalent call
pcall(function()
	StarterGui:GetCore("PlayerFriendedEvent").Event:Connect(function(p)
		addUnique(signal, v, p) -- inferred equivalent call
	end)

	StarterGui:GetCore("PlayerUnfriendedEvent").Event:Connect(function(p)
		removePlayer(signal, v, p)
	end)
end)

local function addPlayer(object)
	addUnique(signal2, v2, object) -- inferred equivalent call
	pcall(function()
		if object ~= LocalPlayer and object:IsFriendsWith(LocalPlayer.UserId) then
			addUnique(signal, v, object) -- inferred equivalent call
		end
	end)

	syncBlockedPlayers()
end

for _, v4 in Players:GetPlayers() do
	task.spawn(addPlayer, v4)
end

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(function(player)
	removePlayer(signal2, v2, player)
	removePlayer(signal, v, player)
	removePlayer(signal3, v3, player)
end)

return { getPlayers = signal2, getFriends = signal, getBlocked = signal3 }