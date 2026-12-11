local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local SharedUniversalFunctions = require(ReplicatedStorage.Shared.Modules.SharedUniversalFunctions)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)

local function pointToY(vector3: Vector3, p: number)
	return (vector3.Unit * Vector3.new(1, 0, 1) + Vector3.new(0, p, 0)).Unit
end

local function pointDown(vector3: Vector3)
	return (vector3.Unit * Vector3.new(1, 0, 1) + Vector3.new(0, -0.5, 0)).Unit
end

local function pointUp(vector3: Vector3)
	return (vector3.Unit * Vector3.new(1, 0, 1) + Vector3.new(0, -0.1, 0)).Unit
end

local function getMapCenter() -- 1 equivalent call inferred from this helper
	local ground = workspace:WaitForChild("Map").Ground
	return SharedUniversalFunctions.getBoundingBox(ground, nil, true).Position
end

local function SpotLight(p, stats, replicator)
	local v = {}

	local total = 0
	local total2 = 0

	v.maid = Maid.new()

	v.main = p.Main
	v.Replicator = replicator
	v.Interactable = stats.ReplicationData.Interactable
	v.Owner = nil
	v.Position = Vector3.new(0, 0, 0)
	v.Stats = stats
	v.Targets = {}
	p.Parent = workspace

	local part = Instance.new("Part")
	part.Size = Vector3.new(2, 2, 2)
	part.Color = Color3.new(1, 0, 0)
	part.Position = v.main.Position
	part.CanCollide = false
	part.CanQuery = false
	part.Anchored = true
	part.Parent = workspace
	part.Transparency = 1

	Create("ObjectValue", { Name = "SpotLightBlock", Value = p, Parent = part })

	task.spawn(function()
		v.originTarget = (CFrame.lookAt(v.main.Position, getMapCenter()).LookVector.Unit * Vector3.new(1, 0, 1) + Vector3.new(0, -0.5, 0)).Unit -- inferred equivalent call
		v.Target = v.originTarget
		v.Replicator:Set("Target", v.Target)
	end)

	function v.Destroy(p2)
		p2.maid:Sweep()
	end

	function v.ResetState(p2)
		p2.Replicator:Set("Interactable", stats.ReplicationData.Interactable)
		p2.Replicator:Set("Target", v.originTarget)
	end

	function v.TurnOn(p2)
		p2.Replicator:Set("Interactable", true)
	end

	function v.TurnOff(p2)
		p2.Replicator:Set("Interactable", false)
	end

	function v:Initialize()
		self.Replicator:Hook(self)

		self.maid:Mark(self.Replicator:GetStateChangedSignal("Interactable"):Connect(function(flag: boolean)
			if flag then
				self.Target = (self.Target.Unit * Vector3.new(1, 0, 1) + Vector3.new(0, -0.1, 0)).Unit
				self.Position = self:GetTargetPosition()
			else
				self.Owner = nil
				self.Target = (self.Target.Unit * Vector3.new(1, 0, 1) + Vector3.new(0, -0.5, 0)).Unit
				self.Targets = {}
				self.Replicator:Set("Owner", self.Owner)
			end

			self.Replicator:Set("Target", self.Target)
		end))

		self.maid:Mark(Players.PlayerRemoving:Connect(function(player)
			if self.Owner == player.UserId then
				self.Owner = nil
				self.Replicator:Set("Owner", nil)
			end
		end))

		self.Executables = {
			RequestOwner = function(p2)
				if self.Owner or not self.Interactable then
					return
				end

				self.Owner = p2.UserId
				self.Replicator:Set("Owner", p2.UserId)
			end,
			ReleaseOwner = function(p2)
				if self.Owner ~= p2.UserId then
					return
				end

				self.Owner = nil
				self.Replicator:Set("Owner", nil)
			end,
			Replicate = function(p2, vector3: Vector3, vector3_2: Vector3)
				if
					typeof(vector3) ~= "Vector3"
					or vector3.Magnitude == 0
					or (typeof(vector3_2) ~= "Vector3" or vector3_2.Magnitude == 0)
				then
					return
				end

				if not self.Interactable or self.Owner ~= p2.UserId then
					return
				end

				local unit = vector3.Unit

				if unit ~= unit then
					return
				end

				local v2 = vector3_2 - self.main.Position
				local v3 = math.min(v2.Magnitude, stats.MaxLength)
				local unit2 = v2.Unit

				if unit2 ~= unit2 then
					return
				end

				local position = self.main.Position + unit2 * v3

				self.Target = unit
				self.Position = position
				self:ReplicateActionUnreliableExcept(p2, "UpdateTarget", unit, position)
			end
		}
	end

	function v:GetTargetPosition()
		local children = {}

		for _, child in workspace:FindFirstChild("Map"):GetChildren() do
			if child.Name ~= "Cliff" then
				table.insert(children, child)
			end
		end

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = children

		local position = p.Main.Position
		local v2 = self.Target * stats.MaxLength

		local raycastResult = workspace:Raycast(position, v2, raycastParams)

		if raycastResult then
			return raycastResult.Position
		end

		return position + v2
	end

	function v:Step(p2)
		total += p2
		total2 += p2

		if total >= 0.5 then
			total = 0
			self.Replicator:Set("Target", self.Target)
		end

		if total2 < 0.1 then
			return
		end

		total2 = 0

		if self.Interactable then
			part.Position = self.Position

			local targets = TeamOctrees.getTargets(Enum2.Team.Player, self.Position, stats.Radius)
			local targetSet = {}

			for _, target in targets do
				if target.Type ~= "Enemies" then
					continue
				end

				if not self.Targets[target] then
					self.Targets[target] = true
				end

				targetSet[target] = true
			end

			for k in self.Targets do
				if not targetSet[k] then
					self.Targets[k] = nil
				end
			end
		elseif next(self.Targets) then
			self.Targets = {}
		end
	end

	return v
end

return { new = SpotLight }