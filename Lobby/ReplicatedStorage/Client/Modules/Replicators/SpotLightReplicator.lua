local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local v = {}
local SpotLightReplicator = {}
SpotLightReplicator.__index = SpotLightReplicator
function SpotLightReplicator.__tostring(_): string
	return "SpotLight"
end

local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)
local channel = Network.Channel("SpotLight")

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include

function SpotLightReplicator.new(model)
	if v[model] then
		return v[model]
	end

	local object = setmetatable({}, SpotLightReplicator)

	object.Model = model
	object.Maid = Maid.new()

	object.Replicate = object.Model:WaitForChild("Replicate")
	object.Interaction = object.Model:WaitForChild("Interact"):WaitForChild("Prompt")

	object.Light = object.Model:WaitForChild("Light")
	object.MainLight = object.Light:WaitForChild("MainPart")
	object.EndLight = object.MainLight:WaitForChild("A1")

	local task = object.Model:WaitForChild("Root"):WaitForChild("Counter"):WaitForChild("Task")
	object.Progress = task:WaitForChild("Progress")
	object.ProgressText = task:WaitForChild("TextLabel")

	object.Owner = object.Model:WaitForChild("Owner").Value
	object.Model.Owner.Changed:Connect(function(owner)
		object.Owner = owner
		object.Interaction.Enabled = owner == nil
	end)

	object.Power = object.Model:WaitForChild("Power").Value
	object.Model.Power.Changed:Connect(function(power: number)
		object.Power = power
		object:Toggle(object.Power > 0)
	end)

	object.MaxPower = object.Model.Power:GetAttribute("Max") or 0
	object.Model.Power:GetAttributeChangedSignal("Max"):Connect(function()
		object.MaxPower = object.Model.Power:GetAttribute("Max") or 0
	end)

	object:Toggle(object.Power > 0)
	object.Interaction.Triggered:Connect(function(player)
		if player == LocalPlayer then
			object:Refill()
		end
	end)

	if v[object.Model] then
		error("Error: SpotLight entity hs already been made!")
	end

	v[object.Model] = object

	object.Maid:Mark(function()
		v[object.Model] = nil
	end)

	return object
end

function SpotLightReplicator:Destroy()
	if self.Maid then
		self.Destroyed = true
		self.Maid:Sweep()
		self.Maid = nil
	end
end

function SpotLightReplicator.getEntityFromModel(p)
	return v[p]
end

function SpotLightReplicator:ToggleSparks(flag: boolean)
	if self.LastSparksEnabled == flag then
		return
	end

	self.LastSparksEnabled = flag

	for _, child in self.EndLight:GetChildren() do
		child.Enabled = flag
	end
end

function SpotLightReplicator:Toggle(flag: boolean)
	if self.LastEnabled == flag then
		return
	end

	self.LastEnabled = flag

	for _, descendant in self.Model:GetDescendants() do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("SpotLight") then
			descendant.Enabled = flag
		end

		if descendant:IsA("Beam") then
			descendant.FaceCamera = true
		end
	end

	local neon = self.Light:WaitForChild("Neon")
	neon.Color = flag and Color3.fromRGB(255, 255, 127) or Color3.fromRGB()

	self.Interaction.Enabled = not flag

	if not flag then
		self:ToggleSparks(false)
	end
end

function SpotLightReplicator:Refill()
	if self.Owner ~= nil then
		return
	end

	channel:FireServer("Refill", self.Model)
end

function SpotLightReplicator:Step(p: number)
	if self.Destroyed then
		return
	end

	local replicate = self.Replicate
	local mainLight = self.MainLight

	if self.Owner == LocalPlayer then
		local rotation = CFrame.lookAt(mainLight.Position, mouse.Hit.Position).Rotation

		local cframe = replicate.CFrame
		local v2 = CFrame.new(replicate.Position) * rotation

		self.Replicate.CFrame = cframe:Lerp(v2, p * 60 * 0.2)
	end

	local v2 = math.round(math.clamp(self.Power / self.MaxPower, 0, 1) * 100) / 100
	local v3 = math.clamp(v2, 0, 1) - 0.5

	self.Progress.UIGradient.Offset = Vector2.new(v3, 0)
	self.ProgressText.Text = `BATTERY LEFT ({math.round(v2 * 100)}%)`

	local rotation = self.Replicate.CFrame.Rotation
	local cframe = CFrame.new(mainLight.Position) * rotation * CFrame.Angles(0, -1.5707963267948966, -1.5707963267948966)

	mainLight.CFrame = cframe

	if not (self.Power > 0) then
		return
	end

	if not self._cachedFilter or self._cachedFilter[1] == nil or self._cachedFilter[2] == nil then
		self._cachedFilter = { workspace:FindFirstChild("Map"), workspace:FindFirstChild("Ground") }
	end

	raycastParams.FilterDescendantsInstances = self._cachedFilter

	local raycastResult = workspace:Raycast(cframe.Position, rotation.LookVector * 100, raycastParams)

	local normal = raycastResult and raycastResult.Normal or Vector3.new(0, 1, 0)
	local magnitude = raycastResult and (cframe.Position - raycastResult.Position).Magnitude or 100
	local position = (cframe * CFrame.new(0, -magnitude, 0)).Position

	self.EndLight.WorldCFrame = CFrame.new(position) * CFrame.lookAt(Vector3.new(0, 0, 0), normal).Rotation * CFrame.Angles(-1.5707963267948966, 0, 0)

	self:ToggleSparks(raycastResult ~= nil)
end

Scheduler.add("SpotLightReplicator", RunService.Heartbeat, function(p: number)
	for _, v2 in v do
		v2:Step(p)
	end
end)

TagObserver("SpotLight", function(p)
	local v2 = SpotLightReplicator.new(p)

	return function()
		v2:Destroy()
	end
end, { Workspace })

return SpotLightReplicator