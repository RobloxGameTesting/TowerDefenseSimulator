local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local InstancePool = require(ReplicatedStorage.Shared.Modules.InstancePool)
require(ReplicatedStorage.Shared.Modules.Maid)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local v = {}
local v2 = {}

local function prepare(part, p)
	local v3 = { parts = {}, effects = {} }

	local function addPart(p2) -- 2 equivalent calls inferred from this helper
		p2.Anchored = p2 == p
		p2.CanCollide = false
		p2.CanQuery = false
		p2.CanTouch = false
		p2.CastShadow = false
		table.insert(v3.parts, p2)
	end

	if part:IsA("BasePart") then
		addPart(part) -- inferred equivalent call
	end

	for _, descendant in part:GetDescendants() do
		if descendant:IsA("BasePart") then
			addPart(descendant) -- inferred equivalent call
		elseif descendant:IsA("Trail") or descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
			table.insert(v3.effects, descendant)
		end
	end

	return v3
end

return {
	Fire = function(data)
		if SettingsController.Game:Get("Bullet Trails") == false then
			return nil
		end

		local template = data.template

		if
			not (template:IsA("BasePart") or template:IsA("Model"))
			or template:IsA("Model") and not template.PrimaryPart
			or data.duration <= 0
			or data.duration ~= data.duration
			or data.duration == 1e999
			or (data.goal - data.start).Magnitude <= 0
		then
			return nil
		end

		local v3 = nil
		local instance, v4, v5

		if data.decay == nil then
			v3 = v[template]

			if not v3 then
				v3 = InstancePool.new(template, nil, workspace.CurrentCamera or workspace)
				v[template] = v3
			end

			instance = v3:Get()

			if instance:IsA("BasePart") then
				v4 = instance
			else
				v4 = instance.PrimaryPart
			end

			v5 = v2[instance]

			if not v5 then
				v5 = prepare(instance, v4)
				v2[instance] = v5
			end
		else
			instance = template:Clone()

			if instance:IsA("BasePart") then
				v4 = instance
			else
				v4 = instance.PrimaryPart
			end

			v5 = prepare(instance, v4)

			if instance:IsA("BasePart") then
				instance.Transparency = 0
			end

			for _, effect in v5.effects do
				effect.Enabled = true
			end
		end

		local cframe = CFrame.lookAt(data.start, data.goal) * (data.rotation or CFrame.identity)
		local cframe2 = cframe + (data.goal - data.start)

		if instance:IsA("Model") then
			instance:PivotTo(cframe * v4.PivotOffset)
		else
			v4.CFrame = cframe
		end

		if data.decay ~= nil then
			instance.Parent = workspace.CurrentCamera or workspace
		end

		local tween = TweenService:Create(v4, TweenInfo.new(data.duration, Enum.EasingStyle.Linear), {
			CFrame = cframe2
		})

		tween.Event = Enum2.TweenPriority.RenderStepped
		local completedConnection = nil
		local flag = false
		local function cleanup()
			if flag then
				return
			end

			flag = true
			completedConnection:Disconnect()
			tween:Cancel()

			if v3 then
				task.defer(function()
					v3:Return(instance)
				end)
				return
			end

			for _, part in v5.parts do
				part.Transparency = 1
			end

			for _, effect in v5.effects do
				effect.Enabled = false
			end

			Debris:AddItem(instance, data.decay)
		end

		local maid = data.maid
		completedConnection = tween.Completed:Once(function()
			if maid then
				maid:Unmark(cleanup)
			end

			cleanup()
		end)

		if maid then
			maid:Mark(cleanup)
		end

		tween:Play()
		return instance
	end
}