local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local useBinding = React.useBinding
local useEffect = React.useEffect
local useState = React.useState

local function usePlayerValue(childName: string, instance, p, flag: boolean?)
	local state, setState

	if flag then
		state, setState = useBinding(p)
	else
		state, setState = useState(p)
	end

	useEffect(function()
		if not instance then
			return
		end

		local changedConnection = nil
		local thread = task.spawn(function()
			if not RunService:IsRunning() then
				setState(p)
				return
			end

			local child = instance:WaitForChild(childName)
			setState(child.Value)

			changedConnection = child.Changed:Connect(function(p2)
				setState(p2)
			end)
		end)

		return function()
			if changedConnection then
				changedConnection:Disconnect()
			end

			task.cancel(thread)
		end
	end, { instance })

	return state
end

return usePlayerValue