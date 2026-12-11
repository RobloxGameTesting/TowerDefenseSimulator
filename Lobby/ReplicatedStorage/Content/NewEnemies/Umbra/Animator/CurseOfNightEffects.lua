local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BSpline = require(ReplicatedStorage.Shared.Modules.BSpline)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MoonFlurryEffects = require(script.Parent.MoonFlurryEffects)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local UmbraEffects = require(script.Parent.UmbraEffects)

local color = Color3.fromRGB(240, 232, 255)
local color2 = Color3.fromRGB(196, 170, 255)

local numberRange = NumberRange.new(3, 4.5)
local numberRange2 = NumberRange.new(1, 2.5)

local function backOut(value: number) -- 2 equivalent calls inferred from this helper
	local v = math.clamp(value, 0, 1) - 1
	return v ^ 3 * 2.7 + 1 + v ^ 2 * 1.7
end

local function backIn(value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v ^ 3 * 2.7 - v ^ 2 * 1.7
end

local function getProgress(p, p2: number) -- 2 equivalent calls inferred from this helper
	local splineSpeed = p.SplineSpeed or 1
	return (math.clamp(p2 / p.Duration * math.min(splineSpeed, 1), 0, 1))
end

local function getPosition(curseOfNight, p, p2: number) -- 2 equivalent calls inferred from this helper
	return p.spline:SolveUniformPosition(getProgress(curseOfNight, p2)) -- inferred equivalent call
end

local function getDirection(p, p2, p3: number) -- 2 equivalent calls inferred from this helper
	local v = p2.spline:SolveUniformTangent(getProgress(p, p3)) * Vector3.new(1, 0, 1) -- inferred equivalent call

	if v.Magnitude > 0 then
		return v.Unit
	end

	return Vector3.new(0, 0, 1)
end

local function smoothDirection(direction: Vector3, vector3: Vector3, p: number, directionTurnSmoothness: number) -- 1 equivalent call inferred from this helper
	local lerped = direction:Lerp(vector3, (math.clamp(p * directionTurnSmoothness, 0, 1)))
	return if lerped.Magnitude > 0 then lerped.Unit else vector3
end

local function createArrow(trash) -- 1 equivalent call inferred from this helper
	local clone = ReplicatedStorage.Assets.DirectionArrow:Clone()
	clone.Color = color
	local highlight = clone:FindFirstChildOfClass("Highlight")

	if highlight then
		highlight.FillColor = color
		highlight.OutlineColor = color2
	end

	clone.Parent = trash
	return clone
end

local function setEmitters(folder, enabled: boolean)
	for _, effect in folder:GetDescendants() do
		if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
			effect.Enabled = enabled
		end
	end
end

local function setScale(state, p: number) -- 2 equivalent calls inferred from this helper
	local scale = (math.max)(p, 0.01)

	if math.abs(scale - state.scale) < 0.001 then
		return
	end

	state.scale = scale
	state.model:ScaleTo(scale)

	if state.gui then
		state.gui.PixelsPerStud = state.pixelsPerStud / scale
	end
end

local function createCircle(points, curseOfNight, spawnAt: number)
	local clone = UmbraEffects.clone("CurseOfNight", "Circle")

	if clone and clone:IsA("Model") then
		local surfaceGui = clone:FindFirstChildWhichIsA("SurfaceGui", true)
		local v = {
			model = clone,
			rotation = clone:GetPivot().Rotation,
			gui = surfaceGui,
			pixelsPerStud = not surfaceGui and 0 or surfaceGui.PixelsPerStud,
			arrow = createArrow(workspace.Trash), -- inferred equivalent call
			arrowSize = Vector3.new(0, 0, 0),
			spline = BSpline.new(points, curseOfNight.SplineDegree, curseOfNight.SplineArcLengthSamples),
			direction = Vector3.new(0, 0, 1),
			spawnAt = spawnAt,
			scale = clone:GetScale(),
			spin = math.random() * 3.141592653589793 * 2,
			emitted = false,
			retired = false
		}

		v.arrowSize = v.arrow.Size
		v.direction = getDirection(curseOfNight, v, 0) -- inferred equivalent call
		setScale(v, 0) -- inferred equivalent call
		v.arrow.Size = v.arrowSize * 0.01
		setEmitters(clone, false)
		clone.Parent = workspace.Trash

		return v
	end

	if clone then
		clone:Destroy()
	end

	return nil
end

local function placeCircle(data, vector3: Vector3, aoeRadius: number, p: number)
	local v = vector3 + Vector3.new(0, 0.05, 0)
	data.model:PivotTo(CFrame.new(v) * CFrame.Angles(0, data.spin, 0) * data.rotation)
	data.arrow.Size = data.arrowSize * math.max(p, 0.01)
	data.arrow.CFrame = CFrame.lookAt(v, v + data.direction) * CFrame.new(0, 0, -aoeRadius * 1.25) * CFrame.Angles(0, 3.141592653589793, 0)
end

local function createSpinOrb(i: number, trash)
	local orb = MoonFlurryEffects.createOrb(0, 0, 0)

	if not orb then
		return nil
	end

	local trails = {}

	for _, trail in orb.part:GetDescendants() do
		if not trail:IsA("Trail") then
			continue
		end

		trail.Enabled = false
		table.insert(trails, trail)
	end

	orb.part.Name = "CurseOfNightOrb"
	orb.part.Parent = trash

	return {
		orb = orb,
		trails = trails,
		offset = (i - 1) / 6 * 3.141592653589793 * 2,
		spawnAt = (i - 1) * 0.05 + 0.55,
		target = nil,
		launchAt = 0,
		landAt = 0,
		flight = nil,
		placed = false,
		retired = false
	}
end

local function getBezierPoint(flight, p: number) -- 1 equivalent call inferred from this helper
	local v = 1 - p
	return flight[1] * v ^ 3 + flight[2] * 3 * v * v * p + flight[3] * 3 * v * p * p + flight[4] * p ^ 3
end

local function retireSpinOrb(item) -- 2 equivalent calls inferred from this helper
	item.retired = true
	MoonFlurryEffects.scaleOrb(item.orb, 0.01)
	MoonFlurryEffects.retireOrb({ part = item.orb.part })
end

local function stepSpinOrbs(object, spinOrbs, total: number, p: number, p2: number)
	local primaryPart = object.Model.PrimaryPart

	if not primaryPart then
		return
	end

	local v = math.clamp((total - 0.55) / math.max(p2 - 0.55, 0.01), 0, 1)
	local v2 = numberRange.Max + (numberRange.Min - numberRange.Max) * v
	local v3 = numberRange2.Min + (numberRange2.Max - numberRange2.Min) * v
	local v4 = CFrame.new(primaryPart.Position) * primaryPart.CFrame.Rotation

	for _, item in spinOrbs do
		if item.retired or total < item.spawnAt then
			continue
		end

		local part = item.orb.part

		if total < item.launchAt then
			local v5 = backOut((total - item.spawnAt) / 0.3) -- inferred equivalent call
			MoonFlurryEffects.scaleOrb(item.orb, math.max(v5, 0.01) * 0.6)
			local v6 = v4 * CFrame.Angles(0, p + item.offset, 0)
			local v7 = math.sin(total * 6 + item.offset * 2) * 0.35
			part.CFrame = CFrame.new(v6.Position + v6.LookVector * v2 + Vector3.new(0, 1, 0) * (v3 + v7))

			if not item.placed then
				item.placed = true

				for _, trail in item.trails do
					trail.Enabled = true
				end
			end
		else
			local target = item.target

			if target then
				if not item.flight then
					local position = part.Position
					local v5 = (position - primaryPart.Position) * Vector3.new(1, 0, 1)
					item.flight = {
						position,
						position + (not (v5.Magnitude > 0.01) and Vector3.new(0, 0, 1) or v5.Unit) * 4 + Vector3.new(0, 7, 0),
						target + Vector3.new(0, 10, 0),
						target
					}
				end

				local v5 = math.clamp((total - item.launchAt) / math.max(item.landAt - item.launchAt, 0.01), 0, 1)

				part.CFrame = CFrame.new(getBezierPoint(item.flight, v5 ^ 2)) -- inferred equivalent call
				MoonFlurryEffects.scaleOrb(item.orb, 0.6)

				if v5 >= 1 then
					retireSpinOrb(item) -- inferred equivalent call
				end
			else
				retireSpinOrb(item) -- inferred equivalent call
			end
		end
	end
end

return {
	play = function(object, items)
		local curseOfNight = object.Stats.Moveset["Curse Of Night"]
		local aoeRadius = curseOfNight.AOERadius
		local castTime = curseOfNight.CastTime or 0
		local v = math.min(curseOfNight.ReleaseTime or castTime, castTime)

		object:playAnimation("Curse Of Night", 0.15)

		local v2 = Maid.new()
		object.Maid:Mark(v2)
		local function finish() -- 1 equivalent call inferred from this helper
			object.Maid:Unmark(v2)
			v2:Sweep()
		end

		local circles = {}

		for k, item in items do
			local circle = createCircle(item.points, curseOfNight, castTime + (k - 1) * 0.12)

			if not circle then
				continue
			end

			table.insert(circles, circle)
			v2:Mark(function()
				circle.spline:Destroy()
				circle.model:Destroy()
				circle.arrow:Destroy()
			end)
		end

		local spinOrbs = {}

		for i = 1, 6 do
			local spinOrb = createSpinOrb(i, workspace.Trash)

			if not spinOrb then
				continue
			end

			local v3 = (i - 1) % math.max(#circles, 1) + 1
			local v4 = circles[v3]
			local v5 = (v3 - 1) * 0.12
			spinOrb.launchAt = v + v5
			spinOrb.landAt = castTime + v5
			local target

			if v4 then
				target = getPosition(curseOfNight, v4, 0) + Vector3.new(0, 0.05, 0) -- inferred equivalent call
			end

			spinOrb.target = target

			table.insert(spinOrbs, spinOrb)
			v2:Mark(function()
				if not spinOrb.retired then
					spinOrb.orb.part:Destroy()
				end
			end)
		end

		local v3 = castTime + curseOfNight.Duration
		local total = 0
		local v4 = 0
		v2:Mark(RunService.Heartbeat:Connect(function(dt)
			local v5 = dt * GameState.TimeScale
			total += v5
			v4 -= v5 * 7.5
			stepSpinOrbs(object, spinOrbs, total, v4, v)

			for _, v6 in circles do
				local v7 = total - castTime

				if total < v6.spawnAt then
					continue
				end

				if not v6.emitted then
					v6.emitted = true
					setEmitters(v6.model, true)
					EmitterManager.manualEmit(v6.model)
					Shaker:Shake({ 1.5, 14, 0, 0.5 }, 0.02, 0.3)
				end

				local v8 = backOut((total - v6.spawnAt) / 0.55) -- inferred equivalent call
				local v9 = math.clamp((total - (v3 - 0.45)) / 0.45, 0, 1)

				if v9 > 0 then
					if not v6.retired then
						v6.retired = true
						setEmitters(v6.model, false)
					end

					v8 = 1 - backIn(v9) -- inferred equivalent call
				end

				v6.spin += v5 * 0.35

				v6.direction = smoothDirection( -- inferred equivalent call
					v6.direction,
					getDirection(curseOfNight, v6, v7), -- inferred equivalent call
					v5,
					curseOfNight.DirectionTurnSmoothness
				)

				setScale(v6, aoeRadius * 2 * v8) -- inferred equivalent call
				placeCircle(v6, getPosition(curseOfNight, v6, v7), aoeRadius, math.max(v8, 0)) -- inferred equivalent call
			end

			if v3 <= total then
				finish() -- inferred equivalent call
			end
		end))
	end
}