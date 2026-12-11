local UIScale = {}

local CurrentCamera = workspace.CurrentCamera

local v = 1

local v2 = {}

local function applyScale(p, min: number, max: number) -- 2 equivalent calls inferred from this helper
	p.Scale = math.clamp(v, min, max)
end

local function updateScale()
	local x = CurrentCamera.ViewportSize.X
	local y = CurrentCamera.ViewportSize.Y
	local v3

	if y < x then
		v3 = 1 / 720 * y
	else
		v3 = 1 / 720 * x
	end

	v = v3

	for k, v4 in v2 do
		applyScale(k, v4[1], v4[2]) -- inferred equivalent call
	end
end

updateScale()

CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

function UIScale.Register(instance, value: number?, value2: number?)
	local v3 = value or 0
	local v4 = value2 or 1e999
	applyScale(instance, v3, v4) -- inferred equivalent call
	v2[instance] = { v3, v4 }

	instance.Destroying:Connect(function()
		UIScale.Remove(instance)
	end)
end

function UIScale.Remove(p)
	v2[p] = nil
end

return UIScale