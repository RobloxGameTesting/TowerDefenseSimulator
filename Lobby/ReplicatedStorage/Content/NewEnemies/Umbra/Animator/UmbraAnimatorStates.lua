local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CurseOfNightEffects = require(script.Parent.CurseOfNightEffects)
local DarkestHourEffects = require(script.Parent.DarkestHourEffects)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
require(ReplicatedStorage.Shared.Modules.Maid)
local MoonFlurryEffects = require(script.Parent.MoonFlurryEffects)
local RainOfArrowsEffects = require(script.Parent.RainOfArrowsEffects)
require(ReplicatedStorage.Shared.Modules.ServerTicks)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local ShotOfTheCenturyEffects = require(script.Parent.ShotOfTheCenturyEffects)
require(ReplicatedStorage.Client.Modules.StateManager)
local SuperNovaEffects = require(script.Parent.SuperNovaEffects)
require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
require(ReplicatedStorage.Client.Modules.TweenService)
local UmbraEffects = require(script.Parent.UmbraEffects)
local VfxTimeline = require(ReplicatedStorage.Client.Modules.VfxTimeline)
local WeightedChainsEffects = require(script.Parent.WeightedChainsEffects)
local WormholeEffects = require(script.Parent.WormholeEffects)
require(ReplicatedStorage.Shared.Modules.spr)

local function getDarkestHourZone(p: number)
	local map = workspace:FindFirstChild("Map") or workspace:FindFirstChild("Totality Tower")
	local darkestHour = map and map:FindFirstChild("DarkestHour", true)
	local model = darkestHour and darkestHour:FindFirstChild((tostring(p)))

	return if model and model:IsA("Model") then model else nil
end

local function getBaseParts(folder)
	local parts = {}

	if not folder then
		return parts
	end

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end

	return parts
end

local function getBreakageParts(folder)
	local baseParts = getBaseParts(folder)
	local set = {}

	for _, basePart in baseParts do
		set[basePart] = true
	end

	local function includeReferencedParts(part)
		if part:IsA("BasePart") and not set[part] then
			set[part] = true
			table.insert(baseParts, part)
		end

		for _, part2 in part:GetDescendants() do
			if not part2:IsA("BasePart") or set[part2] then
				continue
			end

			set[part2] = true
			table.insert(baseParts, part2)
		end
	end

	if folder then
		for _, objectValue in folder:GetDescendants() do
			if objectValue:IsA("ObjectValue") and objectValue.Value then
				includeReferencedParts(objectValue.Value)
			end
		end
	end

	return baseParts
end

local function flingPart(state, vector3: Vector3, p: number, p2: number, p3: number)
	local random = Random.new()
	local vector3_2 = Vector3.new(
		random:NextNumber(-0.2, 0.2),
		random:NextNumber(-0.2, 0.2),
		random:NextNumber(-0.2, 0.2)
	)

	local transparency = state.Transparency
	state.CanCollide = false
	return ItemDrop.Drop(state.Position, vector3, state, 1, p, p2, function(p4)
		state.Transparency = transparency + (1 - transparency) * math.clamp(p4 / p3, 0, 1)
		return CFrame.Angles(vector3_2.X * p4, vector3_2.Y * p4, vector3_2.Z * p4)
	end, p3):andThen(function()
		state.Parent = nil
	end)
end

local function dropPart(p)
	local random = Random.new()
	local vector3 = Vector3.new(
		random:NextNumber(-0.15, 0.15),
		random:NextNumber(-0.15, 0.15),
		random:NextNumber(-0.15, 0.15)
	)

	p.CanCollide = false
	return ItemDrop.Drop(p.Position, p.Position, p, 1, -18, 0, function(p2)
		return CFrame.Angles(vector3.X * p2, vector3.Y * p2, vector3.Z * p2)
	end, 4):andThen(function()
		p.Parent = nil
	end)
end

local function destroyDarkestHourZone(instance)
	local v = {}
	local v2 = {}
	local function breakPart(instance2, callback)
		if not instance2.Parent then
			return
		end

		table.insert(v, {
			part = instance2,
			parent = instance2.Parent,
			cframe = instance2.CFrame,
			transparency = instance2.Transparency,
			canCollide = instance2.CanCollide
		})

		table.insert(v2, callback(instance2))
	end

	local sideBreakage = instance:FindFirstChild("SideBreakage")
	local parts = sideBreakage and sideBreakage:FindFirstChild("Parts")
	local flingTo = sideBreakage and sideBreakage:FindFirstChild("FlingTo")

	if flingTo and flingTo:IsA("BasePart") then
		for _, v3 in getBaseParts(parts) do
			local vector3 = Vector3.new(math.random(-8, 8), math.random(-12, 0), math.random(-8, 8))
			breakPart(v3, function(p)
				return flingPart(p, flingTo.Position + vector3, -10, 5, 3.5)
			end)
		end
	end

	for _, v3 in getBreakageParts(instance:FindFirstChild("UnderBreakage")) do
		breakPart(v3, dropPart)
	end

	local parent = instance.Parent

	if not parent or #v == 0 then
		return
	end

	local resetCountChangedConnection = nil
	resetCountChangedConnection = parent:GetAttributeChangedSignal("ResetCount"):Connect(function()
		resetCountChangedConnection:Disconnect()

		for _, v3 in v2 do
			v3:cancel()
		end

		for _, v3 in v do
			local part = v3.part
			part.CFrame = v3.cframe
			part.Transparency = v3.transparency
			part.CanCollide = v3.canCollide

			if not part.Parent then
				part.Parent = v3.parent
			end
		end
	end)
