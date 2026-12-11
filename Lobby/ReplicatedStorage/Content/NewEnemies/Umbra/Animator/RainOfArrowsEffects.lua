local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local UmbraEffects = require(script.Parent.UmbraEffects)

local numberRange = NumberRange.new(40, 55)
local numberRange2 = NumberRange.new(0.95, 1.25)

local numberRange3 = NumberRange.new(1, 1.6)

local function backOut(value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1) - 1
	return v ^ 3 * 2.7 + 1 + v ^ 2 * 1.7
end

local function backIn(value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v ^ 3 * 2.7 - v ^ 2 * 1.7
end

local function createRaycastParams(filterDescendantsInstances) -- 3 equivalent calls inferred from this helper
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	return raycastParams
end

local function getMapFolders(items)
	local map = workspace:FindFirstChild("Map")
	local children = {}

	for _, childName in items do
		for _, v in { workspace, map } do
			local child = v and v:FindFirstChild(childName)

			if child then
				table.insert(children, child)
			end
		end
	end

	return children
end

local function getRaycastParams()
	local raycastParams = createRaycastParams(getMapFolders({ "Ground", "Road", "Cliff" })) -- inferred equivalent call
	local raycastParams2 = createRaycastParams(getMapFolders({ "Boundaries" })) -- inferred equivalent call
	local raycastParams3 = createRaycastParams(getMapFolders({ "Environment" })) -- inferred equivalent call
	return { raycastParams, raycastParams2, raycastParams3 }
end

local function getGround(vector3: Vector3, raycastParams)
	for _, raycastParams2 in raycastParams do
		local raycastResult = workspace:Raycast(vector3 + Vector3.new(0, 5, 0), -Vector3.new(0, 100, 0), raycastParams2)

		if raycastResult then
			return raycastResult.Position
		end
	end

	return vector3
end

local function setEmitters(folder, enabled: boolean)
	for _, effect in folder:GetDescendants() do
		if not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail")) then
			continue
		end

		effect.Enabled = enabled
	end
end

local function retireArrow(holder) -- 1 equivalent call inferred from this helper
	setEmitters(holder, false)
	task.delay(0.6, function()
		holder:Destroy()
	end)
end

local function playImpact(target: Vector3)
	local clone = UmbraEffects.clone("RainOfArrows", "ProjectileImpact")

	if not clone then
		return
	end

	clone:PivotTo(CFrame.new(target))
	clone.Parent = workspace.Trash
	EmitterManager.manualEmit(clone)
	UmbraEffects.playSound("RainOfArrowsArrowImpact", target)
	task.delay(2.5, function()
		clone:Destroy()
	end)
end

local function getArrowPosition(data, p: number) -- 1 equivalent call inferred from this helper
	local v = p ^ 1.4
	local lerped = data.start:Lerp(data.target, v)
	local v2 = data.phase + v * data.turns * 3.141592653589793 * 2
	local v3 = (1 - v) * 0.9
	return lerped + Vector3.new(math.cos(v2), 0, (math.sin(v2))) * v3
end

return {
	play = function(object, vector3: Vector3, vector3_2: Vector3, p: number?)
		local rainOfArrows = object.Stats.Moveset["Rain Of Arrows"]
		local aoeMoveDelay = rainOfArrows.AOEMoveDelay or 0.25
		local aoeMoveSpeed = rainOfArrows.AOEMoveSpeed
		local aoeRadius = rainOfArrows.AOERadius

		local time = ServerTicks.getTime()
		local v = p or time + aoeMoveDelay

		if aoeMoveSpeed <= time - v then
			return
		end

		object:playAnimation("Rain Of Arrows", 0.15)
		UmbraEffects.playSound("RainOfArrowsStart", object.Model)

		local raycastParams = getRaycastParams()
		local v2 = vector3_2 * Vector3.new(1, 0, 1)
		local v3 = not (v2.Magnitude > 0) and Vector3.new(1, 0, 0) or v2.Unit
		local v4 = vector3 + v3 * rainOfArrows.AOEDirectionRange

		local function getCenter(p2: number) -- 2 equivalent calls inferred from this helper
			return vector3:Lerp(
				v4,
				(TweenService:GetValue(
					not (aoeMoveSpeed > 0) and 1 or math.clamp(p2 / aoeMoveSpeed, 0, 1),
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.InOut
				))
			)
		end

		local v5 = Maid.new()
		object.Maid:Mark(v5)
		local function finish() -- 2 equivalent calls inferred from this helper
			object.Maid:Unmark(v5)
			v5:Sweep()
		end

		local clone = UmbraEffects.clone("RainOfArrows", "AreaMover")

		if clone and clone:IsA("Model") then
			local surfaceGui = clone:FindFirstChildWhichIsA("SurfaceGui", true)
			local v6 = not surfaceGui and 0 or surfaceGui.PixelsPerStud
			local rotation = clone:GetPivot().Rotation
			local v7 = clone:GetScale()
			local function setScale(p2: number) -- 2 equivalent calls inferred from this helper
				local v8 = (math.max)(p2, 0.01)

				if math.abs(v8 - v7) < 0.001 then
					return
				end

				v7 = v8
				clone:ScaleTo(v8)

				if surfaceGui then
					surfaceGui.PixelsPerStud = v6 / v8
				end
			end

			setScale(0) -- inferred equivalent call
			setEmitters(clone, false)
			clone:PivotTo(CFrame.new(getGround(vector3, raycastParams)) * rotation)
			clone.Parent = workspace.Trash
			v5:Mark(clone)

			local v8 = {}
			v5:Mark(function()
				for _, v9 in v8 do
					v9.holder:Destroy()
				end
			end)

			local random = Random.new()
			local v9 = false
			local v10 = false
			local v11 = nil
			v5:Mark(function()
				UmbraEffects.stopSound(v11)
			end)
			local v12 = math.max(time - v, 0)

			local function spawnArrow(spawnedAt: number)
				local clone2 = UmbraEffects.clone("RainOfArrows", "Arrow")

				if not (clone2 and clone2:IsA("BasePart")) then
					return
				end

				local rainOfArrowsArrow = Instance.new("Model")
				rainOfArrowsArrow.Name = "RainOfArrowsArrow"
				clone2.Parent = rainOfArrowsArrow
				rainOfArrowsArrow.PrimaryPart = clone2
				rainOfArrowsArrow:ScaleTo(1.6)

				local number = random:NextNumber(numberRange2.Min, numberRange2.Max)
				local number2 = random:NextNumber(0, 6.283185307179586)
				local v13 = math.sqrt((random:NextNumber())) * aoeRadius * 0.9
				local ground = getGround(
					getCenter(spawnedAt + number) + Vector3.new(math.cos(number2), 0, (math.sin(number2))) * v13, -- inferred equivalent call
					raycastParams
				)

				local v14 = ground + Vector3.new(0, 1, 0) * random:NextNumber(numberRange.Min, numberRange.Max) - v3 * 4

				local v15 = {
					holder = rainOfArrowsArrow,
					part = clone2,
					start = v14,
					target = ground,
					fallTime = number,
					spawnedAt = spawnedAt,
					turns = random:NextNumber(numberRange3.Min, numberRange3.Max) * (random:NextInteger(0, 1) == 0 and -1 or 1),
					phase = random:NextNumber(0, 6.283185307179586),
					spin = random:NextNumber(0, 6.283185307179586),
					last = v14
				}

				clone2.CFrame = CFrame.lookAlong(v14, ground - v14) * CFrame.Angles(0, 1.5707963267948966, 0)
				rainOfArrowsArrow.Parent = workspace.Trash
				table.insert(v8, v15)
			end

			v5:Mark(RunService.Heartbeat:Connect(function()
				local v13 = ServerTicks.getTime() - v
				local v14 = math.max(v13, 0)

				local v15 = backOut((v13 + aoeMoveDelay) / 0.5) -- inferred equivalent call
				local v16 = math.clamp((v13 - (aoeMoveSpeed - 0.45)) / 0.45, 0, 1)

				if v16 > 0 then
					if not v10 then
						v10 = true
						setEmitters(clone, false)
						UmbraEffects.stopSound(v11)
					end

					v15 = 1 - backIn(v16) -- inferred equivalent call
				elseif not v9 and v13 + aoeMoveDelay >= 0 then
					v9 = true
					setEmitters(clone, true)
					EmitterManager.manualEmit(clone)
					v11 = UmbraEffects.playSound("RainOfArrowsLoop", clone)
				end

				setScale(aoeRadius * 2 * math.max(v15, 0)) -- inferred equivalent call
				clone:PivotTo(CFrame.new(getGround(getCenter(v14), raycastParams)) * rotation) -- inferred equivalent call

				if v13 >= 0 and v13 < aoeMoveSpeed - 0.45 then
					while v12 <= v13 do
						spawnArrow(v12)
						v12 += 0.09
					end
				else
					v12 = math.max(v12, v13)
				end

				for i = #v8, 1, -1 do
					local v17 = v8[i]
					local v18 = math.clamp((v13 - v17.spawnedAt) / v17.fallTime, 0, 1)
					local arrowPosition = getArrowPosition(v17, v18) -- inferred equivalent call
					local v19 = arrowPosition - v17.last

					if v19.Magnitude < 0.001 then
						v19 = v17.target - v17.start
					end

					v17.last = arrowPosition
					v17.part.CFrame = CFrame.lookAlong(arrowPosition, v19) * CFrame.Angles(0, 1.5707963267948966, 0) * CFrame.Angles(v17.spin + v18 * 4, 0, 0)

					if not (v18 >= 1) then
						continue
					end

					table.remove(v8, i)
					playImpact(v17.target)
					retireArrow(v17.holder) -- inferred equivalent call
				end

				if aoeMoveSpeed <= v13 and #v8 == 0 then
					finish() -- inferred equivalent call
				end
			end))
		else
			if clone then
				clone:Destroy()
			end

			finish() -- inferred equivalent call
		end
	end
}