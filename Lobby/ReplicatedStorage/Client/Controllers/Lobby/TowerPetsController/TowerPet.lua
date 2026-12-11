local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SharedTableRegistry = game:GetService("SharedTableRegistry")

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local channel = Network.Channel("Streaming")
local PlayerRegions = require(ReplicatedStorage.Shared.Modules.PlayerRegions)
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)

local LegIK = require(script.Parent.LegIK)
local PetModel = require(script.Parent.PetModel)

local spawnLocation = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
local CustomAnimations = script.Parent.CustomAnimations

local v = {}
local v2 = {}
local v3 = {}

local clone = script.Parent.RaycastThread:Clone()
clone.Parent = Players.LocalPlayer:WaitForChild("PlayerScripts")

local sharedTable = SharedTable.new()
SharedTableRegistry:SetSharedTable("TowerPetRaycast", sharedTable)

local position = spawnLocation and spawnLocation:GetPivot().Position or Vector3.new(0, 0, 0)

local v4 = spawnLocation and math.max(spawnLocation.Size.X, spawnLocation.Size.Z) * 1.2 or 0

local v5 = {
	{
		{ Side = "Left", Phase = "_left" },
		{ Side = "Right", Phase = "_right" }
	},
	{
		{ Side = "FrontLeft", Phase = "_left" },
		{ Side = "BackRight", Phase = "_left" },
		{ Side = "FrontRight", Phase = "_right" },
		{ Side = "BackLeft", Phase = "_right" }
	}
}

local TowerPet = {}
TowerPet.__index = TowerPet

local function lerp(up: number, p: number, p2: number) -- 1 equivalent call inferred from this helper
	return (1 - p2) * up + p2 * p
end

local function getRaycastCollider()
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local characters = { workspace.CurrentCamera }

	for _, v6 in Players:GetPlayers() do
		if v6.Character then
			table.insert(characters, v6.Character)
		end
	end

	raycastParams.FilterDescendantsInstances = characters
	raycastParams.RespectCanCollide = true
	raycastParams.CollisionGroup = "Player"

	return raycastParams
end

local function getAndRequestAsset(p: string, p2: string, value: string?)
	local v6 = value or "Default"

	if p == "tower" then
		channel:FireServer("SelectTower", p2, v6, true)
		return Asset("TroopsModel", p2, v6)
	end

	if p == "unit" then
		channel:InvokeServer("SelectUnit", p2, v6, true)
		return Asset("NewUnitsModel", p2, v6)
	end

	error(`Invalid asset type: {p}`)
end

