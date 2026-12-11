local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local UIParticle = require(ReplicatedStorage.Shared.UI.Components.UIParticle)

local useEffect = React.useEffect
local createElement = React.createElement
local useRef = React.useRef
local useMemo = React.useMemo
local memo = React.memo

local v = {}

local function defaultAssign(p: string) -- 15 equivalent calls inferred from this helper
	return function(p2, p3)
		p2[p] = p3
	end
end

local v2 = {
	enabled = defaultAssign("Enabled"), -- inferred equivalent call
	rate = defaultAssign("Rate"), -- inferred equivalent call
	drag = defaultAssign("Drag"), -- inferred equivalent call
	color = defaultAssign("Color"), -- inferred equivalent call
	transparency = defaultAssign("Transparency"), -- inferred equivalent call
	size = function(self, p)
		self.Size = { X = p, Y = p }
	end,
	zOffset = defaultAssign("ZOffset"), -- inferred equivalent call
	speed = function(self, ySpeed)
		self.xSpeed = NumberRange.new(0, 0)
		self.ySpeed = ySpeed
	end,
	spreadAngle = defaultAssign("SpreadAngle"), -- inferred equivalent call
	rotSpeed = defaultAssign("RotSpeed"), -- inferred equivalent call
	lifeTime = defaultAssign("Lifetime"), -- inferred equivalent call
	acceleration = defaultAssign("Acceleration"), -- inferred equivalent call
	rotation = defaultAssign("Rotation"), -- inferred equivalent call
	lockedToGui = defaultAssign("LockedToGui"), -- inferred equivalent call
	flipbookMode = defaultAssign("FlipbookMode"), -- inferred equivalent call
	flipbookFrameRate = defaultAssign("FlipbookFramerate"), -- inferred equivalent call
	unitMultiplier = defaultAssign("UnitMultiplier"), -- inferred equivalent call
	point = function(self, flag: boolean)
		self.EmitterMode = flag and "Point" or "Fill"
	end
}

RunService:UnbindFromRenderStep("UPDATE_REACT_EMITTERS")
RunService:BindToRenderStep("UPDATE_REACT_EMITTERS", Enum.RenderPriority.Last.Value, function(p)
	for k in pairs(v) do
		k:Step(p)
	end
end)

local function ParticleEmitter(p)
	local ref = useRef()
	local v3 = useRef()

	local v4 = useMemo(function()
		local particle = Instance.new("ImageLabel")

		particle.Name = "Particle"
		particle.Size = UDim2.fromOffset(1, 1)
		particle.Image = ""
		particle.BackgroundTransparency = 1
		particle.Visible = false

		return particle
	end, {})

	useEffect(function()
		return function()
			v4:Destroy()
		end
	end, {})

	useEffect(function()
		if not ref and ref.current then
			return
		end

		if v3.current then
			v[v3.current] = nil
			v3.current:Destroy()
		end

		local current = UIParticle.new(ref.current, v4, p.unitMultiplier)
		current.EmitterMode = "Fill"
		current.UnitMultiplier = 0.1

		v3.current = current
		v[current] = true

		return function()
			current:Destroy()
			v[current] = nil

			if v3.current == current then
				v3.current = nil
			end
		end
	end, { ref })

	useEffect(function()
		local current = v3.current

		if not current then
			return
		end

		for k, v5 in p do
			if v2[k] then
				v2[k](current, v5)
			end
		end

		if p.texture then
			current.Element.Image = p.texture
		end
	end)

	return createElement("Frame", {
		Size = p.Size or UDim2.fromScale(1, 1),
		Position = p.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = p.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ref = ref
	})
end

return memo(ParticleEmitter)