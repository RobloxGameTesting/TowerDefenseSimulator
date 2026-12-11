local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Players = game:GetService("Players")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

local function _createEffectEvents(humanoid, p) -- 2 equivalent calls inferred from this helper
	local parent = humanoid.Parent

	return humanoid.AnimationPlayed:Connect(function(object)
		local v = Maid.new()

		local function _wrapFunction(fn) -- 2 equivalent calls inferred from this helper
			return function(childName)
				if not parent then
					return
				end

				local child = parent:FindFirstChild(childName)

				return child and fn(child)
			end
		end

		local function _makeVisible(instance, p2) -- 2 equivalent calls inferred from this helper
			for _, part in pairs(instance:GetChildren()) do
				if part:IsA("BasePart") then
					part.Transparency = p2 and 0 or 1
				end
			end
		end

		local function fn(instance)
			_makeVisible(instance, true) -- inferred equivalent call
		end

		v:Mark(object:GetMarkerReachedSignal("Appear"):Connect(_wrapFunction(fn))) -- inferred equivalent call

		local function fn2(instance)
			_makeVisible(instance, false) -- inferred equivalent call
		end

		v:Mark(object:GetMarkerReachedSignal("Hide"):Connect(_wrapFunction(fn2))) -- inferred equivalent call

		if not p then
			local v2 = nil

			v:Mark(object:GetMarkerReachedSignal("Index"):Connect(function(p2)
				v2 = Asset("NewEmotes", p2)
			end))

			v:Mark(object:GetMarkerReachedSignal("Event"):Connect(function(p2)
				if v2 then
					local effects = v2.Effects

					local v3 = effects and effects[p2]

					if v3 then
						v3(v, parent, object)
					end
				end
			end))
		end

		object.Stopped:Wait()

		v:Sweep()
	end)
end

local function _createEmoteEvents(player)
	local connection = nil

	player.CharacterAdded:Connect(function(character)
		if connection then
			connection:Disconnect()
		end

		connection = _createEffectEvents(character:WaitForChild("Humanoid"), nil) -- inferred equivalent call
	end)

	local humanoid, v = (player.Character or player.CharacterAdded:Wait()):WaitForChild("Humanoid")
	connection = _createEffectEvents(humanoid, v) -- inferred equivalent call
end

for _, v in pairs(Players:GetPlayers()) do
	coroutine.wrap(_createEmoteEvents)(v)
end

Players.PlayerAdded:Connect(_createEmoteEvents)

return _createEffectEvents