end

local function floatInPhase2(object) -- 2 equivalent calls inferred from this helper
	if object.floating or object.Replicator:Get("Phase") ~= 2 then
		return
	end

	object.floating = true
	task.spawn(function()
		while not object.WalkTrack and object.Maid do
			task.wait()
		end

		if object.Maid then
			object:SetWalkAnimation("Float")
		end
	end)
end

local v = {
	name = "Walk",
	onEnter = function(object)
		floatInPhase2(object) -- inferred equivalent call

		for k, animation in object.animations do
			if k ~= "Walk" and k ~= "Death" then
				animation:Stop(0.35)
			end
		end

		local animations = object.Model:FindFirstChild("Animations")

		if animations and animations:FindFirstChild("Walk") then
			object:AdjustWalkSpeed()
		else
			object:playAnimation("Walk")
		end

		return { object }
	end
}

local v2 = {
	name = "Phase 2 Switch",
	onEnter = function(npc)
		npc:stopAllSounds()
		UmbraEffects.playSound("Phase1Death", npc.Model)

		for k, animation in npc.animations do
			if k ~= "Walk" and k ~= "Death" then
				animation:Stop(0.2)
			end
		end

		local v2 = npc:playAnimation("Phase 2 Switch", 0.2)
		local controller = v2 and v2.Controller

		if controller then
			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				if not controller.IsPlaying then
					heartbeatConnection:Disconnect()
				elseif controller.TimePosition + controller.Speed * dt * 2 >= controller.Length then
					controller:AdjustSpeed(0)
					heartbeatConnection:Disconnect()
				end
			end)
			npc.Maid:Mark(heartbeatConnection)
		end

		if npc.Replicator:Get("Phase") == 2 then
			floatInPhase2(npc) -- inferred equivalent call
		else
			local connection = nil
			connection = npc.Replicator:GetStateChangedSignal("Phase"):Connect(function()
				connection:Disconnect()
				local npc2 = npc

				if not npc2.floating then
					if npc2.Replicator:Get("Phase") ~= 2 then
						return
					end

					npc2.floating = true
					task.spawn(function()
						while not npc2.WalkTrack and npc2.Maid do
							task.wait()
						end

						if npc2.Maid then
							npc2:SetWalkAnimation("Float")
						end
					end)
				end
			end)
			npc.Maid:Mark(connection)
		end

		if VfxTimeline.find("Umbra/Phase 2 Switch") then
			VfxTimeline.play("Umbra/Phase 2 Switch", { npc = npc })
		end

		return { npc }
	end
}

local v3 = {
	name = "Idle",
	onEnter = function(object)
		object:playAnimation("Idle")
		return { object }
	end
}

local v4 = {
	name = "Curse Of Night",
	onEnter = function(p, p2)
		CurseOfNightEffects.play(p, p2)
		return { p }
	end
}

local v5 = {
	name = "Create Wormhole",
	onEnter = function(object, p)
		object:playAnimation("Create Wormhole")

		if p then
			object:Face(p.endPosition, TweenInfo.new(0.25), true)
			WormholeEffects.play(object, p)
		end

		return { object }
	end
}

local v6 = {
	name = "Shot of the Century",
	onEnter = function(npc, projectileData, p: number)
		npc:playAnimation("Shot of the Century")

		local v6 = VfxTimeline.play("Umbra/Shot of the Century", {
			npc = npc,
			projectileData = projectileData,
			duration = p + 1
		})

		local v7 = ShotOfTheCenturyEffects.startCharge(npc, p)
		local function fn()
			v6:Stop()
			v7()
		end
		npc.Maid:Mark(fn)

		return { npc, fn }
	end,
	onLeave = function(p, callback)
		p.Maid:Unmark(callback)
		callback()

		for _, v6 in { "Shot of the Century", "Shot of the Century Loop" } do
			local animation = p.animations[v6]

			if animation then
				animation:Stop(0.1)
			end
		end
	end
}

local v7 = {
	name = "Shot of the Century Fire",
	onEnter = function(npc, projectileData)
		npc:playAnimation("Shot of the Century Fire", 0.05)
		VfxTimeline.play("Umbra/Shot of the Century Fire", {
			npc = npc,
			projectileData = projectileData
		})

		ShotOfTheCenturyEffects.fire(npc, projectileData)

		return { npc }
	end
}

