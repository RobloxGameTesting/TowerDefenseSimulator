local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local Animator = {}

Animator.__index = Animator

local function playAnimation(model, childName)
	local animations = model:FindFirstChild("Animations")
	local animationController = model:FindFirstChild("AnimationController")

	if not (animations and animationController) then
		return
	end

	local child = animations:FindFirstChild(childName)

	if child then
		return Animation.new({ Track = child, Target = animationController }):Play()
	end
end

function Animator:Initialize()
	self.Executables = {
		Death = function()
			playAnimation(self.Model, "Death")
			EasySound.Play({
				id = "rbxassetid://79908583643458",
				parent = self.Model.PrimaryPart,
				audioGroup = "Enemies",
				destroyOnEnd = true
			})
		end,
		LaneSwitch = function(p, p2, state)
			local path = GameState.Paths[self.PathTeam]
			local v = path and path[p]
			local primaryPart = self.Model.PrimaryPart or self.Model:FindFirstChild("RootPart")

			if not (v and primaryPart and state) then
				return
			end

			local delay = self.Stats.LaneSwitch.Delay or 0

			state.startPosition = primaryPart.Position
			state.endPosition = state.endPosition or v:GetScalar(p2) + Vector3.new(0, 1, 0) * self.Height

			local v2 = ItemDrop.GetTimeToDestinationWithGV(
				state.startPosition,
				state.endPosition,
				state.gravity,
				state.velocity
			) / state.dtMultiplier

			local v3 = playAnimation(self.Model, "Jump")

			if v3 then
				task.spawn(function()
					local count = 0

					while v3.Length == 0 and count < 60 do
						count += 1
						task.wait()
					end

					if v3.Length > 0 and v2 > 0 then
						v3:AdjustSpeed(v3.Length / (v2 + delay + 0.5))
					end
				end)
			end

			if delay > 0 then
				self:Face(state.endPosition, TweenInfo.new(delay))
				self:Wait(delay)
			end

			EasySound.Play({
				id = "rbxassetid://85325609576956",
				parent = self.Model.PrimaryPart,
				audioGroup = "Enemies",
				destroyOnEnd = true
			})

			local vector3 = Vector3.new(state.endPosition.X, state.startPosition.Y, state.endPosition.Z)

			local rotation = CFrame.lookAt(state.startPosition, vector3).Rotation

			ItemDrop.Drop(
				state.startPosition,
				state.endPosition,
				primaryPart,
				state.dtMultiplier,
				state.gravity,
				state.velocity,
				function()
					return rotation
				end
			):andThen(function() end)
		end,
		PathChange = function(pathName, pathDistance)
			self.PathName = pathName
			self.PathDistance = pathDistance

			self:RefreshPath(nil, nil, true)
		end
	}
end

return Animator