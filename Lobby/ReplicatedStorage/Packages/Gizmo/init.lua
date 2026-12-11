local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Terrain = workspace:WaitForChild("Terrain")
local terrain = workspace:FindFirstChild("Terrain")

assert(Terrain, "No terrain object found under workspace")
assert(terrain, "No target parent found.")

local aotWireframeHandle = terrain:FindFirstChild("AOTGizmoAdornment")
local wireframeHandle = terrain:FindFirstChild("GizmoAdornment")

if not aotWireframeHandle then
	aotWireframeHandle = Instance.new("WireframeHandleAdornment")
	aotWireframeHandle.Adornee = Terrain
	aotWireframeHandle.ZIndex = 1
	aotWireframeHandle.AlwaysOnTop = true
	aotWireframeHandle.Name = "AOTGizmoAdornment"
	aotWireframeHandle.Parent = terrain
end

if not wireframeHandle then
	wireframeHandle = Instance.new("WireframeHandleAdornment")
	wireframeHandle.Adornee = Terrain
	wireframeHandle.ZIndex = 1
	wireframeHandle.AlwaysOnTop = false
	wireframeHandle.Name = "GizmoAdornment"
	wireframeHandle.Parent = terrain
end

local Gizmos = script:WaitForChild("Gizmos")

local v = {}
local v2 = {}
local v3 = {}
local v4 = {}
local v5 = { AlwaysOnTop = true, Color3 = Color3.fromRGB(13, 105, 172), Transparency = 0 }
local v6 = {}

local flag = false

local function Retain(p, p2)
	table.insert(v2, { p, p2 })
end

local function Register(p)
	p.Parent = terrain
	table.insert(v, p)
end

local function Release(instance) -- 1 equivalent call inferred from this helper
	local className = instance.ClassName

	if not v6[className] then
		v6[className] = {}
	end

	instance:Remove()
	table.insert(v6[className], instance)
end

local function Request(className)
	if not v6[className] then
		return Instance.new(className)
	end

	local v7 = table.remove(v6[className])

	if v7 then
		return v7
	end

	return Instance.new(className)
end

local function Lerp(value, p, p2) -- 1 equivalent call inferred from this helper
	return value + (p - value) * p2
end

local function deepCopy(items)
	local result = {}

	for k, item in pairs(items) do
		if type(item) == "table" then
			item = deepCopy(item)
		end

		result[k] = item
	end

	return result
end

local Gizmo = {
	Enabled = true,
	ActiveRays = 0,
	ActiveInstances = 0,
	Styles = { Color = "Color3", Transparency = "Transparency", AlwaysOnTop = "AlwaysOnTop" },
	AOTWireframeHandle = aotWireframeHandle,
	WireframeHandle = wireframeHandle
}

function Gizmo.GetPoolSize()
	local poolSize = 0

	for _, v7 in v6 do
		poolSize += #v7
	end

	return poolSize
end

function Gizmo.PushProperty(p, p2)
	v5[p] = p2

	if p == "AlwaysOnTop" then
		return
	end

	pcall(function()
		aotWireframeHandle[p] = p2
		wireframeHandle[p] = p2
	end)
end

function Gizmo.PopProperty(p)
	if v5[p] then
		return v5[p]
	end

	return aotWireframeHandle[p]
end

function Gizmo.SetStyle(p, value, p2)
	if p ~= nil and typeof(p) == "Color3" then
		Gizmo.PushProperty("Color3", p)
	end

	if value ~= nil and typeof(value) == "number" then
		Gizmo.PushProperty("Transparency", value)
	end

	if p2 ~= nil and typeof(p2) == "boolean" then
		Gizmo.PushProperty("AlwaysOnTop", p2)
	end
end

function Gizmo.DoCleaning()
	aotWireframeHandle:Clear()
	wireframeHandle:Clear()

	for _, v7 in v do
		Release(v7) -- inferred equivalent call
	end

	v = {}

	Gizmo.ActiveRays = 0
	Gizmo.ActiveInstances = 0
end

