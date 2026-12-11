local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local PathArrow = {}
PathArrow.__index = PathArrow

local cframe = CFrame.Angles(0, 3.141592653589793, 0)
local color = Color3.fromRGB(103, 248, 125)
local color2 = Color3.fromRGB(248, 103, 103)

require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local pathArrow = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Client"):WaitForChild("PathArrow")

local pathArrows = Instance.new("Folder")
pathArrows.Name = "PathArrows"
pathArrows.Parent = workspace

local lastTime = 0
local flag = false

local v = {}

function PathArrow.new(team, path, pathDistance)
	if workspace:GetAttribute("ArrowsDisabled") then
		return
	end

	local object = setmetatable({}, PathArrow)

	object.Team = team
	object.Maid = Maid.new()
	object.Model = pathArrow:Clone()
	object.ArrowPart = object.Model.PrimaryPart
	object.ArrowPart.CFrame = CFrame.new(0, 9999999, 0)
	object.Model.PrimaryPart.Transparency = 1
	object.Model.Parent = pathArrows

	TweenService:Create(object.ArrowPart, TweenInfo.new(0.25), { Transparency = 0 }):Play()

	object.Path = path
	object.PathDistance = pathDistance
	object.LastPathDistance = object.PathDistance

	object.Lifetime = 0.8

	object.Maid:Mark(function()
		v[object] = nil

		task.spawn(function()
			local tween = TweenService:Create(object.ArrowPart, TweenInfo.new(0.25), {
				Transparency = 1
			})
			tween:Play()
			tween.Completed:Wait()
			object.Model:Destroy()
		end)
	end)

	v[object] = object

	return object
end

function PathArrow:Step(p)
	local pathDistance = self.Path.PathDistance

	self.Lifetime -= p

	if pathDistance <= self.PathDistance then
		self:Destroy()

		return self.LastCFrame or self.ArrowPart.CFrame
	end

	self.PathDistance += p * 16

	if self.PathDistance / pathDistance >= 0.8 then
		self.ArrowPart.Transparency = (self.PathDistance / pathDistance - 0.8) / (pathDistance - 0.8)
	end

	local scalar = self.Path:GetScalar(self.PathDistance)

	self.ArrowPart.Color = color:Lerp(color2, self.PathDistance / pathDistance)

	if self.LastPosition and self.LastPathDistance < self.PathDistance and self.LastPosition ~= scalar then
		local cframe2 = CFrame.lookAt(self.LastPosition, scalar)

		if self.Rotation then
			self.Rotation = self.Rotation:Lerp(cframe2 - cframe2.Position, p * 16)
		else
			self.Rotation = cframe2 - cframe2.Position
		end
	end

	self.LastPosition = scalar

	self.LastCFrame = CFrame.new(scalar) * (self.Rotation or CFrame.identity) * cframe

	return self.LastCFrame
end

function PathArrow:Destroy()
	if self.Maid then
		self.Maid:Sweep()
		self.Maid = nil
	end
end

task.spawn(function()
	GameState.GetState():andThen(function(object)
		if object.GameStarted then
			return
		end

		flag = true

		PathArrow.RunConnection = Scheduler.add("PathArrowReplicator", RunService.Heartbeat, function(_)
			if GameState.HideArrows then
				return
			end

			if tick() - lastTime > 1 / GameState.TimeScale then
				lastTime = tick()

				for k, path in pairs(GameState.Paths) do
					for k2, v2 in pairs(path) do
						if not tonumber(k2) then
							continue
						end

						local v3 = v2
						task.spawn(function()
							PathArrow.new(k, v3, -0)
							PathArrow.new(k, v3, -0.9)
							PathArrow.new(k, v3, -1.8)
						end)
					end
				end
			end
		end)

		object:GetStateChangedSignal("GameStarted"):Connect(function(p)
			if p then
				flag = false
				PathArrow.Stop()
			end
		end)

		object:GetStateChangedSignal("HideArrows"):Connect(function(p)
			if p then
				for _, v2 in pairs(v) do
					v2:Destroy()
				end
			end
		end)
	end)
end)

Scheduler.add("PathArrowStep", RunService.Heartbeat, function(p)
	local v2 = p * GameState.TimeScale

	debug.profilebegin("UpdateArrows")
	local arrowParts = {}
	local v3 = {}

	for _, v4 in pairs(v) do
		local arrowPart = v4.ArrowPart
		local v5 = v4:Step(v2)

		local v6 = #arrowParts + 1

		arrowParts[v6] = arrowPart
		v3[v6] = v5
	end

	debug.profileend()

	workspace:BulkMoveTo(arrowParts, v3, Enum.BulkMoveMode.FireCFrameChanged)
end)

function PathArrow.Stop()
	for _, v2 in pairs(v) do
		v2:Destroy()
	end

	if PathArrow.RunConnection then
		PathArrow.RunConnection()
		PathArrow.RunConnection = nil
	end
end

Network.Channel("PathArrow"):On("Spawn", function()
	if flag then
		return
	end

	for k, path in GameState.Paths do
		for k2, v2 in path do
			if not tonumber(k2) then
				continue
			end

			local v3 = v2
			task.spawn(function()
				PathArrow.new(k, v3, -0)
				PathArrow.new(k, v3, -0.9)
				PathArrow.new(k, v3, -1.8)
			end)
		end
	end
end)

Network.Channel("PathArrow"):On("Clear", function()
	PathArrow.Stop()
end)

return PathArrow