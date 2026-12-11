local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PointerArrow = require(ReplicatedStorage.Client.Modules.PointerArrow)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

return {
	showDestination = function(state)
		state.ringOffset = state.ringOffset or Vector3.new(0, 0, 0)
		state.arrowOffset = state.arrowOffset or Vector3.new(0, 0, 0)

		if not workspace:FindFirstChild("Trash") then
			local trash = Instance.new("Folder")
			trash.Name = "Trash"
			trash.Parent = workspace
		end

		return TypedPromise.new(function(callback, _, callback2)
			local v = nil
			local reachedConnection = nil

			local HighlightArea = require(ReplicatedStorage.Client.Modules.Replicators.HighlightArea)

			callback2(function()
				if v then
					v:Destroy()
					v = nil
				end

				if reachedConnection then
					reachedConnection:Disconnect()
					reachedConnection = nil
				end

				HighlightArea.clearAll()
			end)

			HighlightArea.CreateAt(state.destination + state.ringOffset, 5, Color3.new(), state.arrowOffset)

			v = PointerArrow.new(state.destination, state.distance)
			reachedConnection = v.Reached:Connect(function()
				reachedConnection:Disconnect()
				reachedConnection = nil

				v:Destroy()
				HighlightArea.clearAll()

				callback()
			end)
		end)
	end
}