local function getPetDataFromModel(tower: string, skin: string, instance, owner)
	local offset = nil
	local height = nil
	local animation = "Idle"

	local rigged = true
	local flying = false
	local connections = {}

	if tower == "Ace Pilot" then
		instance:WaitForChild("HumanoidRootPart", 3):Destroy()

		instance:FindFirstChild("FlightPos"):Destroy()

		instance.PrimaryPart = instance.Weapon.Main

		for _, child in instance.Upgrades:GetChildren() do
			if child.Name ~= "0" then
				child:Destroy()
			end
		end

		rigged = false
		flying = true
	elseif tower == "Pursuit" then
		local v6
		animation, v6 = PetModel.prepareAircraft(instance)

		if next(v6) then
			table.insert(connections, RunService.Stepped:Connect(function(_, dt: number)
				if not instance.Parent then
					return
				end

				if v6.TopRotor then
					v6.TopRotor.Transform *= CFrame.Angles(0, dt * 17.453292519943297, 0)
				end

				if v6.TailRotor then
					v6.TailRotor.Transform *= CFrame.Angles(0, dt * 17.453292519943297 * 1.5, 0)
				end
			end))
		end

		rigged = false
		flying = true
	elseif tower == "Time Dilator" then
		local primaryPart = instance.PrimaryPart
		local heightOffset = primaryPart and primaryPart:FindFirstChild("HeightOffset")

		if heightOffset and heightOffset:IsA("Attachment") then
			height = -heightOffset.Position.Y
		end
	elseif tower == "Tesla" then
		local npcRootPart = instance:FindFirstChild("NPCRootPart")
		assert(npcRootPart and npcRootPart:IsA("BasePart"), "Tesla pet requires an operator root")
		PetModel.keepBaseUpgrade(instance)
		PetModel.isolateAssembly(instance, npcRootPart)
	elseif tower == "Military Base" then
		instance:Destroy()
		local v6 = skin or "Default"

		channel:InvokeServer("SelectUnit", "Humvee 3", v6, true)
		instance = Asset("NewUnitsModel", "Humvee 3", v6):Clone()

		local particles = instance:FindFirstAncestor("Particles")

		if particles then
			particles:Destroy()
		end

		offset = instance.HumanoidRootPart.Node.Position or Vector3.new(0, -0.5, 0)
		animation = "Walk"
		rigged = false
	elseif tower == "Elf Camp" then
		instance:Destroy()
		local v6 = skin or "Default"

		channel:InvokeServer("SelectUnit", "Elf", v6, true)
		instance = Asset("NewUnitsModel", "Elf", v6):Clone()
		animation = "Walk"
	elseif tower == "Mercenary Base" then
		instance:Destroy()
		local v6 = skin or "Default"

		channel:InvokeServer("SelectUnit", "Rifleman", v6, true)
		instance = Asset("NewUnitsModel", "Rifleman", v6):Clone()

		offset = instance.HumanoidRootPart.Node.Position or Vector3.new(0, -0.5, 0)
		animation = "Walk"
	elseif tower == "Mecha Base" then
		instance:Destroy()
		local v6 = "Default"

		channel:InvokeServer("SelectUnit", "Mark1", v6, true)
		instance = Asset("NewUnitsModel", "Mark1", v6):Clone()
		animation = "Walk"
		offset = Vector3.new(0, 0.5, 0)
		rigged = false
	elseif tower == "EvolvedMechaBase" then
		instance:Destroy()
		local v6 = skin or "Default"

		channel:InvokeServer("SelectUnit", "EvolvedMech1", v6, true)
		instance = Asset("NewUnitsModel", "EvolvedMech1", v6):Clone()

		height = -instance.PrimaryPart.Node.Position.Y
		animation = "Walk"
		rigged = false
	elseif tower == "Commander" then
		local weapon = instance:FindFirstChild("Weapon")

		if weapon then
			local stool = weapon:FindFirstChild("Stool") or weapon:FindFirstChild("Stand")

			if stool then
				stool:Destroy()
			end
		end
	elseif tower == "DJ Booth" then
		if skin == "Neko" then
			local weapon = instance:WaitForChild("Weapon", 3)

			if weapon then
				weapon.Stage["Speaker Right"]:Destroy()
				weapon.Stage["Speaker Left"]:Destroy()

				local motor6D = Instance.new("Motor6D")
				motor6D.Parent = instance.HumanoidRootPart
				motor6D.Part0 = instance.HumanoidRootPart
				motor6D.Part1 = weapon.Stage.StageLVL0
				motor6D.C0 = CFrame.new(0, -1.043, 0.214)
				weapon.Stage.StageLVL0.Anchored = false
			end

			rigged = false
		elseif skin == "Ghost" then
			local weapon = instance:WaitForChild("Weapon", 3)

			if weapon then
				for _, child in ipairs(weapon:GetChildren()) do
					if child.Name ~= "Guitar" then
						child:Destroy()
					end
				end
			end

			rigged = false
		elseif skin == "Mako" then
			instance.Upgrades["0"].Booth.Lv0Stage.Anchored = false
			instance.Weapon:Destroy()
			rigged = false
		elseif skin ~= "Plushie" and skin ~= "Garage Band" then
			instance:WaitForChild("Weapon", 3):Destroy()
		end
	end

	return {
		Owner = owner,
		Angle = 0,
		Model = instance,
		Tower = tower,
		Skin = skin,
		Animation = animation,
		Offset = offset,
		Height = height,
		Rigged = rigged,
		Flying = flying,
		AnimationClass = nil,
		AnimationController = nil,
		Connections = connections
	}
end

local function playAnimation(object, childName: string)
	local animations = object.Model:FindFirstChild("Animations")
	local _0 = animations and animations:FindFirstChild(childName)

	if not (_0 and object.AnimationController) then
		return
	end

	if _0:IsA("Folder") then
		_0 = _0:FindFirstChild("0")
	end

	if not (_0 and _0:IsA("Animation")) then
		return nil
	end

	local track = object.AnimationController:LoadAnimation(_0)
	track:Play()
	object.Maid:Mark(function()
		track:Stop(0)
		track:Destroy()
	end)

	return track
end

