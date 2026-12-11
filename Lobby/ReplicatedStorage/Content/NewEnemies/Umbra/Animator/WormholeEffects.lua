local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MoonFlurryEffects = require(script.Parent.MoonFlurryEffects)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local UmbraEffects = require(script.Parent.UmbraEffects)

local color = Color3.fromRGB(249, 0, 149)

local function backOut(value: number) -- 2 equivalent calls inferred from this helper
	local v = math.clamp(value, 0, 1) - 1
	return v ^ 3 * 2.70158 + 1 + v ^ 2 * 1.70158
end

local function backIn(value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v ^ 3 * 2.70158 - v ^ 2 * 1.70158
end

local function easeInOut(value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)

	if v < 0.5 then
		return v ^ 3 * 4
	end

	return 1 - (v * -2 + 2) ^ 3 / 2
end

local function getBezierPoint(list, p: number) -- 2 equivalent calls inferred from this helper
	local v = 1 - p
	return list[1] * v ^ 3 + list[2] * 3 * v * v * p + list[3] * 3 * v * p * p + list[4] * p ^ 3
end

local function getEmitters(folder)
	local emitters = {}

	for _, emitter in folder:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		emitter:SetAttribute("BaseRate", emitter.Rate)
		table.insert(emitters, {
			emitter = emitter,
			rate = emitter.Rate,
			transparency = emitter.Transparency
		})
	end

	return emitters
end

local function setRates(emitters, p: number) -- 9 equivalent calls inferred from this helper
	for _, item in emitters do
		item.emitter.Rate = item.rate * p
	end
end

local function addTrails(basePart)
	local trails = {}
	local template = UmbraEffects.getTemplate("MoonFlurry", "Orb")
	local core = template and template:FindFirstChild("Core")
	local top = core and core:FindFirstChild("Top")
	local bot = core and core:FindFirstChild("Bot")

	if not (template and template:IsA("BasePart") and top and bot) then
		return trails
	end

	local v = basePart.Size.X / template.Size.X
	local clone = top:Clone()
	local clone2 = bot:Clone()

	for _, child in clone2:GetChildren() do
		child:Destroy()
	end

	clone.Position *= v
	clone2.Position *= v
	clone.Parent = basePart
	clone2.Parent = basePart

	for _, trail in clone:GetDescendants() do
		if not trail:IsA("Trail") then
			continue
		end

		trail.Attachment0 = clone
		trail.Attachment1 = clone2
		trail.Enabled = false
		table.insert(trails, trail)
	end

	return trails
end

local function getHeadPosition(data, scale: number) -- 2 equivalent calls inferred from this helper
	local head = data.Model:FindFirstChild("Head", true)
	local v

	if head and head:IsA("Bone") then
		v = head.TransformedWorldCFrame.Position
	else
		v = UmbraEffects.getGroundPosition(data) + Vector3.new(0, 2, 0) * scale
	end

	return v + Vector3.new(0, 1.6, 0) * scale
end

local function playImpact(endPosition: Vector3)
	local clone = UmbraEffects.clone("MoonFlurry", "Explosion")

	if clone and clone:IsA("BasePart") then
		clone.CFrame = CFrame.new(endPosition) * CFrame.Angles(0, math.random() * 3.141592653589793 * 2, 0)
		clone.Parent = workspace.Trash
		EmitterManager.manualEmit(clone)
		TimescaleUtilities.CleanUp(clone, 5)
	end

	local clone2 = UmbraEffects.clone("DarkestHour", "Explosion")

	if clone2 then
		if clone2:IsA("Model") then
			clone2:ScaleTo(1.6)
		end

		if clone2:IsA("PVInstance") then
			clone2:PivotTo(CFrame.new(endPosition))
		end

		clone2.Parent = workspace.Trash
		EmitterManager.manualEmit(clone2)
		TimescaleUtilities.CleanUp(clone2, 5)
	end

	Shaker:Shake({ 3.5, 14, 0, 1.2 }, 0.05, 0.8)
end

return {
	play = function(data, p)
		local createWormhole = data.Stats.Moveset["Create Wormhole"]
		local projectileData = createWormhole.ProjectileData
		local launchDelay = projectileData.LaunchDelay
		local scale = data.Model:GetScale()

		local clone = UmbraEffects.clone("Wormhole", "Portal")
		local hole = clone and clone:FindFirstChild("Hole", true)
		local aura = clone and clone:FindFirstChild("Aura", true)
		local basePart = hole and hole:FindFirstChildWhichIsA("BasePart")

		if clone and clone:IsA("Model") and hole and aura and basePart then
			local emitters = getEmitters(hole)
			local emitters2 = getEmitters(aura)
			local v = addTrails(basePart)
			setRates(emitters, 0) -- inferred equivalent call
			setRates(emitters2, 0) -- inferred equivalent call
			clone:ScaleTo(0.01)

			local pointLight = Instance.new("PointLight")
			pointLight.Color = color
			pointLight.Brightness = 0
			pointLight.Range = 12
			pointLight.Shadows = false
			pointLight.Parent = basePart

			local endPosition = p.endPosition
			local v2 = endPosition + Vector3.new(0, 1, 0) * createWormhole.PortalHeight
			clone:SetAttribute("WormholeTarget", v2)
			local v3 = ItemDrop.GetTimeToDestinationWithGV(
				p.startPosition,
				p.endPosition,
				projectileData.Gravity,
				projectileData.Velocity
			) / projectileData.DtMultiplier

			local random = Random.new()
			local v4 = Maid.new()
			data.Maid:Mark(v4)

			local v5 = {}
			local count = 0
			local v6 = launchDelay - 0.6
			local v7 = 0
			local headPosition = getHeadPosition(data, scale) -- inferred equivalent call
			local total = 0

			local total2 = 0
			local v8 = false
			local v9 = nil
			local v10 = {}
			local v11 = nil
			local v12 = nil
			local v13 = 0.45
			local heartbeatConnection = nil
			local v14 = nil

			local function stopEnergyLoop() -- 2 equivalent calls inferred from this helper
				UmbraEffects.stopSound(v14)
				v14 = nil
			end

			local function close()
				if v12 then
					return
				end

				v12 = total2
				stopEnergyLoop() -- inferred equivalent call
				clone:SetAttribute("WormholeTarget", nil)
				setRates(emitters, 0) -- inferred equivalent call
				setRates(emitters2, 0) -- inferred equivalent call

				for _, v15 in v do
					v15.Enabled = false
				end

				if v11 then
					EmitterManager.manualEmit(clone)
				end

				TimescaleUtilities.Delay(3, function()
					heartbeatConnection:Disconnect()
					clone:Destroy()

					if data.Maid then
						data.Maid:Unmark(v4)
					end

					v4:Sweep()
				end)
			end

			local function release() -- 1 equivalent call inferred from this helper
				v12 = total2
				stopEnergyLoop() -- inferred equivalent call
				heartbeatConnection:Disconnect()

				if data.Maid then
					data.Maid:Unmark(v4)
				end

				v4:Sweep()
			end

			v4:Mark(close)

			local function land()
				v11 = total2

				for _, v15 in v do
					v15.Enabled = false
					v15:Clear()
				end

				clone:SetAttribute("SpringTime", 0)
				EmitterManager.manualEmit(clone)
				playImpact(endPosition)
			end

			local function spawnRiser()
				count += 1
				local orb = MoonFlurryEffects.createOrb(0, 0, 0)
				local groundPosition = UmbraEffects.getGroundPosition(data)
				local v15 = count / 12 * 3.141592653589793 * 2 + random:NextNumber(-0.3, 0.3)
				local vector3 = Vector3.new(math.cos(v15), 0, (math.sin(v15)))
				local v16 = groundPosition + vector3 * random:NextNumber(5, 9) * scale / 3.5

				if orb then
					orb.part.CFrame = CFrame.new(v16)
					orb.part.Parent = workspace.Trash
					v4:Mark(orb.part)
				end

				table.insert(v5, {
					orb = orb,
					points = {
						v16,
						v16 + Vector3.new(0, 1, 0) * random:NextNumber(6, 10) + vector3 * random:NextNumber(2, 5),
						headPosition + vector3 * random:NextNumber(3, 6) + Vector3.new(0, 1, 0) * random:NextNumber(-2, 3),
						headPosition
					},
					launchAt = total2,
					done = false
				})
			end

			local function stepRisers()
				for _, v15 in v5 do
					if v15.done then
						continue
					end

					local v16 = (total2 - v15.launchAt) / 0.6
					v15.points[4] = headPosition
					local orb = v15.orb

					if v16 >= 1 then
						v15.done = true
						v7 = 1

						if orb then
							MoonFlurryEffects.retireOrb(orb)
						end
					elseif orb then
						local v17 = math.clamp(v16 / 0.25, 0, 1)
						local v18 = math.clamp((v16 - 0.8) / 0.2, 0, 1)
						MoonFlurryEffects.scaleOrb(orb, backOut(v17) * 0.45 * (1 - v18)) -- inferred equivalent call
						local bezierPoint = getBezierPoint(v15.points, easeInOut(v16)) -- inferred equivalent call
						local v19 = bezierPoint - orb.part.Position
						local part = orb.part
						local cframe

						if v19.Magnitude > 0 then
							cframe = CFrame.lookAlong(bezierPoint, v19)
						else
							cframe = CFrame.new(bezierPoint)
						end

						part.CFrame = cframe
					end
				end
			end

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				local v15 = dt * GameState.TimeScale
				total2 += v15
				v7 *= math.exp(-10 * v15)

				if v12 then
					local v16 = math.clamp((total2 - v12) / 0.45, 0, 1)
					local v17 = v13
					clone:ScaleTo((math.max(v17 * (1 - backIn(v16)), 0.01))) -- inferred equivalent call
					pointLight.Brightness = (1 - v16) * 3
				else
					if total2 < 0.3 then
						return
					end

					if not v8 then
						v8 = true
						clone:PivotTo(CFrame.new(headPosition))
						clone.Parent = workspace.Trash
						EmitterManager.manualEmit(hole)
						UmbraEffects.playSound("CreateWormholeAttack", basePart)
						v14 = UmbraEffects.playSound("CreateWormholeEnergyLoop", basePart)
					end

					total += v15 * (v11 and 0.6 or 4)

					if v9 then
						if v11 then
							if clone:GetAttribute("Claimed") then
								release() -- inferred equivalent call
							else
								local v16 = total2 - v11
								v13 = 1 - math.exp(-4 * v16) * 0.65 * math.cos(10 * v16)
								local v17 = math.exp(-5 * v16) * 2.5 * math.sin(16 * v16)
								local v18 = math.sin(v16 * 3) * 0.04 + 1
								clone:ScaleTo((math.max(v13 * v18, 0.01)))
								clone:PivotTo(CFrame.new(v2 - Vector3.new(0, 1, 0) * v17) * CFrame.Angles(0, total, 0))
								clone:SetAttribute("SpringTime", v16)
								clone:SetAttribute("Spin", total)
								setRates(emitters, 1) -- inferred equivalent call
								setRates(emitters2, math.clamp(v16 / 0.5, 0, 1)) -- inferred equivalent call
								pointLight.Brightness = math.exp(-5 * v16) * 4 + 2 + math.sin(v16 * 3) * 0.5

								if v16 >= 2 then
									close()
								end
							end
						else
							local v16 = math.clamp((total2 - v9) / math.max(v3, 0.05), 0, 1)
							v13 = math.clamp(v16 / 0.3, 0, 1) * -0.10000000000000003 + 0.45
							clone:ScaleTo(v13)
							clone:PivotTo(CFrame.new(getBezierPoint(v10, v16 ^ 2.4)) * CFrame.Angles(0, total, 0)) -- inferred equivalent call

							pointLight.Brightness = 2

							if v16 >= 1 then
								land()
							end
						end
					else
						headPosition = getHeadPosition(data, scale) -- inferred equivalent call

						while count < 12 do
							local v16 = 0.4 + (v6 - 0.4) * count / 11

							if total2 < v16 then
								break
							end

							spawnRiser()
						end

						stepRisers()

						local v16 = backOut((total2 - 0.3) / 1.1) -- inferred equivalent call
						local v17 = math.clamp((total2 - 0.3) / (launchDelay - 0.3), 0, 1)
						v13 = v16 * 0.45 * (v7 * 0.06 + 1)
						clone:ScaleTo((math.max(v13, 0.01)))
						clone:PivotTo(CFrame.new(headPosition) * CFrame.Angles(math.sin(total2 * 3) * 0.35 * v17, total, 0))

						setRates(emitters, v17 * 0.6 + 0.4) -- inferred equivalent call
						setRates(emitters2, v17 * 0.15) -- inferred equivalent call
						pointLight.Brightness = v17 * 1.5 + 1

						if launchDelay <= total2 then
							v9 = total2
							local v18 = headPosition
							local v19 = (v2 - v18) * Vector3.new(1, 0, 1)
							local v20 = not (v19.Magnitude > 0.01) and Vector3.new(0, 0, 1) or v19.Unit
							v10 = {
								v18,
								v18 - v20 * 8 + Vector3.new(0, 16, 0),
								v2 - v20 * 8 * 0.5 + Vector3.new(0, 26, 0),
								v2
							}

							for _, v21 in v do
								v21.Enabled = true
							end

							setRates(emitters2, 0) -- inferred equivalent call
							EmitterManager.manualEmit(hole)
							Shaker:Shake({ 0.5, 12, 0.05 }, 0.1, 0.3)
						end
					end
				end
			end)
		elseif clone then
			clone:Destroy()
		end
	end
}