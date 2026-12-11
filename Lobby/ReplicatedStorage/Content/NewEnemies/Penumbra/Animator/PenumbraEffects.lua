local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local PenumbraEffects = {}

local function getTransparencySequences(folder)
	local transparenciesByEffect = {}

	for _, effect in folder:GetDescendants() do
		if not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail")) then
			continue
		end

		transparenciesByEffect[effect] = effect.Transparency
	end

	return transparenciesByEffect
end

local function setFade(transparencies, value: number)
	local v = (math.clamp)(value, 0, 1)

	for k, item in transparencies do
		if not k.Parent then
			continue
		end

		local numberSequenceKeypoints = table.create(#item.Keypoints)

		for k2, keypoint in item.Keypoints do
			numberSequenceKeypoints[k2] = NumberSequenceKeypoint.new(
				keypoint.Time,
				math.lerp(keypoint.Value, 1, v),
				keypoint.Envelope * (1 - v)
			)
		end

		k.Transparency = NumberSequence.new(numberSequenceKeypoints)
	end
end

local function tween(state, flag: boolean, value: number?, callback)
	if not state.ScaleTarget.Parent then
		return
	end

	EmitterManager.toggle(state.Container, flag)
	local scale = state.ScaleTarget:GetScale()
	local fade = state.Fade
	local v = not flag and 0.001 or state.FinalScale
	local v2 = flag and 0 or 1
	local scaleTarget = state.ScaleTarget

	local quint = Enum.EasingStyle.Quint
	local v3

	if flag then
		v3 = Enum.EasingDirection.Out
	else
		v3 = Enum.EasingDirection.In
	end

	NewTween(scaleTarget, TweenInfo.new(value or 0.6, quint, v3), function(p)
		state.ScaleTarget:ScaleTo((math.lerp(scale, v, p)))
		state.Fade = math.lerp(fade, v2, p)
		setFade(state.Transparencies, state.Fade)
	end, callback and function()
		task.defer(callback)
	end or nil)
end

function PenumbraEffects:create(p, p2: number?)
	local v

	if self:IsA("Model") then
		v = self
	else
		v = Instance.new("Model")
		v.Name = self.Name
		self.Parent = v
		v.PrimaryPart = self
	end

	for _, part in v:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanQuery = false
		end
	end

	local scaleTarget = p or v
	local v2 = {
		Container = v,
		FinalScale = p2 or scaleTarget:GetScale(),
		Fade = 1,
		ScaleTarget = scaleTarget,
		Transparencies = getTransparencySequences(v)
	}

	setFade(v2.Transparencies, 1)
	scaleTarget:ScaleTo(0.001)
	v.Parent = workspace.CurrentCamera
	return v2
end

function PenumbraEffects.place(instance, position: Vector3, p, p2: number?)
	instance:PivotTo(CFrame.new(position))
	return PenumbraEffects.create(instance, p, p2)
end

function PenumbraEffects.show(p, p2: number?)
	tween(p, true, p2, nil)
end

function PenumbraEffects.hide(p, p2: number?)
	tween(p, false, p2, function()
		p.Container:Destroy()
	end)
end

function PenumbraEffects.play(p, p2: number)
	local v = math.min(0.6, p2 / 2)
	PenumbraEffects.show(p, v)
	TimescaleUtilities.Delay(math.max(p2 - v, 0), function()
		PenumbraEffects.hide(p, v)
	end)
end

function PenumbraEffects.positionOnGround(model, vector3: Vector3, cframe: CFrame, raycastParams, value: number?)
	local raycastResult = workspace:Raycast(vector3, -Vector3.new(0, 100, 0), raycastParams)
	local y = raycastResult and raycastResult.Position.Y or vector3.Y
	model:PivotTo(CFrame.new(vector3) * cframe)
	local v, v2

	if model:IsA("Model") then
		v, v2 = model:GetBoundingBox()
	else
		v = model.CFrame
		v2 = model.Size
	end

	local v3 = math.abs(v.XVector.Y) * v2.X / 2 + math.abs(v.YVector.Y) * v2.Y / 2 + math.abs(v.ZVector.Y) * v2.Z / 2
	model:PivotTo(model:GetPivot() + Vector3.new(0, 1, 0) * (y - (v.Position.Y - v3) + (value or 0)))
end

return PenumbraEffects