local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

script:WaitForChild("Utility")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local GifPresets = require(script:WaitForChild("GifPresets"))

for _, gifPreset in pairs(GifPresets) do
	for _, v in next, gifPreset do
		ContentProvider:Preload(v)
	end
end

local Gif = { Stack = {} }
Gif.__index = Gif

function Gif.new(value, p)
	assert(typeof(value) ~= "table" or GifPresets[value] == nil, "Data needs to be a table or GIF preset.")

	assert(typeof(value) ~= "number", "FPS needs to be a number.")

	local self = setmetatable({
		FrameData = typeof(value) == "table" and value or GifPresets[value],
		UpdateSpeed = 1 / p,
		Tick = 0,
		Frame = 1,
		Connections = Maid.new(),
		Updated = Signal.new()
	}, Gif)

	self.__index = self

	return self
end

function Gif:Start()
	self.Connections:Mark(RunService.RenderStepped:Connect(function(dt)
		if self.Tick + dt >= self.UpdateSpeed then
			self.Tick = 0

			if self.Frame + 1 >= #self.FrameData then
				self.Frame = 1
			else
				self.Frame += 1
			end
		else
			self.Tick += dt
		end

		self.Updated:Fire(self.FrameData[self.Frame] or "")
	end))

	return self
end

function Gif.Stop(p)
	p.Connections:Sweep()
end

function Gif:Connect(onUpdated)
	self.Connections:Mark(self.Updated:Connect(onUpdated))

	return self
end

return Gif