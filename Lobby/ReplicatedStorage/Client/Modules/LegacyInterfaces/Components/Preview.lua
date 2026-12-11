local ReplicatedStorage = game:GetService("ReplicatedStorage")

game:GetService("RunService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Render = require(ReplicatedStorage.Shared.Modules.Render)
require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

local Preview = {}
Preview.__index = Preview

function Preview.new(instance)
	local object = setmetatable({ Viewport = instance }, Preview)

	object.Connections = Maid.new()

	object.WorldModel = instance:FindFirstChild("WorldModel")

	object.Camera = Create("Camera", {
		Parent = object.WorldModel or object.Viewport
	})

	object.Viewport.CurrentCamera = object.Camera

	return object
end

function Preview:Start(instance, p)
	self:Stop()

	self.Target = instance:Clone()
	self.Target.Parent = self.WorldModel or self.Viewport

	self.Connections:Mark(self.Target)

	local initialize = p.Initialize
	local update = p.Update

	if initialize then
		initialize(self)
	end

	if update then
		self.Connection = Render:Add(nil, nil, function(delta)
			self.Delta = delta

			update(self)
		end)
	end

	return self
end

function Preview:Stop()
	if self.Connection then
		Render:Remove(self.Connection)
	end

	return self.Connections:Sweep() and self
end

return Preview