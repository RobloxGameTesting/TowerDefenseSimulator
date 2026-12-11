local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local GlobalBus = require(ReplicatedStorage.Shared.Modules.GlobalBus)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local function MoonPhasesInitialize(p, _, object)
	local class = {}
	local v = Maid.new()
	local v2 = {}
	local v3 = false
	local v4 = false

	local function isPaused(): boolean -- 2 equivalent calls inferred from this helper
		return (GameState.TimeScale or 1) <= 0
	end

	local function updatePrompts()
		for _, child in p.Moons:GetChildren() do
			local proximityPrompt = child:FindFirstChildOfClass("ProximityPrompt")

			if proximityPrompt then
				proximityPrompt.Enabled = v4 and not isPaused() -- inferred equivalent call
			end
		end
	end

	local points = p.Points

	for _, child in points:GetChildren() do
		child:PivotTo(child:GetPivot() + Vector3.new(0, -500, 0))
	end

	v:Mark(function()
		for _, child in points:GetChildren() do
			child:PivotTo(child:GetPivot() - Vector3.new(0, -500, 0))
		end
	end)

	local function replicatePhases()
		local v5 = {}

		for i = 1, 5 do
			local child = p.Moons:FindFirstChild((tostring(i)))
			v5[i] = tostring(child and v2[child] or 0)
		end

		local joined = table.concat(v5)
		object:Set("Phases", joined)
		return joined
	end

	local function randomPhases()
		local result = {}

		table.insert(result, 1)
		table.insert(result, 2)
		table.insert(result, 3)
		table.insert(result, 4)
		table.insert(result, 5)

		for i = 5, 2, -1 do
			local v5 = math.random(i - 1)
			local v6 = result[v5]
			local v7 = result[i]
			result[i] = v6
			result[v5] = v7
		end

		return result
	end

	local function isAllMoonsInPlace(): boolean
		for i = 1, 5 do
			local child = p.Moons:FindFirstChild((tostring(i)))

			if not child or v2[child] ~= i then
				return false
			end
		end

		return true
	end

	local function cycleMoon(child, p2, p3) -- 1 equivalent call inferred from this helper
		local v5 = p2 or v2[child] and v2[child] % 5 + 1 or 1
		v2[child] = v5

		if p3 then
			return
		end

		replicatePhases()

		class:ReplicateAction("PhaseChanged", child.Name, v5)

		if v5 == tonumber(child.Name) then
			class:ReplicateAction("MoonCorrect", child.Name)
		end

		if not v3 and isAllMoonsInPlace() then
			v3 = true
			class:ReplicateAction("Completed")
			GlobalBus.Fire("CancelUmbraShotOfTheCentury")
		end
	end

	local v5 = randomPhases()

	for _, child in p.Moons:GetChildren() do
		local v6 = child:FindFirstChildOfClass("ProximityPrompt")

		if not v6 then
			v6 = Instance.new("ProximityPrompt")
			v6.Parent = child
			v6.ActionText = ""
			v6.ObjectText = "Cycle Moon"
		end

		v6.Enabled = false
		v6.MaxActivationDistance = 4.5
		v6.HoldDuration = 0
		v6.RequiresLineOfSight = false
		v6.KeyboardKeyCode = Enum.KeyCode.E
		v6.Style = Enum.ProximityPromptStyle.Custom
		v2[child] = v5[tonumber(child.Name)] or 1 or v2[child] and v2[child] % 5 + 1 or 1

		v:Mark(v6.Triggered:Connect(function()
			if v3 or not v4 or isPaused() then -- inferred equivalent call
				return
			end

			cycleMoon(child)
		end))
	end

	replicatePhases()

	v:Mark(GameState.Replicator:GetStateChangedSignal("TimeScale"):Connect(updatePrompts))

	function class.Destroy(_)
		v:Sweep()
	end

	v:Mark(GlobalBus.Connect("ShuffleMoons", function()
		local v6 = randomPhases()
		v3 = false

		for i = 1, 5 do
			local child = p.Moons:FindFirstChild((tostring(i)))

			if child then
				cycleMoon(child, v6[i], true) -- inferred equivalent call
			end
		end

		class:ReplicateAction("Shuffled", replicatePhases())
	end))

	v:Mark(GlobalBus.Connect("ToggleMoons", function(p2)
		v4 = p2
		updatePrompts()

		if p2 then
			object:Set("AlertCount", (object:Get("AlertCount") or 0) + 1)
		end

		class:ReplicateAction("Toggled", p2)
	end))

	return class
end

return { new = MoonPhasesInitialize }