local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local scenes = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Scenes")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)

local cframe = CFrame.fromEulerAnglesXYZ(0, 3.141592653589793, 0)

local v = SettingsController.User:Get("SavedQualityLevel")

SettingsController.User.Updated:Connect(function(p, p2)
	if p == "SavedQualityLevel" then
		v = p2
	end
end)

local ParallaxController = {}

ParallaxController._objects = {}
ParallaxController._render = false
ParallaxController._parent = Create("ScreenGui", {
	Name = "WorldParallax",
	ResetOnSpawn = false,
	Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
})

local function isLowQuality(): boolean -- 2 equivalent calls inferred from this helper
	if not v then
		return true
	end

	if v ~= Enum.QualityLevel.Automatic.Value then
		return v <= Enum.SavedQualitySetting.QualityLevel5.Value
	end

	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return true
	end

	return false
end

local function getSurfaceInfo(p)
	local adornee = p.Adornee
	local cframe2 = adornee.CFrame
	local size = adornee.Size

	local vector = -Vector3.FromNormalId(p.Face)
	local vector3 = math.abs(vector.y) == 1 and Vector3.new(vector.y, 0, 0) or Vector3.new(0, 1, 0)
	local v2 = CFrame.fromAxisAngle(vector3, 1.5707963267948966) * vector
	local unit = vector:Cross(v2).Unit

	return
		cframe2 * CFrame.fromMatrix(-vector * size / 2, v2, unit, vector),
		(Vector2.new((size * v2).Magnitude, (size * unit).Magnitude))
end

local function renderSurface(surfaceGui, p)
	local currentCamera = workspace.CurrentCamera
	local cframe2 = currentCamera.CFrame

	local surfaceInfo, v2 = getSurfaceInfo(surfaceGui)

	if surfaceInfo:PointToObjectSpace(cframe2.Position).Z > 0 then
		return
	end

	local vector = surfaceInfo.YVector:Cross(cframe2.ZVector)
	local unit = vector:Dot(vector) > 0 and vector.Unit or cframe2.XVector

	local cframe3 = CFrame.fromMatrix(cframe2.Position, unit, surfaceInfo.YVector)

	local v3 = surfaceInfo * Vector3.new(0, v2.y / 2, 0)
	local v4 = surfaceInfo * Vector3.new(0, -v2.y / 2, 0)
	local pointToObjectSpace = cframe3:PointToObjectSpace(v3)
	local pointToObjectSpace2 = cframe3:PointToObjectSpace(v4)

	local unit2 = (pointToObjectSpace * Vector3.new(0, 1, 1)).Unit
	local unit3 = (pointToObjectSpace2 * Vector3.new(0, 1, 1)).Unit
	local v5 = math.sign(unit2.y) * math.acos(-unit2.z)
	local v6 = math.sign(unit3.y) * math.acos(-unit3.z)

	local v7 = math.tan((math.rad(currentCamera.FieldOfView / 2))) * 2
	local v8 = (math.tan(v5) - math.tan(v6)) / v7

	local vectorToObjectSpace = surfaceInfo:VectorToObjectSpace(surfaceInfo.Position - cframe2.Position)
	local unit4 = (vectorToObjectSpace * Vector3.new(1, 0, 1)).Unit
	local v9 = vectorToObjectSpace * Vector3.new(0, 1, 1)

	local v10 = -unit4.z
	local v11 = (surfaceInfo:VectorToObjectSpace(cframe2.LookVector) * Vector3.new(1, 0, 1)).Unit:Dot(unit4) / v10
	local v12 = math.sqrt(1 - v10 * v10) / v10

	local v13 = surfaceGui.SizingMode ~= Enum.SurfaceGuiSizingMode.FixedSize and 1 or v2.x / v2.y

	local v14 = math.sign(vectorToObjectSpace.x * vectorToObjectSpace.z) * v12
	local v15 = v9.y / v9.z * v13
	local v16 = math.abs(v11 * v8 * v13)

	local v17 = { ((surfaceInfo - surfaceInfo.Position) * cframe * CFrame.new(0, 0, 0, 1, 0, 0, 0, v13, 0, v14, v15, v16)):GetComponents() }
	local maxValue = 0

	for i = 1, #v17 do
		maxValue = math.max(maxValue, (math.abs(v17[i])))
	end

	for i = 1, #v17 do
		v17[i] /= maxValue
	end

	local cframe4 = CFrame.new(unpack(v17)) + cframe2.Position

	p.FieldOfView = currentCamera.FieldOfView
	p.CFrame = cframe4
end

function ParallaxController:Create()
	assert(self:IsA("SurfaceGui"), `{self:GetFullName()}" has the parallax tag but is not a "SurfaceGui" instance!`)

	local adornee = self.Adornee or self.Parent
	local cframe2 = adornee.CFrame

	local scene = self:GetAttribute("Scene") or "Default"
	local child = scenes:WaitForChild(scene, 1)
	assert(child, `Scene "{scene}" does not exist!`)

	local clone = child:Clone()

	if clone:GetAttribute("SceneOffset") then
		clone:PivotTo(CFrame.new(cframe2.Position) * clone:GetAttribute("SceneOffset"))
	end

	local currentCamera = Create("Camera", {
		FieldOfView = workspace.CurrentCamera.FieldOfView,
		CFrame = CFrame.new()
	})

	local create = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.new(),
		Visible = false
	})

	local parent = Create("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		CurrentCamera = currentCamera,
		LightDirection = Lighting:GetSunDirection(),
		Ambient = self:GetAttribute("OutdoorAmbient") or Lighting.OutdoorAmbient,
		currentCamera,
		clone,
		Parent = self
	})

	currentCamera.Parent = parent

	self.LightInfluence = 0
	self.Brightness = Lighting.Brightness / 2

	self.Adornee = adornee
	self.Parent = ParallaxController._parent

	local v2 = Maid.new()
	v2:Mark(clone)
	v2:Mark(parent)
	local visible = isLowQuality() -- inferred equivalent call
	create.Visible = visible
	parent.Visible = not visible

	return {
		Step = function()
			local lowQuality = isLowQuality() -- inferred equivalent call

			if lowQuality ~= visible then
				visible = lowQuality
				create.Visible = visible
				parent.Visible = not visible
			end

			if lowQuality then
				return
			end

			renderSurface(self, currentCamera)
		end,
		Destroy = function()
			v2:Sweep()
		end
	}
end

function ParallaxController.render(p: number)
	if ParallaxController.update() then
		return
	end

	for _, object in ParallaxController._objects do
		object:Step(p)
	end
end

function ParallaxController.update()
	local v2 = next(ParallaxController._objects)

	if ParallaxController._render then
		if not v2 then
			RunService:UnbindFromRenderStep("UPDATE_PARALLAX")
			ParallaxController._render = false

			return true
		end
	elseif v2 then
		ParallaxController._render = true
		RunService:BindToRenderStep("UPDATE_PARALLAX", Enum.RenderPriority.Camera.Value - 1, ParallaxController.render)
	end
end

function ParallaxController.init()
	TagObserver("PARALLAX", function(p)
		local v2 = ParallaxController.Create(p)

		ParallaxController._objects[p] = v2
		ParallaxController.update()

		return function()
			ParallaxController._objects[p] = nil
			v2:Destroy()
		end
	end)
end

task.spawn(ParallaxController.init)

return ParallaxController