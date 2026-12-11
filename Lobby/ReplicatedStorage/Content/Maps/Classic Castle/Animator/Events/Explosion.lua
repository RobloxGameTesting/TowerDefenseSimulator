local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Explosion = { map = nil }

local descendants = {}
local folderSet = {}
local v = {}

local function createExplosion(position: Vector3) -- 1 equivalent call inferred from this helper
	local explosion = Instance.new("Explosion")
	explosion.TimeScale = GameState.TimeScale
	explosion.Position = position

	explosion.BlastPressure = 0
	explosion.BlastRadius = 0
	explosion.DestroyJointRadiusPercent = 0
	explosion.ExplosionType = Enum.ExplosionType.NoCraters

	explosion.Parent = workspace
end

function Explosion.start(_)
	local children = Explosion.map.Environment:GetChildren()
	local children2 = {}

	for _, child in children do
		if child.Name ~= "House" or folderSet[child] then
			continue
		end

		table.insert(children2, child)
	end

	if #children2 == 0 then
		return
	end

	local folder

	repeat
		folder = children2[math.random(1, #children2)]
	until not folderSet[folder]

	folderSet[folder] = true

	local pivot = folder:GetPivot()

	createExplosion(pivot.Position) -- inferred equivalent call

	local parent = Create("Part", {
		CanCollide = false,
		Anchored = true,
		Transparency = 1,
		Position = pivot.Position,
		Size = Vector3.new(1, 1, 1),
		Parent = workspace
	})

	local create = Create("Sound", {
		SoundId = "rbxassetid://12221984",
		Parent = parent,
		Volume = 1.2
	})

	create:Play()

	create.Ended:Connect(function()
		parent:Destroy()
		create:Destroy()
	end)

	local clones = {}

	for _, descendant in folder:GetDescendants() do
		table.insert(descendants, descendant)

		table.insert(clones, (descendant:Clone()))

		descendant.Transparency = 1
		descendant.CanCollide = false
	end

	for _, parent2 in clones do
		parent2.Parent = workspace

		parent2.AssemblyLinearVelocity = Vector3.new(
			math.random(-10, 10),
			math.random(10, 20) * 1.25,
			math.random(-10, 10)
		)
		parent2.AssemblyAngularVelocity = Vector3.new(math.random(-10, 10), math.random(-10, 10), math.random(-10, 10))
		parent2.CustomPhysicalProperties = PhysicalProperties.new(Enum.Material.Rubber)
		parent2.Anchored = false

		Create("BodyForce", { Parent = parent2, Force = Vector3.new(0, 70, 0) })

		table.insert(v, parent2)
	end
end

function Explosion.rewind(_)
	for _, v2 in descendants do
		v2.Transparency = 0
		v2.CanCollide = true
	end

	for _, v2 in v do
		v2:Destroy()
	end

	v = {}
	folderSet = {}
	descendants = {}
end

return Explosion