local function updateTilt(state)
	local v6 = state._positionSpring.v

	local magnitude = v6.Magnitude

	if magnitude > 1 then
		local dot = state.Root.CFrame.RightVector:Dot(v6.Unit)
		state._tilting = true
		state._tiltSpring.t = math.clamp(
			dot * (magnitude / state.Speed) * state.MaxTiltAngle,
			-state.MaxTiltAngle,
			state.MaxTiltAngle
		)
	else
		state._tilting = false
		state._tiltSpring.t = 0
	end

	return CFrame.Angles(0, 0, -math.rad(state._tiltSpring.p))
end

local function trot(data, unit: Vector3)
	local upVector = data.Root.CFrame.UpVector
	local v6 = unit - upVector * unit:Dot(upVector)

	if v6.Magnitude < 0.001 then
		return
	end

	local unit2 = v6.Unit

	local v7 = math.clamp(data._positionSpring.v.Magnitude / data.Speed, 0, 1)

	for _, leg in data._legs do
		local v8 = data[leg.Phase]
		local footRest = leg.Solver:GetFootRest() or leg.Solver:GetHipCFrame().Position - upVector * data.Height
		leg.Solver:Reach(footRest + unit2 * (math.sin(v8) * 0.3 * v7) + upVector * (math.max(math.cos(v8), 0) * 0.25 * v7))
	end
end

local function updateIK(state, p: number)
	local v6 = state._positionSpring.v * 10
	local unit = v6.Unit
	local v7 = v6.Magnitude / state.Speed
	local v8 = v7 / state.Speed

	if v7 > 1 then
		state._walking = true

		state._right = (state._right + v8 * p * state.Speed) % 6.283185307179586
		state._left = (state._left + v8 * p * state.Speed) % 6.283185307179586
		state._up = (state._up + v8 * p * (state.Speed * 2)) % 6.283185307179586

		if state._quadruped then
			trot(state, unit)
		else
			for _, leg in state._legs do
				leg.Solver:Solve(leg.Solver:GetFootTarget(unit, state[leg.Phase], state.Height))
			end
		end
	else
		state._walking = false

		if not (state._quadruped and state._animation and state._animation.IsPlaying) then
			for _, leg in state._legs do
				leg.Solver:Reset(p)
			end
		end

		state._up = lerp(state._up, 0, p) -- inferred equivalent call
	end

	state._bob = state._quadruped and 0 or -math.sin(state._up) * (state.Height / 8)
end

local function update(state, p: number, p2)
	local v6 = state._ownerRoot.CFrame * CFrame.Angles(0, -1.5707963267948966 + state.Angle, 0) * CFrame.new(state.Offset)

	local positionSpring = state._positionSpring
	local v7

	if state.Showing then
		v7 = v6.Position
	else
		v7 = (state._ownerRoot.CFrame * CFrame.Angles(0, -1.5707963267948966 + state.Angle, 0)).Position
	end

	positionSpring.t = v7

	local p3 = state._positionSpring.p
	local vector3 = Vector3.new(p3.X, state._ownerRoot.Position.Y, p3.Z)

	SharedTable.update(sharedTable, state._guid, function(options)
		local selected = options or {}
		selected.startPosition = vector3
		selected.direction = Vector3.new(0, -30, 0)

		return selected
	end)

	local y = state._ownerRoot.Position.Y

	if not state._flying then
		if clone.Parent then
			clone:SendMessage("Raycast", "TowerPetRaycast", state._guid, p2)
		end

		y = sharedTable[state._guid].hitPosition and sharedTable[state._guid].hitPosition.Y
			or state._ownerRoot.Position.Y
	end

	state._rotation = state._rotation:Lerp(state._ownerRoot.CFrame.Rotation, p * 4)

	local vector3_2 = Vector3.new(state._positionSpring.p.X, y + state.Height, state._positionSpring.p.Z)
	local v8 = CFrame.new(vector3_2) * state._rotation
	local cframe = state._up and CFrame.new(0, state._bob, 0) or CFrame.identity
	local v9 = updateTilt(state)

	if state._legs and not state._flying then
		updateIK(state, p)
	end

	if state._flying then
		cframe = CFrame.new(0, math.sin(tick() * 2) * 0.5, 0)
	end

	if state._walkAnimation then
		local magnitude = state._positionSpring.v.Magnitude

		if magnitude > 1 then
			if state._animation and state._animation.IsPlaying then
				state._animation:Stop(0.15)
			end

			if not state._walkAnimation.IsPlaying then
				state._walkAnimation:Play(0.15)
			end

			state._walkAnimation:AdjustSpeed(magnitude / state.Speed)
		else
			if state._walkAnimation.IsPlaying then
				state._walkAnimation:Stop(0.15)
			end

			if state._animation and not state._animation.IsPlaying then
				state._animation:Play(0.15)
			end
		end
	elseif not state._rigged and not state._flying and state._animation then
		state._animation:AdjustSpeed(state._positionSpring.v.Magnitude / state.Speed)
	end

	return v8 * cframe * v9
