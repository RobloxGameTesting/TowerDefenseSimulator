local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules
local Packages = ReplicatedStorage.Packages

require(Modules.Animation)
local Maid = require(Modules.Maid)
local Promise = require(Packages.Promise)

local PreviewBase = {}
PreviewBase.__index = PreviewBase

function PreviewBase.new(model)
	return (setmetatable({ model = model, maid = Maid.new() }, PreviewBase))
end

function PreviewBase.InitializeHumanoidModel(p)
	return Promise.new(function(callback, callback2)
		local lobby = workspace:FindFirstChild("Lobby")
		local shopFocus = lobby and lobby:FindFirstChild("ShopFocus")

		if not shopFocus then
			callback2("'ShopFocus' not found in workspace.Lobby for ShopFocus")
			return
		end

		local main = shopFocus:FindFirstChild("Main")

		if not main then
			callback2("Spawn part not found in 'ShopFocus' for ShopFocus")
			return
		end

		local model = p.model
		local primaryPart = model.PrimaryPart

		if not primaryPart then
			callback2("Model has no PrimaryPart for ShopFocus")
			return
		end

		local humanoid = model:FindFirstChildOfClass("Humanoid")

		if not humanoid then
			callback2("Model has no Humanoid for ShopFocus")
			return
		end

		local v = main.Position.Y + main.Size.Y / 2

		local v2 = humanoid.HipHeight + primaryPart.Size.Y / 2

		local vector3 = Vector3.new(main.Position.X, v + v2, main.Position.Z)

		primaryPart.Anchored = true
		model:PivotTo(CFrame.new(vector3))
		model.Parent = workspace

		PreviewBase.TurnTowardsCamera(p)

		callback(model)
	end)
end

function PreviewBase.TurnTowardsCamera(p)
	local currentCamera = workspace.CurrentCamera
	local model = p.model

	if not currentCamera then
		return
	end

	local position = model:GetPivot().Position
	local position2 = currentCamera.CFrame.Position

	local vector3 = Vector3.new(position2.X, position.Y, position2.Z)

	if (vector3 - position).Magnitude < 0.001 then
		return
	end

	model:PivotTo(CFrame.lookAt(position, vector3))
end

function PreviewBase.Turn(_, _: Vector3) end

function PreviewBase:Destroy()
	self.model:Destroy()
	self.maid:Sweep()
end

return PreviewBase