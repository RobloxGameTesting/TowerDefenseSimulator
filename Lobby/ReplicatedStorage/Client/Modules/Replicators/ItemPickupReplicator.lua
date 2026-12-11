local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("TweenService")

local ItemPickupReplicator = {}

local Game = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController.Modules.Game)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local ClientItemPickupData = require(ReplicatedStorage.Shared.Data.SharedData.ClientItemPickupData)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local InstancePool = require(ReplicatedStorage.Shared.Modules.InstancePool)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local ItemPickupStatsUIReplicator = require(ReplicatedStorage.Client.Modules.Replicators.ItemPickupStatsUIReplicator)
require(ReplicatedStorage.Client.Modules.Replicators.CashAwardStatsReplicator)

local LocalPlayer = Players.LocalPlayer

local ItemPickups = ReplicatedStorage.Assets.ItemPickups
local Models = ItemPickups.Models
local Sounds = ItemPickups.Sounds

local channel = Network.Channel("ItemPickup")

local v = {}
local v2 = {}
local v3 = {}
local v4 = 0

local v5 = {}
local random = Random.new()

local pickups = Instance.new("Model")
pickups.Name = "Pickups"
local parent

if Game:Get("Show Currency Drops") then
	parent = workspace
end

pickups.Parent = parent

local forcedPickups = Instance.new("Model")
forcedPickups.Name = "ForcedPickups"

for _, parent2 in { pickups, forcedPickups } do
	local highlight = Instance.new("Highlight")
	highlight.FillTransparency = 0.9
	highlight.FillColor = Color3.new(1, 1, 1)
	highlight.OutlineColor = Color3.new(1, 1, 1)
	highlight.OutlineTransparency = 0
	highlight.Parent = parent2
end

Game:On("Show Currency Drops", function(p)
	local parent2

	if p then
		parent2 = workspace
	end

	pickups.Parent = parent2
end)

local function makeSoundPool(sound) -- 1 equivalent call inferred from this helper
	local attachment = Instance.new("Attachment")

	local sound2 = sound:Clone()
	sound2.Name = "Sound"
	sound2.Parent = attachment

	return InstancePool.new(attachment, 10, workspace.Terrain)
end

for _, child in ipairs(Sounds:GetChildren()) do
	local v6 = {}
	v[child.Name] = v6

	for _, sound in ipairs(child:GetChildren()) do
		if sound:IsA("Sound") then
			v6[sound.Name] = { makeSoundPool(sound) }
		else
			local v7 = {}

			for _, child2 in ipairs(sound:GetChildren()) do
				local v8 = #v7 + 1
				v7[v8] = makeSoundPool(child2) -- inferred equivalent call
			end

			v6[sound.Name] = v7
		end
	end
end

local function playPooledSound(object, worldPosition: Vector3)
	local v6 = object:Get()
	v6.WorldPosition = worldPosition

	v6.Sound.PlaybackSpeed = random:NextNumber(0.8, 1.2)
	v6.Sound:Play()
	task.spawn(function()
		v6.Sound.Ended:Wait()
		object:Return(v6)
	end)
end

local class = {}

class.__index = class
function class.new(p: number, model, originPosition: Vector3, endPosition: Vector3, id: number, value: number?, options)
	local v6 = ClientItemPickupData[id]
	assert(v6, "Invalid pickup type: " .. tostring(id))
	local xzSpring = SpringClass.new(
		Vector3.new(originPosition.X, endPosition.Y, originPosition.Z),
		1,
		random:NextNumber(5, 7)
	)

	local ySpring = SpringClass.new(0, random:NextNumber(0.2, 0.5), random:NextNumber(10, 14))

	xzSpring.p = originPosition
	xzSpring.t = endPosition
	ySpring.t = 0
	ySpring.v = random:NextNumber(20, 60)

	local object = setmetatable({}, class)

	object.data = options or {}

	object._maid = Maid.new()
	object._data = v6
	object._id = id

	object.amount = value or 1
	object.model = model
	object.originPosition = originPosition
	object.endPosition = endPosition
	object.xzSpring = xzSpring
	object.ySpring = ySpring
	object.localTime = random:NextNumber(0, 6.283185307179586)

	object._maid:Mark(function()
		v2[object.model.Name]:Return(object.model)

		if v3[p] then
			v4 -= 1
		end

		v3[p] = nil
	end)

	v6.OnSpawn(object)

	return object
end

function class:Destroy()
	if self._maid then
		self._maid:Sweep()
		self._maid = nil
	end
end

