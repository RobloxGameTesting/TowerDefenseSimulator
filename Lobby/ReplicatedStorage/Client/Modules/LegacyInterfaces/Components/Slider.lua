local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GuiLib = require(ReplicatedStorage.Shared.Modules.GuiLib)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local Slider = {}
Slider.__index = Slider

function Slider.new(data)
	local object = setmetatable(
		{
			stringFormat = "%.f",
			Class = GuiLib.Classes.Slider.new(data.Frame, data.Axis),
			Connections = Maid.new(),
			Updated = Signal.new()
		},
		Slider
	)

	object.Connections:Mark(function()
		object.Class:Destroy()
	end)

	object.Class.Interval = data.Increment
	object.Class.Changed:Connect(function(p)
		object.Updated:Fire(p, object:GetPercentage(p))
	end)

	return object
end

function Slider:GetPercentage(p)
	local v = p or self.Class:Get()
	return self.stringFormat:format(v * 100)
end

function Slider:Set(p)
	self.Class:Set(p)
end

function Slider.Stop(p)
	p.Connections:Sweep()
end

function Slider:Connect(onUpdated)
	self.Connections:Mark(self.Updated:Connect(onUpdated))
end

return Slider