local v8 = {
	name = "Shot of the Century Interrupted",
	onEnter = function(npc)
		local v8 = npc:playAnimation("Shot of the Century Interrupted", 0.05)
		UmbraEffects.playSound("ShotOfTheCenturyFailedAttack", npc.Model)
		ShotOfTheCenturyEffects.tossArrow(npc, v8 and v8.Controller)
		VfxTimeline.play("Umbra/Shot of the Century Interrupted", { npc = npc })

		return { npc }
	end
}

local v9 = {
	name = "Super Nova",
	onEnter = function(object, p)
		object:playAnimation("Super Nova")

		if p then
			SuperNovaEffects.play(object, p)
		end

		return { object }
	end
}

local v10 = {
	name = "Moon Flurry",
	onEnter = function(object, list)
		if list and #list > 0 then
			local total = Vector3.new(0, 0, 0)

			for _, item in list do
				total += item.endPosition
			end

			object:Face(total / #list, TweenInfo.new(0.25), true)
			MoonFlurryEffects.play(object, list)
		end

		UmbraEffects.playSound("MoonFlurryMovement", object.Model)

		local v10 = object:playAnimation("Moon Flurry")
		local controller = v10 and v10.Controller

		if controller then
			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				if not controller.IsPlaying then
					heartbeatConnection:Disconnect()
				elseif controller.TimePosition + controller.Speed * dt * 2 >= controller.Length then
					heartbeatConnection:Disconnect()
					controller:AdjustSpeed(0)
					v10:Stop(0.3)
				end
			end)
			object.Maid:Mark(heartbeatConnection)
		end

		return { object }
	end
}

local v11 = {
	name = "Darkest Hour",
	onEnter = function(object, p: number?, p2: number?)
		local darkestHour = object.Stats.Moveset["Darkest Hour"]
		local v11 = p2 or darkestHour.WarningDuration
		local v12 = p and getDarkestHourZone(p)

		local v13 = object:playAnimation("Darkest Hour")
		UmbraEffects.playSound("DarkestHourMainAttack", object.Model)

		if not v12 then
			return { object }
		end

		local highlight = v12:FindFirstChild("Highlight")

		local highlight2 = highlight and highlight:FindFirstChildWhichIsA("Highlight", true)
		local baseParts = getBaseParts(highlight)

		if highlight2 then
			highlight2.Enabled = true
		end

		for _, basePart in baseParts do
			basePart.Material = Enum.Material.Glass
		end

		local parent = v12.Parent
		local resetCount = parent and parent:GetAttribute("ResetCount")
		local function isCurrentMatch() -- 1 equivalent call inferred from this helper
			return parent ~= nil and v12:IsDescendantOf(workspace) and parent:GetAttribute("ResetCount") == resetCount
		end

		local total = 0

		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			total += dt * GameState.TimeScale
			local v14 = math.sin(total * 8) * 0.5 + 0.5

			if highlight2 then
				highlight2.FillTransparency = v14 * 0.55 + 0.35
			end
		end)

		local flag = false
		local function endWarning() -- 1 equivalent call inferred from this helper
			if flag then
				return
			end

			flag = true
			renderSteppedConnection:Disconnect()

			if highlight2 then
				highlight2.Enabled = false
			end

			for _, basePart in baseParts do
				basePart.Material = Enum.Material.SmoothPlastic
			end
		end

		local resetCountChangedConnection = parent
			and parent:GetAttributeChangedSignal("ResetCount"):Connect(endWarning)

		DarkestHourEffects.play(
			object,
			v12,
			baseParts,
			v11,
			darkestHour.StrikeCount,
			v13 and v13.Controller,
			isCurrentMatch,
			function()
				if resetCountChangedConnection then
					resetCountChangedConnection:Disconnect()
				end

				endWarning() -- inferred equivalent call

				if not isCurrentMatch() then -- inferred equivalent call
					return
				end

				Shaker:Shake({ 4, 14, 0, 1.5 }, 0.3, 1.5)
				destroyDarkestHourZone(v12)
			end
		)

		return { object }
	end
}

local v12 = {
	name = "Rain Of Arrows",
	onEnter = function(p, vector3: Vector3, vector3_2: Vector3, p2: number?)
		RainOfArrowsEffects.play(p, vector3, vector3_2, p2)
		return { p }
	end
}

local v13 = {
	name = "Weighted Chains",
	onEnter = function(npc, endPositions, p)
		npc:playAnimation("Weighted Chains")
		VfxTimeline.play("Umbra/Weighted Chains", { npc = npc, endPositions = endPositions })

		WeightedChainsEffects.play(npc, endPositions, p)

		return { npc }
	end
}

local v14 = {
	name = "Death",
	onEnter = function(object)
		object:stopAllAnimations()
		object:stopAllSounds()
		UmbraEffects.playSound(
			GameState.Difficulty == "Act4Easy" and "DeathEasy" or "DeathHard",
			object.Model:GetPivot().Position
		)

		object:playAnimation("Death")
		return { object }
	end
}

return function(_)
	return {
		v,
		v3,
		v2,
		v5,
		v6,
		v7,
		v8,
		v10,
		v9,
		v11,
		v14,
		v12,
		v13,
		v4
	}
end