function ItemPickupReplicator.SpawnPickup(p: number, vector3: Vector3?, p2, vector3_2: Vector3, p3: number, p4: number?, p5)
	local v6 = ClientItemPickupData[p3]
	assert(v6, "Invalid pickup type: " .. tostring(p3))

	if v4 >= 50 or p2 and not NPCReplicator.GetNPCFromFolder(p2) then
		return
	end

	local worldPosition = vector3 or NPCReplicator.GetNPCFromFolder(p2).Model.PrimaryPart.Position

	local v7 = v2[v6.ModelName]

	if not v7 then
		local child = Models:FindFirstChild(v6.ModelName)
		assert(child, "Invalid pickup model: " .. tostring(v6.ModelName))

		if v6.AlwaysShow and not forcedPickups.Parent then
			forcedPickups.Parent = workspace
		end

		local new = InstancePool.new

		local v8 = if v6.AlwaysShow then forcedPickups else pickups
		v7 = new(child, nil, v8)

		v2[v6.ModelName] = v7
	end

	local v8 = v7:Get()
	playPooledSound(
		v[v6.SoundName or v6.ModelName].Drop[random:NextInteger(1, #v[v6.SoundName or v6.ModelName].Drop)],
		worldPosition
	)

	v8:PivotTo(CFrame.new(worldPosition))
	v3[p] = class.new(p, v8, worldPosition, vector3_2, p3, p4, p5)
	v4 += 1
end

Scheduler.add("ItemPickupReplicator", RunService.Heartbeat, function(p)
	for _, v6 in v3 do
		v6.localTime += p * GameState.State.TimeScale

		local vector3 = Vector3.new(0, (math.sin(v6.localTime * 0.3) + 1) * 0.5, 0)
		v6.model:PivotTo(CFrame.new(v6.xzSpring.p + Vector3.new(0, math.abs(v6.ySpring.p) + (v6._data.Height or 0), 0) + vector3) * CFrame.Angles(0, v6.localTime * 0.3, 0))
	end

	local position = Players.LocalPlayer.Character
		and Players.LocalPlayer.Character.PrimaryPart
		and Players.LocalPlayer.Character.PrimaryPart.Position

	if position == nil then
		return
	end

	for _, v6 in v5 do
		v6.localTime += p
		v6.otherPickup.xzSpring.t = position

		local p2 = v6.otherPickup.xzSpring.p

		local vector3 = Vector3.new(0, (math.sin(v6.localTime * 0.3) + 1) * 0.5, 0)
		v6.model:PivotTo(CFrame.new(p2 + vector3) * CFrame.Angles(0, v6.localTime * 0.3, 0))

		if not ((p2 - position).Magnitude < 5) then
			continue
		end

		local otherPickup = v6.otherPickup
		otherPickup._data.OnPickup(otherPickup)
		ItemPickupStatsUIReplicator.IncrementCounter(otherPickup._id, otherPickup.amount or 1)
		EffectsController.Cash(otherPickup.model.Position, position, otherPickup.model)

		otherPickup:Destroy()
	end
end)

channel:On("Spawn", function(p, p2, p3, p4, p5, p6, p7)
	ItemPickupReplicator.SpawnPickup(p, p2, p3, p4, p5, p6, p7)
end)

channel:On("Pickup", function(p, _)
	local otherPickup = v3[p]

	if not (LocalPlayer.Character and LocalPlayer.Character.PrimaryPart and LocalPlayer.Character.PrimaryPart.Position) then
		local _endPosition = otherPickup.endPosition
	end

	if otherPickup then
		local position = otherPickup.model.Position
		playPooledSound(
			v[otherPickup._data.SoundName or otherPickup._data.ModelName].Collect[random:NextInteger(
				1,
				#v[otherPickup._data.SoundName or otherPickup._data.ModelName].Collect
			)],
			position
		)

		local v6 = {
			localTime = otherPickup.localTime,
			model = otherPickup.model,
			otherPickup = otherPickup
		}

		otherPickup.xzSpring.s = 13
		otherPickup.xzSpring.p = otherPickup.xzSpring.p + Vector3.new(0, math.abs(otherPickup.ySpring.p), 0)
		otherPickup.xzSpring.v += Vector3.new(0, 5, 0)

		v3[p] = nil
		v4 -= 1
		v5[p] = v6

		otherPickup._maid:Mark(function()
			v5[p] = nil
		end)
	end
end)

channel:On("Despawn", function(p)
	local v6 = v3[p]

	if v6 then
		v6:Destroy()
	end
end)

return ItemPickupReplicator