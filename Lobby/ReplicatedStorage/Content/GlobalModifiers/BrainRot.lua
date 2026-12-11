local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local function loadEnemyPack(object, fn)
	local assets = ReplicatedStorage.Assets
	local brainRotEnemies = assets:FindFirstChild("BrainRotEnemies")

	if brainRotEnemies then
		return brainRotEnemies
	end

	local brainRotEnemies2 = AssetService:LoadAssetAsync(117073480889144):GetChildren()[1]

	if not fn() then
		brainRotEnemies2:Destroy()
		return nil
	end

	brainRotEnemies2.Name = "BrainRotEnemies"
	brainRotEnemies2.Parent = assets
	object:Mark(brainRotEnemies2)

	return brainRotEnemies2
end

local function getSortedEnemies(instance)
	local children = instance:GetChildren()
	table.sort(children, function(a, b): boolean
		return a.Name < b.Name
	end)

	return children
end

local function hashName(value: string) -- 1 equivalent call inferred from this helper
	local total = 0

	for i = 1, #value do
		total += string.byte(value, i) * i
	end

	return total
end

local function formatName(value: string) -- 1 equivalent call inferred from this helper
	local v = 1
	local v2 = nil

	return (value:gsub(".", function(value2)
		if v ~= 1 and value2 == value2:upper() and v2 ~= " " then
			value2 = " " .. value2
			v2 = " "
		end

		v += 1
		v2 = value2
		return value2
	end))
end

local function makePicker(children, integer: number) -- 1 equivalent call inferred from this helper
	local names = {}

	return function(value: string)
		if names[value] then
			return names[value]
		end

		local name = children[Random.new((hashName(value) + integer) % 2147483647):NextInteger(1, #children)].Name -- inferred equivalent call
		names[value] = name

		return name
	end
end

local function hideOriginalModel(folder)
	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1
		end
	end
end

local function attachReplacement(entity, child, Animation)
	local model = entity.Model
	local v = math.abs(model.PrimaryPart.Node.CFrame.Y) / 1.35

	local clone = child:Clone()

	clone:PivotTo(model:GetPivot())
	clone:ScaleTo(v)
	clone.Parent = model

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = clone.Body
	weldConstraint.Part1 = model.PrimaryPart
	weldConstraint.Parent = clone.Body

	clone.Body.CanCollide = false
	clone.Body.CanTouch = false
	clone.Body.CanQuery = false

	local walk = clone:GetAttribute("Walk")

	if walk then
		Animation.new({
			Target = clone.AnimationController.Animator,
			Id = walk:match("%d+"),
			Entity = entity
		}):Play()
	end
end

local BrainRot = {}
BrainRot.displayName = "Brain Rot"
BrainRot.description = "All mobs are replaced with a random brain-rot."
BrainRot.rewardMultiplier = 0
BrainRot.icon = 130712951891393

function BrainRot.onEnableServer(p, object, _)
	local integer = Random.new(tick()):NextInteger(1, 2147483647)
	local v = true

	workspace:SetAttribute("BrainRotSeed", integer)
	object:Mark(function()
		v = false
		workspace:SetAttribute("BrainRotSeed", nil)
	end)

	task.spawn(function()
		local v2 = loadEnemyPack(object, function()
			return v
		end)

		if not v2 then
			return
		end

		local children = v2:GetChildren()
		table.sort(children, function(a, b): boolean
			return a.Name < b.Name
		end)
		local picker = makePicker(children, integer) -- inferred equivalent call
		p.middleware(LegacyMiddleware:Hook(
			Enum2.HookType.OnWaveMusicCreated,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, _, p2)
				return "BrainRot", p2
			end
		))

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, object2)
				if not object2 then
					return nil
				end

				local v3 = picker(object2.Name)

				object2.Replicator:Set("BrainRotReplacement", v3)
				object2:SetDisplayName(formatName(v3)) -- inferred equivalent call

				return object2
			end
		))
	end)
end

function BrainRot.onEnableClient(p, _, _)
	local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
	local brainRotEnemies = ReplicatedStorage.Assets:WaitForChild("BrainRotEnemies")
	local modelSet = {}
	local v = nil

	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, entity)
			if not entity or modelSet[entity.Model] then
				return entity
			end

			local brainRotReplacement = entity.Replicator:Get("BrainRotReplacement")

			local child = brainRotReplacement and brainRotEnemies:FindFirstChild(brainRotReplacement)

			if not child then
				return entity
			end

			modelSet[entity.Model] = true

			task.defer(function()
				hideOriginalModel(entity.Model)
				attachReplacement(entity, child, Animation)
			end)

			return entity
		end
	))

	p.middleware(LegacyMiddleware:Hook(
		Enum2.HookType.OnEnemyHovered,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, p2)
			if not p2.Replicator:Get("BrainRotReplacement") then
				return p2
			end

			local brainRotSound = p2.Model:FindFirstChild("BrainRotSound", true)

			if not brainRotSound then
				return p2
			end

			if v and v.IsPlaying then
				v:Stop()
			end

			brainRotSound.SoundGroup = SoundService:FindFirstChild("Enemies")
			brainRotSound:Play()
			v = brainRotSound

			return p2
		end
	))
end

return BrainRot