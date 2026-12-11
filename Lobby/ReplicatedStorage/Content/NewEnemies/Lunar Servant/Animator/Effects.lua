local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local EmitterUtil = require(ReplicatedStorage.Shared.Modules.EmitterUtil)
local Geometry = require(script.Parent.Parent.Geometry)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local color = Color3.fromRGB(170, 120, 255)

local v = { 0.25, 10, 0, 0.3 }

local Effects = {}

local function burst(clone, position: Vector3, p: number) -- 2 equivalent calls inferred from this helper
	clone:PivotTo(CFrame.new(position))
	clone.Parent = workspace.Trash
	EmitterManager.manualEmit(clone)
	TimescaleUtilities.CleanUp(clone, p)
end

local function fadeBeams(folder)
	local transparenciesByBeam = {}

	for _, beam in { folder, unpack(folder:GetDescendants()) } do
		if beam:IsA("Beam") then
			transparenciesByBeam[beam] = beam.Transparency
		end
	end

	NewTween(folder, TweenInfo.new(0.6), function(p)
		for k, v2 in transparenciesByBeam do
			local numberSequenceKeypoints = {}

			for k2, keypoint in v2.Keypoints do
				numberSequenceKeypoints[k2] = NumberSequenceKeypoint.new(
					keypoint.Time,
					keypoint.Value + (1 - keypoint.Value) * p,
					keypoint.Envelope
				)
			end

			k.Transparency = NumberSequence.new(numberSequenceKeypoints)
		end
	end)
end

local function release(p, p2: number) -- 4 equivalent calls inferred from this helper
	EmitterManager.toggle(p, false, "ParticleEmitter")
	EmitterManager.toggle(p, false, "Trail")
	fadeBeams(p)
	TimescaleUtilities.CleanUp(p, p2)
end

function Effects.staffFlight(p, callback)
	local clone = table.clone(p)
	clone.origin = callback(p.origin)
	clone.bounces = table.clone(p.bounces)

	for k, bounce in clone.bounces do
		clone.bounces[k] = callback(bounce)
	end

	return clone
end

function Effects.flightPoint(p, p2: number)
	local leg, v2, v3 = Geometry.leg(p, p2)
	return leg:Lerp(v2, v3) + Vector3.new(0, 1, 0) * (math.sin(v3 * 3.141592653589793) * 1.5)
end

function Effects.telegraph(instance, instance2, p)
	local lunarServantTelegraph = Instance.new("Folder")
	lunarServantTelegraph.Name = "LunarServantTelegraph"

	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.CFrame = CFrame.identity
	part.Parent = lunarServantTelegraph

	local function attach(vector3: Vector3, unit: Vector3) -- 2 equivalent calls inferred from this helper
		local attachment = Instance.new("Attachment")
		attachment.CFrame = CFrame.fromMatrix(vector3, Vector3.new(0, 1, 0), unit)
		attachment.Parent = part
		return attachment
	end

	local v2 = p.origin
	local v3 = {}

	for _, position in p.bounces do
		local unit = (position - v2):Cross(Vector3.new(0, 1, 0)).Unit
		local clone = instance2:Clone()
		clone.Attachment0 = attach(v2, unit) -- inferred equivalent call
		clone.Attachment1 = attach(position, unit) -- inferred equivalent call
		clone.CurveSize0 = 0
		clone.CurveSize1 = 0
		clone.Enabled = true
		clone.Parent = lunarServantTelegraph

		local clone2 = instance:Clone()
		clone2.LS_Staff:Destroy()
		clone2:ScaleTo(0.35)
		clone2:PivotTo(CFrame.new(position))
		clone2.Parent = lunarServantTelegraph
		EmitterManager.toggle(clone2, true)

		table.insert(v3, { path = clone, marker = clone2 })
		v2 = position
	end

	lunarServantTelegraph.Parent = workspace.Trash

	return {
		Clear = function(_, p2: number)
			local v4 = v3[p2]
			fadeBeams(v4.path)
			release(v4.marker, 2.5) -- inferred equivalent call
		end,
		Destroy = function()
			release(lunarServantTelegraph, 2.5) -- inferred equivalent call
		end
	}
end

function Effects.staff(instance, p)
	local clone = instance:Clone()
	clone:ScaleTo(0.65)
	clone.Parent = workspace.Trash
	EmitterManager.toggle(clone, true)

	return {
		Step = function(self, p2: number)
			clone:PivotTo(CFrame.new(Effects.flightPoint(p, p2)) * CFrame.Angles(0, p2 * 25.132741228718345, 0))
		end,
		Release = function()
			clone.LS_Staff.Transparency = 1
			release(clone, 2.5) -- inferred equivalent call
		end,
		Destroy = function()
			clone:Destroy()
		end
	}
end

function Effects.strike(instance, position: Vector3)
	local clone = instance:Clone()
	clone.LS_Staff:Destroy()
	clone:ScaleTo(0.6)
	burst(clone, position, 2.5) -- inferred equivalent call
end

function Effects.portal(instance, position: Vector3, list, p: number, p2: number)
	local clone = instance:Clone()
	clone:PivotTo(CFrame.new(position))
	clone.Parent = workspace.Trash
	EmitterManager.toggle(clone, true)

	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Range = 16
	pointLight.Brightness = 0
	pointLight.Parent = clone

	local v2 = false
	local count = 0
	local v3 = {
		Step = function(self, p3: number)
			if p3 < p2 then
				pointLight.Brightness = p3 / p2 * 1
			elseif not v2 then
				v2 = true
				EmitterManager.manualEmit(clone)
				pointLight.Brightness = 6

				TweenService:Create(pointLight, TweenInfo.new(0.6), { Brightness = 1 }):Play()
			end

			while count < #list and Geometry.spawnTime(p2, p, count + 1) <= p3 do
				count += 1
				local clone2 = instance:Clone()
				EmitterUtil:scaleEmitter(clone2, 0.5)
				burst(clone2, list[count], 5) -- inferred equivalent call
				Shaker:Shake(v, 0.15, 0.15, { position = list[count], radius = 100 })
			end
		end,
		Destroy = function()
			TweenService:Create(pointLight, TweenInfo.new(0.6), { Brightness = 0 }):Play()
			release(clone, 5) -- inferred equivalent call
		end
	}

	v3:Step(0)
	return v3
end

return Effects