local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Mixin = require(ReplicatedStorage.Shared.UI.Mixin)

local v = {}

local Viewport = {}

Viewport.__index = Viewport

function Viewport:new(flag: boolean?)
	local v2 = {
		_viewport = self,
		_viewportPreview = {},
		_cameraOffset = CFrame.new(),
		_viewportCamera = Instance.new("Camera", self),
		_viewportRoot = 0,
		_offset = 0,
		_mixins = 0
	}
	local viewportRoot

	if flag then
		viewportRoot = self
	else
		viewportRoot = Instance.new("WorldModel", self) or self
	end

	v2._viewportRoot = viewportRoot

	v2._offset = CFrame.new()

	v2._mixins = Mixin()
	local object = setmetatable(v2, Viewport)

	self.CurrentCamera = object._viewportCamera
	self.LightDirection = Lighting:GetSunDirection()

	object._mixins:Include("viewport_update", function(p, _, _)
		local viewportPreview = object._viewportPreview or {}

		local offset = viewportPreview.Offset or Vector3.new(0, 0, 0)
		local rotation = viewportPreview.Rotation or CFrame.Angles(0, 0, 0)

		p.FieldOfView = viewportPreview.Zoom or 70
		p.CFrame = rotation.Rotation * CFrame.new(0, 0, object:GetFitDistance()) * CFrame.new(offset)
	end)

	return object
end

function Viewport:Destroy()
	self:Stop()

	if self._viewportRoot and self._viewportRoot ~= self._viewport then
		self._viewportRoot:Destroy()
		self._viewport = nil
	end

	if self._viewportCamera then
		self._viewportCamera:Destroy()
		self._viewportCamera = nil
	end

	if self._mixins then
		self._mixins:Destroy()
		self._mixins = nil
	end

	setmetatable(self, nil)
end

function Viewport:Run()
	v[self] = function(p: number)
		self._mixins:Use("viewport_update", self._viewportCamera, self._model, p)
	end
end

function Viewport:Stop()
	v[self] = nil
end

function Viewport:Include(p, p2)
	self._mixins:Include(p, p2)
end

function Viewport:GetCamera()
	return self._viewportCamera
end

function Viewport:SetPreviewData(viewportPreview)
	self._viewportPreview = viewportPreview
end

function Viewport:GetPreviewData()
	return self._viewportPreview
end

function Viewport:GetOffset()
	return self._offset
end

function Viewport:SetOffset(cframe: CFrame?)
	self._offset = cframe or CFrame.new()
end

function Viewport:SetModel(model, offset: CFrame?)
	if offset then
		self._offset = offset
	end

	if model and self._model ~= model then
		model.Parent = self._viewportRoot
		model:PivotTo(self._offset)
	end

	self._model = model
	self._mixins:Use("update_model", model)
end

function Viewport:GetFitDistance()
	if not self._model then
		return 0
	end

	local viewportCamera = self._viewportCamera

	local extentsSize = self._model:GetExtentsSize()
	local absoluteSize = self._viewport.AbsoluteSize

	local v2 = math.min(1, absoluteSize.X / absoluteSize.Y)
	local v3 = math.atan(math.tan((math.rad(viewportCamera.FieldOfView / 2))) * v2)

	return extentsSize.Magnitude / 2 / math.sin(v3)
end

RunService:BindToRenderStep("UPDATE_VIEWPORTS", Enum.RenderPriority.Camera.Value - 1, function(p: number)
	for _, callback in pairs(v) do
		pcall(callback, p)
	end
end)

return Viewport