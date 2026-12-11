local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UserInputService = game:GetService("UserInputService")

require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local Handlers = script:WaitForChild("Handlers")

local CameraController = { Updated = Signal.new(), CurrentIndex = "", Current = nil, Handlers = {} }

function CameraController.init(p)
	for _, moduleScript in pairs(Handlers:GetChildren()) do
		pcall(function()
			local handlers = p.Handlers
			local name = moduleScript.Name
			local module = require(moduleScript)
			handlers[name] = module
		end)
	end
end

function CameraController:Set(currentIndex, p, ...)
	if self.CurrentIndex == currentIndex and not p or self.Current then
		self.Current:Exit()

		self.Current = nil
		self.CurrentIndex = ""
	end

	if not (self.Handlers[currentIndex] and p) then
		return
	end

	self.Updated:Fire(currentIndex, self.Handlers[currentIndex])

	self.Current = self.Handlers[currentIndex]:Enter(CameraController, ...)
	self.CurrentIndex = currentIndex

	return self.Current
end

function CameraController.Get(p)
	return p.CurrentIndex, p.Current
end

function CameraController:Halt()
	if self.Current then
		self.Current:Exit()

		self.Current = nil
		self.CurrentIndex = ""
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end

	if input.KeyCode == Enum.KeyCode.Tab then
		CameraController:Set("Topdown", CameraController.CurrentIndex ~= "Topdown")
	end
end)

return CameraController