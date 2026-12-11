local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TowerModelResolver = require(ReplicatedStorage.Client.Modules.TowerModelResolver)
local UmbraEffects = require(script.Parent.UmbraEffects)

local v = { 0.7, 1.93, 2.75 }
local v2 = { 1.63, 2.43, 3.4 }

local function getTowerCenter(p: string)
	local model = TowerModelResolver.getModel(p)

	if model and model.Parent then
		return model, model:GetBoundingBox().Position
	end

	return nil, nil
end

local function backIn(p: number) -- 2 equivalent calls inferred from this helper
	return p ^ 3 * 2.70158 - p ^ 2 * 1.70158
end

local function playChain(object, item: Vector3, p: string?)
	local clone = UmbraEffects.clone("WeightedChains", "Arrow")
	local clone2 = UmbraEffects.clone("WeightedChains", "Explosion")
	local template = UmbraEffects.getTemplate("WeightedChains", "Beam")

	if not (clone and clone:IsA("BasePart") and clone2 and clone2:IsA("Model")) then
		return
	end

	local weightedChains = object.Stats.Moveset["Weighted Chains"]
	local chainDuration = weightedChains.ChainDuration
	local rangeDebuff = weightedChains.RangeDebuff
	local v3 = Maid.new()
	object.Maid:Mark(v3)
	v3:Mark(clone)
	v3:Mark(clone2)

	local DEF_Arrow = object.Model:FindFirstChild("DEF_Arrow", true)
	local v4

	if DEF_Arrow and DEF_Arrow:IsA("Bone") then
		v4 = DEF_Arrow.WorldPosition
	else
		v4 = UmbraEffects.getGroundPosition(object) + Vector3.new(0, 5, 0)
	end

	local v5 = item + Vector3.new(0, 1, 0) * (clone.Size.Z / 2 - 0.6)
	local v6 = item - Vector3.new(0, 0.6, 0)
	local v7 = (item - v4) * Vector3.new(1, 0, 1)
	local v8 = not (v7.Magnitude > 0.01) and Vector3.new(1, 0, 0) or v7.Unit:Cross(Vector3.new(0, 1, 0))
	local v9 = 8 + v7.Magnitude * 0.15
	local v10 = v4 + Vector3.new(0, 1, 0) * v9
	local v11 = v5 + Vector3.new(0, 1, 0) * v9
	local cframe = CFrame.lookAlong(v5, -Vector3.new(0, 1, 0), v8)

	clone.CFrame = CFrame.lookAlong(v4, v10 - v4, v8)
	clone.Parent = workspace.Trash

	local v12 = {}

	for _, emitter in clone2:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			table.insert(v12, {
				emitter = emitter,
				rate = emitter.Rate,
				transparency = emitter.Transparency
			})
		end
	end

	local canvasGroup = clone2:FindFirstChildWhichIsA("CanvasGroup", true)

	if canvasGroup then
		canvasGroup.GroupTransparency = 1
	end

	local function setGrowth(p2: number) -- 2 equivalent calls inferred from this helper
		clone2:ScaleTo(rangeDebuff * 2 * math.max(p2, 0.01))
	end

	local v13 = {}
	local v14 = item + Vector3.new(0, 1, 0)

	local function addBeam(item2: string)
		if v13[item2] or not template then
			return
		end

		local model = TowerModelResolver.getModel(item2)
		local position

		if model and model.Parent then
			position = model:GetBoundingBox().Position
		else
			model = nil
		end

		local clone3 = template:Clone()
		local start = clone3:FindFirstChild("Start")
		local hit = clone3:FindFirstChild("Hit")

		if not (model and position and start and start:IsA("BasePart") and hit and hit:IsA("BasePart")) then
			clone3:Destroy()
			return
		end

		for _, v15 in { start, hit } do
			v15.Anchored = true
			v15.CanCollide = false
			v15.CanQuery = false
			v15.CanTouch = false
			v15.Transparency = 1
			v15.CFrame = CFrame.new(v14)
		end

		local vector2sByBeam = {}

		for _, beam in clone3:GetDescendants() do
			if not beam:IsA("Beam") then
				continue
			end

			vector2sByBeam[beam] = Vector2.new(beam.Width0, beam.Width1)
			beam.Width0 = 0
			beam.Width1 = 0
		end

		clone3.Parent = workspace.Trash
		v3:Mark(clone3)

		v13[item2] = {
			model = clone3,
			tower = model,
			hit = hit,
			target = position,
			widths = vector2sByBeam,
			t = 0,
			retracting = false
		}
	end

	local function syncBeams(list)
		if type(list) ~= "table" then
			return
		end

		for _, item2 in list do
			addBeam(item2)
		end

		for k, v15 in v13 do
			if not table.find(list, k) then
				v15.retracting = true
			end
		end
	end

	local total = 0
	local v15 = nil
	local flag = false
	local v16 = nil
	v3:Mark(function()
		UmbraEffects.stopSound(v16)
		v16 = nil
	end)

	local function land()
		v15 = total
		clone.CFrame = cframe
		clone2:PivotTo(CFrame.new(item + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, math.random() * 3.141592653589793 * 2, 0))
		clone2:ScaleTo(rangeDebuff * 2 * 0.01)

		clone2.Parent = workspace.Trash
		EmitterManager.manualEmit(clone2)
		Shaker:Shake({ 0.6, 10, 0.05 }, 0.4, 0.5)
		UmbraEffects.playSound("WeightedChainsEnergyShowsUp", clone)
		v16 = UmbraEffects.playSound("WeightedChainsEnergyLoop", clone)

		if p then
			syncBeams(object.Replicator:Get(p))
			v3:Mark(object.Replicator:GetStateChangedSignal(p):Connect(syncBeams))
		end
	end

	v3:Mark(RunService.Heartbeat:Connect(function(dt)
		local v17 = dt * GameState.TimeScale
		total += v17

		if not v15 then
			local v18 = math.min(total / 0.9, 1)

			if v18 >= 1 then
				land()
			else
				local v19 = 1 - v18
				local v20 = v4 * v19 ^ 3 + v10 * 3 * v19 * v19 * v18 + v11 * 3 * v19 * v18 * v18 + v5 * v18 ^ 3
				local v21 = (v10 - v4) * v19 * v19 + (v11 - v10) * 2 * v19 * v18 + (v5 - v11) * v18 * v18
				clone.CFrame = CFrame.lookAlong(v20, v21, v8)
				return
			end
		end

		local v18 = total - v15

		if v18 < 0.8 then
			setGrowth(1 - math.exp(v18 * -7) * math.cos(v18 * 11)) -- inferred equivalent call

			if canvasGroup then
				canvasGroup.GroupTransparency = 1 - math.clamp(v18 / 0.25, 0, 1)
			end

			local v19 = math.exp(v18 * -6) * 0.17453292519943295 * math.sin(v18 * 32)
			clone.CFrame = CFrame.new(v6) * CFrame.fromAxisAngle(v8, v19) * CFrame.new(-v6) * cframe
		elseif v18 - v17 < 0.8 then
			clone2:ScaleTo(rangeDebuff * 2 * 1)

			clone.CFrame = cframe

			if canvasGroup then
				canvasGroup.GroupTransparency = 0
			end
		end

		if chainDuration <= v18 and not flag then
			flag = true
			UmbraEffects.stopSound(v16)
			v16 = nil
			UmbraEffects.playSound("WeightedChainsEnergyOutro", item)

			for _, v19 in v12 do
				v19.emitter.Enabled = false
			end

			for _, v19 in v13 do
				v19.retracting = true
			end
		end

		for k, v19 in v13 do
			if not (v19.retracting or v19.tower.Parent) then
				v19.retracting = true
			end

			local t = v19.t

			if v19.retracting then
				v19.t = math.max(v19.t - v17 / 0.45, 0)
			else
				v19.t = math.min(v19.t + v17 / 0.2, 1)
			end

			if v19.retracting and v19.t <= 0 then
				v3:Unmark(v19.model)
				v19.model:Destroy()
				v13[k] = nil
			elseif v19.t ~= t then
				local v20

				if v19.retracting then
					v20 = 1 - backIn(1 - v19.t) -- inferred equivalent call
				else
					v20 = 1 - (1 - v19.t) ^ 3
				end

				v19.hit.CFrame = CFrame.new(v14:Lerp(v19.target, v20))

				for k2, width in v19.widths do
					k2.Width0 = width.X * math.max(v20, 0)
					k2.Width1 = width.Y * math.max(v20, 0)
				end

				if v19.t >= 1 and not v19.retracting then
					EmitterManager.manualEmit(v19.hit)
				end
			end
		end

		if flag then
			local v19 = math.clamp((v18 - chainDuration) / 0.9, 0, 1)
			local v20 = backIn(v19) -- inferred equivalent call
			setGrowth(1 - v20) -- inferred equivalent call
			UmbraEffects.fadeEmitters(v12, v19 ^ 2)
			clone.Transparency = v19 ^ 2
			clone.CFrame = cframe * CFrame.new(0, 0, -clone.Size.Z * v20)

			if canvasGroup then
				canvasGroup.GroupTransparency = v19 ^ 2
			end

			if v19 >= 1 and next(v13) == nil then
				object.Maid:Unmark(v3)
				v3:Sweep()
			end
		end
	end))
end

return {
	play = function(object, items, p)
		for k, item in items do
			local v3 = v[k] or v[#v]
			local v4 = v2[k] or v2[#v2]
			object:Delay(v3, function()
				if object.Model.Parent then
					UmbraEffects.playSound("WeightedChainsBowDraw", object.Model)
				end
			end)
			object:Delay(v4, function()
				if object.Model.Parent then
					UmbraEffects.playSound("WeightedChainsShootBow", object.Model)
				end

				playChain(object, item, p and p[k])
			end)
		end
	end
}