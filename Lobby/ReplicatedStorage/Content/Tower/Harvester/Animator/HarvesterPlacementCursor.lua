local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local VinesCrosshair = ReplicatedStorage.Assets.Effects.Client.VinesCrosshair

local HarvesterPlacementCursor = {}
HarvesterPlacementCursor.__index = HarvesterPlacementCursor

function HarvesterPlacementCursor.new(range: number)
	local object = setmetatable({
		_range = range,
		_maid = Maid.new(),
		_dots = {},
		_acc = 0,
		_pathDotProd = 0,
		_finished = false,
		_destroyed = false,
		_renderSignal = RunService.RenderStepped
	}, HarvesterPlacementCursor)

	object._maid:Mark(function()
		table.clear(object._dots)

		if object._finishTask then
			task.cancel(object._finishTask)
			object._finishTask = nil
		end
	end)
	return object
end

function HarvesterPlacementCursor:_finish(flag: boolean)
	if self._finished then
		return
	end

	self._finished = true
	local ownsPathCursor = self._ownsPathCursor
	self._ownsPathCursor = false
	self._maid:Sweep()

	if flag and ownsPathCursor and PathPlacementCursorController.active then
		PathPlacementCursorController:Stop()
	end
end

function HarvesterPlacementCursor:_cancel()
	self:_finish(true)

	if self._promise then
		self._promise:cancel()
	elseif self._reject then
		self._reject("Canceled Placement")
	end
end

function HarvesterPlacementCursor:_step(p: number)
	local lookVector = self._camera.CFrame.LookVector
	local currentPath = PathPlacementCursorController.CurrentPath

	if not currentPath then
		return
	end

	local dots = self._dots
	local model = self._model
	local pathDistance = currentPath.PathDistance
	local distanceToEnd = currentPath:GetDistanceToEnd(PathPlacementCursorController.CurrentPathToEnd)
	local currentStartPos = PathPlacementCursorController.CurrentPosition
	local unit = (currentStartPos - currentPath:GetScalar(distanceToEnd - 10)).Unit
	self._pathDotProd = (lookVector * Vector3.new(1, 0, 1)):Dot(unit * Vector3.new(1, 0, 1))

	local lastDir = self._pathDotProd > 0 and -1 or 1
	local v = math.clamp(distanceToEnd - lastDir * self._range, 0, pathDistance)
	local currentEndPos = currentPath:GetScalar(v)
	local v2 = math.max((lastDir > 0 and distanceToEnd - lastDir * v or v + lastDir * distanceToEnd) - 3, 0)
	local v3 = math.floor(v2 / 3)

	if v3 < #dots then
		local count = #dots

		while v3 < count do
			table.remove(dots, count):Destroy()
			count -= 1
		end
	end

	for i = 1, v3 do
		local v4 = dots[i]
		local v5

		if v4 then
			v5 = false
		else
			v4 = Create("Part", {
				Anchored = true,
				Size = Vector3.new(0.1, 0.5, 0.5),
				Transparency = 0,
				Shape = Enum.PartType.Cylinder,
				CanCollide = false,
				Parent = model
			})

			table.insert(dots, v4)
			v5 = true
		end

		local scalar = currentPath:GetScalar(distanceToEnd - lastDir * i * v2 / v3)
		local cframe = CFrame.new(scalar) * CFrame.Angles(0, 0, 1.5707963267948966)

		cframe = not v5 and lastDir == self._lastDir and v4.CFrame:Lerp(cframe, p * 15) or cframe

		v4.CFrame = cframe
	end

	currentStartPos = self._currentStartPos and self._currentStartPos:Lerp(currentStartPos, p * 15) or currentStartPos
	self._currentStartPos = currentStartPos

	currentEndPos = lastDir == self._lastDir
		and self._currentEndPos
		and self._currentEndPos:Lerp(currentEndPos, p * 15)
		or currentEndPos
	self._currentEndPos = currentEndPos

	local currentDir = (self._currentEndPos - self._currentStartPos).Unit
	currentDir = self._currentDir and self._currentDir:Lerp(currentDir, p * 15) or currentDir
	self._currentDir = currentDir

	local cframe = CFrame.new(self._currentStartPos)
	local cframe2 = CFrame.new(self._currentEndPos)

	self._acc += p
	local v4 = self._acc * 2 * GameState.TimeScale

	model.Start:PivotTo(cframe)
	model.Start.OuterTarget.CFrame = cframe * CFrame.Angles(0, v4, 0)
	model.End:PivotTo(cframe2 * CFrame.Angles(0, v4, 0))
	self._lastDir = lastDir
end

function HarvesterPlacementCursor:Start()
	if self._promise then
		return self._promise
	end

	if self._destroyed then
		return TypedPromise.reject("Cursor Destroyed")
	end

	local promise = TypedPromise.new(function(callback, reject, callback2)
		self._reject = reject
		callback2(function()
			self:_finish(true)
		end)

		local success, result = pcall(function()
			PathPlacementCursorController:Start({ uiEnabled = false })

			if self._finished then
				return
			end

			self._ownsPathCursor = true

			self._camera = workspace.CurrentCamera
			self._model = VinesCrosshair:Clone()
			self._model.Parent = self._camera
			self._maid:Mark(self._model)
			self._maid:Mark(PathPlacementCursorController.Canceled:Connect(function()
				if self._finishTask then
					return
				end

				self:_finish(false)
				reject("Canceled Placement")
			end))
			self._maid:Mark(PathPlacementCursorController.OnClicked:Connect(function(pathName, pointToEnd)
				if self._finished or self._finishTask then
					return
				end

				self._ownsPathCursor = false
				local v = {
					pathName = pathName,
					pointToEnd = pointToEnd,
					backwards = self._pathDotProd > 0
				}

				self._finishTask = task.defer(function()
					self._finishTask = nil

					if self._finished then
						return
					end

					self:_finish(false)
					callback(v)
				end)
			end))
			self._maid:Mark(self._renderSignal:Connect(function(p)
				self:_step(p)
			end))
		end)

		if not success then
			self:_finish(true)
			reject(result)
		end
	end)
	self._promise = promise
	return promise
end

function HarvesterPlacementCursor:Destroy()
	if self._destroyed then
		return
	end

	self._destroyed = true
	self:_cancel()
end

return HarvesterPlacementCursor