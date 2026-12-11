local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Octree = require(ReplicatedStorage.Shared.Modules.Octree)

local v = {}
local v2 = {}
local flag = false

local v3 = Octree.new()

v3._maxRegionSize = { 32, 0, 32 }

local PlayerRegions = {}
PlayerRegions.UPDATE_FREQUENCY = 0.1

function PlayerRegions.findPlayersNearPosition(vector3: Vector3, p: number, p2: number?)
	return (v3:RadiusSearch(Vector3.new(vector3.X, 0, vector3.Z), p, p2))
end

function PlayerRegions.findPlayersNearModel(instance, p: number, p2: number?)
	return not instance.PrimaryPart and {}
		or PlayerRegions.findPlayersNearPosition(instance.PrimaryPart.Position, p, p2)
end

function PlayerRegions.findPlayersNearPlayer(player, p: number, p2: number?)
	if not player.Character then
		return {}
	end

	local result = {}

	for _, v4 in PlayerRegions.findPlayersNearModel(player.Character, p, p2) do
		if v4 ~= player then
			table.insert(result, v4)
		end
	end

	return result
end

function PlayerRegions.findPlayersOnScreen(p: number, p2: number)
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return {}
	end

	local playersNearPosition = PlayerRegions.findPlayersNearPosition(currentCamera.CFrame.Position, p, p2)

	local viewportSize = currentCamera.ViewportSize
	local result = {}

	for _, v4 in playersNearPosition do
		local character = v4.Character

		if not character then
			continue
		end

		local worldToViewportPoint = currentCamera:WorldToViewportPoint(character:GetPivot().Position)

		if not (worldToViewportPoint.X >= 0 and worldToViewportPoint.X <= viewportSize.X and worldToViewportPoint.Y >= 0 and worldToViewportPoint.Y <= viewportSize.Y) then
			continue
		end

		if not (worldToViewportPoint.Z >= 0) then
			continue
		end

		table.insert(result, v4)
	end

	return result
end

function PlayerRegions.init()
	if flag then
		return
	end

	flag = true

	Players.PlayerRemoving:Connect(function(player)
		if v[player] then
			v[player]:Destroy()
			v[player] = nil
		end

		v2[player] = nil
	end)
end

task.spawn(function()
	while true do
		for _, v4 in Players:GetPlayers() do
			if not v4.Character then
				continue
			end

			local position = v4.Character:GetPivot().Position

			if v2[v4] == position then
				continue
			end

			v2[v4] = position

			local v5 = v[v4]

			if v5 then
				v5:SetPosition(position)
			else
				v[v4] = v3:CreateNode(Vector3.new(position.X, 0, position.Z), v4)
			end
		end

		task.wait(PlayerRegions.UPDATE_FREQUENCY)
	end
end)

task.spawn(PlayerRegions.init)

return PlayerRegions