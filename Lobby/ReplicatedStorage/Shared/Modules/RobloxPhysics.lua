local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(script.Parent.Signal)

local v = {
	"Trash",
	"Towers",
	"Units",
	"ClientUnits",
	"Enemies",
	"Pets",
	"Consumables",
	"Replicate",
	"Boundaries",
	"NPCs"
}

local function compactInstances(items) -- 2 equivalent calls inferred from this helper
	local result = {}

	for _, item in pairs(items) do
		table.insert(result, item)
	end

	return result
end

local function RobloxPhysics(data)
	local v2 = {}

	v2.startPosition = data.startPosition
	v2.Position = data.startPosition
	v2.velocity = data.velocity
	v2.gravity = data.gravity
	v2.object = data.object:Clone()
	v2.object.Name = data.UID
	v2.onHit = data.onHit or function() end
	v2.ID = data.UID
	v2.object.Anchored = false
	v2._maid = Maid.new()
	v2.events = { onDestroy = Signal.new() }

	for _, event in pairs(v2.events) do
		v2._maid:Mark(event)
	end

	local attachment = Instance.new("Attachment")
	attachment.Parent = v2.object

	if v2.gravity then
		local vectorForce = Instance.new("VectorForce")
		vectorForce.Attachment0 = attachment
		vectorForce.RelativeTo = Enum.ActuatorRelativeTo.World

		vectorForce.Force = Vector3.new(0, workspace.Gravity, 0) * v2.object.AssemblyMass - v2.gravity * v2.object.AssemblyMass
		vectorForce.Parent = v2.object
	end

	if data.noRotation then
		local alignOrientation = Instance.new("AlignOrientation")
		alignOrientation.MaxTorque = 1e999
		alignOrientation.Attachment0 = attachment
		alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		alignOrientation.Parent = v2.object
	end

	function v2.Bounce(p, p2)
		local hitData = p.hitData

		if hitData then
			local velocity = (p.object.Velocity - 2 * p.object.Velocity:Dot(hitData.Normal) * hitData.Normal) * p2.bounceFactor
			p.object.Velocity = velocity
		end
	end

	function v2:Initialize()
		self.object.Position = self.startPosition
		self.object.Velocity = self.velocity
		self.object.Parent = workspace.CurrentCamera
		self._lastUpdate = tick()
		self._start = workspace:GetServerTimeNow()

		self.Position = self.object.Position

		local raycastParams = RaycastParams.new()
		raycastParams.CollisionGroup = "Projectile"

		if data.blackList then
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.RespectCanCollide = true

			raycastParams.IgnoreWater = true
			raycastParams.FilterDescendantsInstances = compactInstances(data.blackList) -- inferred equivalent call
		else
			raycastParams.FilterType = Enum.RaycastFilterType.Include
			raycastParams.FilterDescendantsInstances = compactInstances(data.whiteList or {}) -- inferred equivalent call
		end

		self.params = raycastParams

		local lastPosition = self.startPosition
		self.lastPosition = lastPosition
		self.elapsed = 0

		self._maid:Mark(RunService.Stepped:Connect(function(_, dt)
			debug.profilebegin("RobloxPhysics:Stepped")
			self.elapsed += dt

			local position = self.object.Position
			local v3 = position - lastPosition

			if v3 ~= v3 then
				debug.profileend()
				return
			end

			self.Position = position

			local spherecast = workspace:Spherecast(lastPosition, self.object.Size.X / 1.2, v3, raycastParams)

			if spherecast then
				self.Position = spherecast.Position

				self.hitData = spherecast
				self.onHit(self, spherecast.Instance)
			end

			if data.lifeTime and workspace:GetServerTimeNow() - self._start >= data.lifeTime then
				if self.onDestroy then
					self.onDestroy()
				end

				self:Destroy()
			else
				if data.onStep then
					data.onStep(self, dt)
				end

				lastPosition = position
				self.lastPosition = lastPosition
			end

			debug.profileend()
		end))
	end

	function v2:Destroy()
		self.events.onDestroy:Fire()
		self._maid:Destroy()
		self.object:Destroy()

		if data.onDestroy then
			data.onDestroy()
		end
	end

	return v2
end

return {
	new = RobloxPhysics,
	getExcludedInstances = function()
		local excludedInstances = {}

		if workspace.CurrentCamera then
			table.insert(excludedInstances, workspace.CurrentCamera)
		end

		for _, v2 in Players:GetPlayers() do
			if v2.Character then
				table.insert(excludedInstances, v2.Character)
			end
		end

		for _, v2 in CollectionService:GetTagged("EmoteCharacterClone") do
			table.insert(excludedInstances, v2)
		end

		for _, childName in v do
			local child = workspace:FindFirstChild(childName)

			if child then
				table.insert(excludedInstances, child)
			end
		end

		return excludedInstances
	end
}