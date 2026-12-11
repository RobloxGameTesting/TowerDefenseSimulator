local CameraShakeInstance = {}
CameraShakeInstance.__index = CameraShakeInstance

local newVector3 = Vector3.new
local noise = math.noise

CameraShakeInstance.CameraShakeState = { FadingIn = 0, FadingOut = 1, Sustained = 2, Inactive = 3 }

function CameraShakeInstance.new(magnitude, value, p, p2)
	local fadeInDuration = p == nil and 0 or p

	local fadeOutDuration = p2 == nil and 0 or p2

	assert(type(magnitude) == "number", "Magnitude must be a number")
	assert(type(value) == "number", "Roughness must be a number")
	assert(type(fadeInDuration) == "number", "FadeInTime must be a number")
	assert(type(fadeOutDuration) == "number", "FadeOutTime must be a number")

	return (setmetatable({
		Magnitude = magnitude,
		Roughness = value,
		PositionInfluence = newVector3(),
		RotationInfluence = newVector3(),
		DeleteOnInactive = true,
		WorldData = nil,
		roughMod = 1,
		magnMod = 1,
		fadeOutDuration = fadeOutDuration,
		fadeInDuration = fadeInDuration,
		sustain = fadeInDuration > 0,
		currentFadeTime = fadeInDuration > 0 and 0 or 1,
		tick = Random.new():NextNumber(-100, 100),
		_camShakeInstance = true
	}, CameraShakeInstance))
end

function CameraShakeInstance:UpdateShake(p)
	local tick = self.tick
	local currentFadeTime = self.currentFadeTime

	local v = Vector3.new(1, 1, 1)
	local vector3 = newVector3(noise(tick, 0) * 0.5, noise(0, tick) * 0.5, noise(tick, tick) * 0.5)
	local v2 = 1

	if self.fadeInDuration > 0 and self.sustain then
		if currentFadeTime < 1 then
			currentFadeTime += p / self.fadeInDuration
		elseif self.fadeOutDuration > 0 then
			self.sustain = false
		end
	end

	if not self.sustain then
		currentFadeTime -= p / self.fadeOutDuration
	end

	if self.sustain then
		self.tick = tick + p * self.Roughness * self.roughMod
	else
		self.tick = tick + p * self.Roughness * self.roughMod * currentFadeTime
	end

	if self.WorldData then
		local position = self.WorldData.position
		local part = self.WorldData.part

		if part then
			position = if part.Parent then part.Position else nil
		end

		local currentCamera = workspace.CurrentCamera

		if currentCamera and position then
			local v3 = currentCamera.CFrame.Position - position
			local magnitude = v3.Magnitude

			v = not (magnitude > 0) and Vector3.new(1, 1, 1) or v3 / magnitude

			if magnitude < self.WorldData.radius then
				v2 = 1 - (1 - (1 - magnitude / self.WorldData.radius)) ^ 2
			else
				v2 = 0
			end
		else
			v2 = 0
		end
	end

	self.currentFadeTime = currentFadeTime

	return vector3 * self.Magnitude * self.magnMod * currentFadeTime * v * v2
end

function CameraShakeInstance:StartFadeOut(fadeOutDuration)
	if fadeOutDuration == 0 then
		self.currentFadeTime = 0
	end

	self.fadeOutDuration = fadeOutDuration
	self.fadeInDuration = 0
	self.sustain = false
end

function CameraShakeInstance:StartFadeIn(p)
	if p == 0 then
		self.currentFadeTime = 1
	end

	self.fadeInDuration = p or self.fadeInDuration
	self.fadeOutDuration = 0
	self.sustain = true
end

function CameraShakeInstance.GetScaleRoughness(p)
	return p.roughMod
end

function CameraShakeInstance:SetScaleRoughness(roughMod)
	self.roughMod = roughMod
end

function CameraShakeInstance.GetScaleMagnitude(p)
	return p.magnMod
end

function CameraShakeInstance:SetScaleMagnitude(magnMod)
	self.magnMod = magnMod
end

function CameraShakeInstance.GetNormalizedFadeTime(p)
	return p.currentFadeTime
end

function CameraShakeInstance:IsShaking()
	return self.currentFadeTime > 0 or self.sustain
end

function CameraShakeInstance:IsFadingOut(): boolean
	return not self.sustain and self.currentFadeTime > 0
end

function CameraShakeInstance:IsFadingIn()
	return self.currentFadeTime < 1 and self.sustain and self.fadeInDuration > 0
end

function CameraShakeInstance:GetState()
	if self:IsFadingIn() then
		return CameraShakeInstance.CameraShakeState.FadingIn
	end

	if self:IsFadingOut() then
		return CameraShakeInstance.CameraShakeState.FadingOut
	end

	if self:IsShaking() then
		return CameraShakeInstance.CameraShakeState.Sustained
	end

	return CameraShakeInstance.CameraShakeState.Inactive
end

return CameraShakeInstance