function Gizmo.ScheduleCleaning()
	if flag then
		return
	end

	flag = true

	task.delay(0, function()
		Gizmo.DoCleaning()

		flag = false
	end)
end

function Gizmo.AddDebrisInSeconds(p: number, p2)
	table.insert(v3, { "Seconds", p, os.clock(), p2 })
end

function Gizmo.AddDebrisInFrames(p: number, p2)
	table.insert(v3, { "Frames", p, 0, p2 })
end

function Gizmo.TweenProperties(p_Properties, goal, tweenInfo)
	local v7 = {
		p_Properties = p_Properties,
		Properties = deepCopy(p_Properties),
		Goal = goal,
		TweenInfo = tweenInfo,
		Time = 0
	}

	v4[v7] = true

	return function()
		v4[v7] = nil
	end
end

function Gizmo.Init()
	RunService.RenderStepped:Connect(function(dt)
		if Gizmo.Enabled then
			if not terrain:FindFirstChild("AOTGizmoAdornment") then
				aotWireframeHandle = Instance.new("WireframeHandleAdornment")
				aotWireframeHandle.Adornee = Terrain
				aotWireframeHandle.ZIndex = 1
				aotWireframeHandle.AlwaysOnTop = true
				aotWireframeHandle.Name = "AOTGizmoAdornment"
				aotWireframeHandle.Parent = terrain

				Gizmo.AOTWireframeHandle = aotWireframeHandle
			end

			if not terrain:FindFirstChild("GizmoAdornment") then
				wireframeHandle = Instance.new("WireframeHandleAdornment")
				wireframeHandle.Adornee = Terrain
				wireframeHandle.ZIndex = 1
				wireframeHandle.AlwaysOnTop = false
				wireframeHandle.Name = "GizmoAdornment"
				wireframeHandle.Parent = terrain

				Gizmo.WireframeHandle = wireframeHandle
			end
		end

		for k in v4 do
			k.Time += dt
			local v7 = k.Time / k.TweenInfo.Time
			local v8 = v7 > 1 and 1 or v7

			local function LerpProperty(property, p, value) -- 1 equivalent call inferred from this helper
				if type(property) == "number" then
					return Lerp(property, p, value) -- inferred equivalent call
				end

				return property:Lerp(p, value)
			end

			for k2, property in k.Properties do
				if not k.Goal[k2] then
					continue
				end

				local value = TweenService:GetValue(v8, k.TweenInfo.EasingStyle, k.TweenInfo.EasingDirection)
				local lerpProperty = LerpProperty(property, k.Goal[k2], value) -- inferred equivalent call

				k.p_Properties[k2] = lerpProperty
			end

			if v8 == 1 then
				v4[k] = nil
			end
		end

		for i = #v3, 1, -1 do
			local v7 = v3[i]
			local v8 = v7[1]
			local v9 = v7[2]
			local v10 = v7[3]
			local v11 = v7[4]

			if v8 == "Seconds" then
				if v9 < os.clock() - v10 then
					table.remove(v3, i)
				else
					v11()
				end
			elseif v9 < v10 then
				table.remove(v3, i)
			else
				v7[2] += 1

				v11()
			end
		end

		for i = #v2, 1, -1 do
			local v7 = v2[i]
			local v8 = v7[2]

			if not v8.Enabled then
				continue
			end

			if v8.Destroy then
				table.remove(v2, i)
			end

			v7[1]:Update(v8)
		end
	end)
end

function Gizmo.SetEnabled(enabled)
	Gizmo.Enabled = enabled

	if enabled == false then
		Gizmo.DoCleaning()
	end
end

function Gizmo.RemoveAdornments()
	if terrain:FindFirstChild("AOTGizmoAdornment") then
		terrain:FindFirstChild("AOTGizmoAdornment"):Destroy()
	end

	if terrain:FindFirstChild("GizmoAdornment") then
		terrain:FindFirstChild("GizmoAdornment"):Destroy()
	end
end

for _, moduleScript in Gizmos:GetChildren() do
	local name = moduleScript.Name
	local module = require(moduleScript)
	Gizmo[name] = module.Init(Gizmo, v5, Request, Release, Retain, Register)
end

return Gizmo