local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local FlagDecay = require(ReplicatedStorage.Client.Interfaces.Game.Components.FlagDecay)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local Assets = ReplicatedStorage.Assets
local CurrentCamera = workspace.CurrentCamera
local DamageFlag = Assets.Effects.Client.DamageFlag

local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local createElement = React.createElement
local v = nil
local renderSteppedConnection = nil
local v2 = {}

local function map(k, _) -- 1 equivalent call inferred from this helper
	local p = v2[k].p
	return CFrame.new() * CFrame.Angles(p.X, p.Y, p.Z)
end

local function updateBones() -- 1 equivalent call inferred from this helper
	for k, _ in pairs(v2) do
		k.Transform = map(k) -- inferred equivalent call
	end
end

local function createPlacementRig()
	local clone = DamageFlag:Clone()
	clone.Parent = CurrentCamera

	local bone = clone:WaitForChild("Pole"):FindFirstChildOfClass("Bone")

	while bone do
		if bone.Name ~= "FlagBone" and bone.Name ~= "Bone" then
			v2[bone] = SpringClass.new(Vector3.new(), 0.35, 12)
		end

		bone = bone:FindFirstChildOfClass("Bone")
	end

	return clone
end

local function cleanPlacementRig() -- 2 equivalent calls inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if v then
		v:Destroy()
		v = nil
	end

	table.clear(v2)
end

local function flagToCursor() -- 1 equivalent call inferred from this helper
	local v3 = PathPlacementCursorController.CurrentPosition

	local function updatePos()
		local currentPosition = PathPlacementCursorController.CurrentPosition

		if currentPosition then
			local v4 = v3 - currentPosition
			local v5 = Vector3.new(math.rad(v4.Z), 0, -math.rad(v4.X)) * 10

			for _, v6 in pairs(v2) do
				v6.v += v5
			end

			v:PivotTo(CFrame.new(currentPosition))
			v3 = currentPosition
		end
	end

	renderSteppedConnection = RunService.RenderStepped:Connect(function(_)
		updatePos()
		updateBones() -- inferred equivalent call
	end)
end

local function flagIntro() -- 1 equivalent call inferred from this helper
	for _, v3 in pairs(v2) do
		v3.p = Vector3.new(-0.7853982, 0, 0)
		v3.v = Vector3.new(1.0471976, 0, 0)
	end
end

local function animateFlag(instance) -- 2 equivalent calls inferred from this helper
	local attachment1 = instance:WaitForChild("Flag").Attachment1
	local parent = attachment1.Parent
	local parent2 = parent.Parent
	local a0 = parent2.Parent.a0
	local v3 = 0

	local renderSteppedConnection2 = nil
	local function stepFlag(p: number)
		if instance.Parent == nil then
			renderSteppedConnection2:Disconnect()
			return
		end

		local vector3 = Vector3.new(0, math.sin(v3 * 6) * 30, 0)
		local v4 = -(math.sin(v3 * 6 - 1.5707963267948966) + 1) / 5
		local v5 = math.sin(v3 * 6 / 2) / 5
		local v6 = math.sin(v3 * 6 / 3) / 10
		a0.Orientation = vector3
		attachment1.Orientation = vector3
		parent.WorldCFrame = parent2.WorldCFrame * CFrame.new(v4, v6, v5)
		v3 = (v3 + p) % 6.283185307179586
	end
	renderSteppedConnection2 = RunService.RenderStepped:Connect(stepFlag)
end

local function createFlag(_, context)
	local clone = DamageFlag:Clone()
	clone.Parent = workspace.Consumables
	clone:PivotTo(CFrame.new(context.position))
	animateFlag(clone) -- inferred equivalent call
	local range = clone.Range
	range.SurfaceGui.Enabled = true
	range.Size = Vector3.new(0.1, 0.1, 0.05)
	TweenService:Create(range, TweenInfo.new(1.5, Enum2.EasingStyle.Exponential, Enum2.EasingDirection.Out), {
		Size = Vector3.new(context.radius * 2, 0.1, context.radius * 2)
	}):Play()

	return clone
end

local Animator = {}

function Animator.OnUse(p)
	return TypedPromise.new(function(callback, _, callback2)
		local context = p.Context
		cleanPlacementRig() -- inferred equivalent call
		local replicator = p.Replicator
		local flag = createFlag(replicator, context)
		flag.Particles.Poof:Play()
		flag.Particles.Particle.Smoke:Emit(30)
		flag.Particles.Place:Play()

		local element = createElement(FlagDecay, {
			ownerId = context.playerId,
			adornee = flag:WaitForChild("Pole"),
			timeLeft = replicator.State.TimeLeft,
			lifeTime = replicator.State.LifeTime,
			color3 = Color3.fromRGB(255, 0, 0),
			replicator = replicator
		})

		local create = Create("ScreenGui", {
			Name = "DamageFlag",
			ResetOnSpawn = false,
			Parent = PlayerGui
		})

		local root = ReactRoblox.createRoot(create)
		root:render(element)

		local function cleanUp() -- 2 equivalent calls inferred from this helper
			root:render(nil)
			create:Destroy()
			flag:Destroy()
		end

		replicator.Folder.Destroying:Connect(function()
			local particles = flag.Particles
			particles.Parent = workspace.CurrentCamera
			particles.Smoke:Emit(50)
			particles.Poof:Play()

			TimescaleUtilities.Delay(3, function()
				particles:Destroy()
			end)
			cleanUp() -- inferred equivalent call
			callback()
		end)

		callback2(function()
			cleanUp() -- inferred equivalent call
		end)
	end)
end

function Animator.OnEquip(p)
	return TypedPromise.new(function(callback, _, _)
		if p.Executor ~= Players.LocalPlayer then
			return
		end

		v = createPlacementRig()
		v.Particles.Equip:Play()
		flagIntro() -- inferred equivalent call
		animateFlag(v) -- inferred equivalent call
		flagToCursor() -- inferred equivalent call
		callback(true)
	end)
end

function Animator.OnUnequip(p)
	return TypedPromise.new(function(callback)
		if p.Executor ~= Players.LocalPlayer then
			return
		end

		cleanPlacementRig() -- inferred equivalent call
		callback(true)
	end)
end

return Animator