end

function TowerPet.new(data)
	local owner = data.Owner
	local angle = data.Angle
	local model = data.Model

	local object = setmetatable({}, TowerPet)

	object.Maid = Maid.new()
	object.Owner = owner
	object.Player = Players:GetPlayerFromCharacter(owner)

	object._ownerRoot = owner:WaitForChild("HumanoidRootPart")

	if not workspace:FindFirstChild("Pets") then
		local pets = Instance.new("Folder")
		pets.Name = "Pets"
		pets.Parent = workspace
	end

	if not workspace.Pets:FindFirstChild(owner.Name) then
		local folder = Instance.new("Folder")
		folder.Name = owner.Name
		folder.Parent = workspace.Pets
	end

	object._guid = HttpService:GenerateGUID(false)

	if data.Connections then
		object.Connections = data.Connections

		for _, connection in data.Connections do
			object.Maid:Mark(connection)
		end
	end

	object.Skin = data.Skin
	object.Tower = data.Tower

	object.Model = model
	object.Root = object.Model.PrimaryPart or object.Model:WaitForChild("HumanoidRootPart")
	object.Model.PrimaryPart = object.Root
	object.Model:PivotTo(object._ownerRoot.CFrame)
	object.Model.Parent = workspace.Pets:FindFirstChild(owner.Name)

	object._anchoredParts = PetModel.prepareAnchors(object.Model, object.Root)
	object.AnimationController = data.AnimationController or object.Model:FindFirstChild("AnimationController")

	object.Speed = 14
	object.Height = data.Height or 1.35
	object.Showing = true

	object.Angle = angle
	object.Offset = Vector3.new(0, 0, 3.5)

	if data.Offset then
		object.Offset += data.Offset
	end

	object.MinTiltUnit = 0.2
	object.MaxTiltAngle = 40

	object._tilting = false
	object._walking = false

	object._rotation = CFrame.identity

	object._positionSpring = SpringClass.new(object._ownerRoot.Position, 1, object.Speed)
	object._tiltSpring = SpringClass.new(0, 1, object.Speed)

	object._bob = 0
	object._left = 0
	object._right = 3.141592653589793
	object._up = 0.7853981633974483

	object._rigged = data.Rigged ~= false

	if object._rigged then
		for _, v6 in v5 do
			local legs = {}

			for _, v7 in v6 do
				local solver = LegIK.new(object.Model, v7.Side, object.Height)

				if not solver then
					break
				end

				table.insert(legs, { Solver = solver, Phase = v7.Phase })
			end

			if #legs == #v6 then
				object._legs = legs
				object._quadruped = #legs == 4

				for _, v7 in legs do
					object.Maid:Mark(v7.Solver)
				end

				break
			end
		end
	end

	if object._quadruped then
		object.MaxTiltAngle = 0
	end

	object._flying = data.Flying == true

	if object.Root:FindFirstChild("GridPart") then
		object.Root.GridPart:Destroy()
	end

	for _, part in pairs(object.Model:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end

	if not v2[object.Player] then
		v2[object.Player] = {}
	end

	v2[object.Player][object] = true
	v[object] = true

	object.Maid:Mark(function()
		if object.Model then
			object.Model:Destroy()
			object.Model = nil
		end

		v[object] = nil
		v2[object.Player][object] = nil

		if not next(v2[object.Player]) then
			v2[object.Player] = nil
		end

		SharedTable.update(sharedTable, object._guid, function(): nil
			return nil
		end)
	end)

	if data.AnimationClass and data.AnimationController then
		data.AnimationController:LoadAnimation(data.AnimationClass):Play()
	end

	if data.Animation then
		object._animation = playAnimation(object, data.Animation)

		if object._animation and object._flying then
			object._animation.Looped = true
		end
	end

	if object._rigged and not object._legs and not object._flying and data.Animation == "Idle" then
		object._walkAnimation = playAnimation(object, "Walk")

		if object._walkAnimation then
			object._walkAnimation.Looped = true
			object._walkAnimation:Stop(0)
		end
	end

	if CustomAnimations:FindFirstChild(`{object.Tower}-Pet`) then
		local module = require(CustomAnimations:FindFirstChild(`{object.Tower}-Pet`))
		object._customAnimCleanUp = module(object.Model)
	end

	object:Hide()
	return object
end

function TowerPet.fromAsset(p, p2: string, value: string?)
	return Promise.new(function(callback, callback2, callback3)
		local flag = false
		local v6 = nil
		local v7 = nil
		callback3(function()
			flag = true

			if v7 then
				v7:Destroy()
				v7 = nil
			elseif v6 then
				v6:Destroy()
				v6 = nil
			end
		end)

		local v8 = p2
		local v9 = value or "Default"

		channel:FireServer("SelectTower", v8, v9, true)
		v6 = Asset("TroopsModel", v8, v9):Clone()

		if flag then
			v6:Destroy()
			return
		end

		local success, result = pcall(getPetDataFromModel, p2, value, v6, p)

		if success then
			v6 = result.Model

			if flag then
				v6:Destroy()
				return
			end

			v7 = TowerPet.new(result)

			if flag then
				v7:Destroy()
			else
				callback(v7)
			end
		else
			v6:Destroy()
			callback2(result)
		end
	end)
end

function TowerPet:Destroy()
	if self._customAnimCleanUp then
		self._customAnimCleanUp()
		self._customAnimCleanUp = nil
	end

	self.Maid:Sweep()
	setmetatable(self, nil)
end

function TowerPet:Show()
	if self.Showing then
		return
	end

	self.Showing = true

	if self.Model then
		self.Model.Parent = workspace.Pets:FindFirstChild(self.Owner.Name)
	end

	self._positionSpring.p = self._ownerRoot.Position
	self._positionSpring.v = Vector3.new()

	if CustomAnimations:FindFirstChild(`{self.Tower}-Pet`) then
		local module = require(CustomAnimations:FindFirstChild(`{self.Tower}-Pet`))
		self._customAnimCleanUp = module(self.Model)
	end

	self.Model:PivotTo(self._ownerRoot.CFrame)
end

function TowerPet:Hide()
	if not self.Showing then
		return
	end

	if self._customAnimCleanUp then
		self._customAnimCleanUp()
		self._customAnimCleanUp = nil
	end

	self.Showing = false

	if self.Model then
		if self.Showing or not self.Model then
			return
		end

		self.Model.Parent = nil
	end
end

task.spawn(function()
	local localPlayer = Players.LocalPlayer

	while task.wait(0.1) do
		local character = localPlayer.Character

		if not (character and character.Parent == workspace) then
			continue
		end

		local playersNearPlayer = PlayerRegions.findPlayersNearPlayer(localPlayer, 25, 15)

		table.insert(playersNearPlayer, localPlayer)
		local set = {}

		for i = 1, #playersNearPlayer do
			local v6 = playersNearPlayer[i]
			local primaryPart = v6 and v6.Character and v6.Character.PrimaryPart

			if not primaryPart or not v6 or not v2[v6] or (primaryPart.Position - position).Magnitude < v4 then
				continue
			end

			for k in v2[v6] do
				if not k.Showing and k.Show then
					k:Show()
				end

				set[k] = true
			end
		end

		for k in v3 do
			if set[k] or not k.Showing or not k.Hide then
				continue
			end

			k:Hide()
		end

		v3 = set
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if not workspace:FindFirstChild("Pets") then
		return
	end

	if workspace.Pets:FindFirstChild(player.Name) then
		workspace.Pets:FindFirstChild(player.Name):Destroy()
	end
end)

Scheduler.add("TowerPetsAnimator", RunService.Stepped, function(_, p)
	debug.profilebegin("TowerPetsStep")
	local v6 = nil
	local roots = {}
	local v7 = {}

	for k in v3 do
		if not k.Model then
			continue
		end

		v6 = v6 or getRaycastCollider()

		local v8 = update(k, p, v6)
		roots[#roots + 1] = k.Root
		v7[#v7 + 1] = v8
		PetModel.appendAnchors(k._anchoredParts, v8, roots, v7)
	end

	workspace:BulkMoveTo(roots, v7, Enum.BulkMoveMode.FireCFrameChanged)

	debug.profileend()
end)

return TowerPet