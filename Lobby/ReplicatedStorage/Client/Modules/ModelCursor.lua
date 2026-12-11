local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Modules = ReplicatedStorage.Shared.Modules
local Game = ReplicatedStorage.Client.Controllers.Game

local Maid = require(Modules.Maid)
local PathPlacementCursorController = require(Game.PathPlacementCursorController)
local TypedPromise = require(Modules.TypedPromise)

local ModelCursor = {}
ModelCursor.__index = ModelCursor

local v = nil

function ModelCursor:new(updateCFrame, options)
	local object = setmetatable({}, ModelCursor)
	object._model = self
	object._updateCFrame = updateCFrame
	object._options = options
	object._maid = Maid.new()
	object._finished = false
	object._finishing = false
	object._restarting = false
	object._ownsCursor = false

	object._maid:Mark(self)
	self.Parent = nil

	return object
end

function ModelCursor:_finish()
	if self._finished then
		return
	end

	self._finished = true

	if v == self then
		v = nil
	end

	if self._ownsCursor then
		self._ownsCursor = false
		PathPlacementCursorController:Stop()
	end

	self._maid:Sweep()
end

function ModelCursor:_getCFrame(vector3: Vector3, p, p2: number)
	local v2 = self._updateCFrame(vector3, p, p2)

	if typeof(v2) == "Vector3" then
		return CFrame.new(v2)
	end

	return v2
end

function ModelCursor:step(p: number)
	local model = self._model

	if self._finished or self._finishing or self._restarting then
		return
	end

	if not self._ownsCursor or PathPlacementCursorController.CantPlace then
		model.Parent = nil
		return
	end

	local v2

	if self._options.constrainToPath ~= false then
		v2 = PathPlacementCursorController.CurrentPath
	end

	local cframe = self:_getCFrame(PathPlacementCursorController.CurrentPosition, v2, p)

	if not cframe then
		model.Parent = nil
		return
	end

	if cframe ~= self._lastCFrame then
		model:PivotTo(cframe)
		self._lastCFrame = cframe
	end

	if model.Parent ~= workspace.CurrentCamera then
		model.Parent = workspace.CurrentCamera
	end
end

function ModelCursor:_startPathCursor()
	local constrainToPath = self._options.constrainToPath ~= false
	PathPlacementCursorController:Start({
		constrainToPath = constrainToPath,
		constrainToGround = not constrainToPath,
		uiEnabled = false,
		team = self._options.team
	})

	PathPlacementCursorController.CantPlace = true
	self._ownsCursor = true
end

function ModelCursor:start()
	if self._finished then
		return TypedPromise.reject("Cursor stopped")
	end

	if self._promise then
		return self._promise
	end

	if v and v ~= self then
		v:stop()
	end

	v = self

	local promise = TypedPromise.new(function(callback, callback2, callback3)
		callback3(function()
			self:_finish()
		end)

		local success, result = pcall(function()
			PathPlacementCursorController:Stop()

			if self._finished then
				callback2("Cursor stopped")
			elseif v == self and not PathPlacementCursorController.active then
				self:_startPathCursor()

				self._maid:Mark(PathPlacementCursorController.Canceled:Connect(function()
					if self._finished or self._finishing or self._restarting then
						return
					end

					self._ownsCursor = false
					self:_finish()
					callback2("Canceled placement")
				end))

				self._maid:Mark(PathPlacementCursorController.OnClicked:Connect(function(p, _, p2)
					if self._finished or self._finishing or self._restarting or not self._ownsCursor then
						return
					end

					local currentPath

					if self._options.constrainToPath ~= false then
						currentPath = PathPlacementCursorController.CurrentPath
					end

					local cframe = self:_getCFrame(p2, currentPath, 0)
					local isValidPlacement = self._options.isValidPlacement

					if cframe and (not isValidPlacement or isValidPlacement(p2, currentPath)) then
						local v2 = { position = cframe.Position, pathName = 0 }
						local pathName

						if p ~= nil then
							pathName = tostring(p)
						end

						v2.pathName = pathName

						self._finishing = true
						self._ownsCursor = false

						task.defer(function()
							if self._finished then
								return
							end

							self:_finish()
							callback(v2)
						end)
					else
						local onInvalidPlacement = self._options.onInvalidPlacement

						if onInvalidPlacement then
							onInvalidPlacement()
						end

						self._restarting = true
						self._ownsCursor = false
						task.defer(function()
							if self._finished then
								return
							end

							if v == self and not PathPlacementCursorController.active then
								local success, result = pcall(function()
									self:_startPathCursor()
								end)
								self._restarting = false

								if not success then
									self:_finish()
									callback2(result)
								end
							else
								self:_finish()
								callback2("Canceled placement")
							end
						end)
					end
				end))

				self._maid:Mark(RunService.RenderStepped:Connect(function(dt: number)
					local success, result = pcall(self.step, self, dt)

					if not success then
						self:_finish()
						callback2(result)
					end
				end))
			else
				self:_finish()
				callback2("Canceled placement")
			end
		end)

		if not success then
			self:_finish()
			callback2(result)
		end
	end)

	self._promise = promise
	return promise
end

function ModelCursor:stop()
	if self._promise then
		self._promise:cancel()
	end

	self:_finish()
end

ModelCursor.Destroy = ModelCursor.stop

return ModelCursor