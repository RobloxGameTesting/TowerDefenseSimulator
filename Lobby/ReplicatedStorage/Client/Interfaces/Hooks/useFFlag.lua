local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)

local __subscribeToBinding = React.__subscribeToBinding
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local isRunning = RunService:IsRunning()

local function useFFlag(p: string, p2, p3)
	local v

	if p3 == nil then
		v = false
	else
		v = p3.isBinding == true
	end

	local v2 = not p3 or p3.enabled == nil or p3.enabled
	local v3 = useRef(p2)

	local state, setState = useState(p2)
	local v4, v5 = useReactBinding(p2)

	useEffect(function()
		if not isRunning then
			return
		end

		local updatedConnection = nil
		local v6 = nil
		local thread = nil
		local v7 = false
		local v8 = true
		local v9 = FFlagController.get(p, v3.current)

		local function cancelUpdate() -- 3 equivalent calls inferred from this helper
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end

		local function updateFlag() -- 1 equivalent call inferred from this helper
			cancelUpdate() -- inferred equivalent call
			thread = task.defer(function()
				local v10 = v9()

				if v8 and v7 then
					if v then
						v5(v10)
					else
						setState(v10)
					end
				end

				thread = nil
			end)
		end

		local function setEnabled(flag: boolean)
			if not v8 or v7 == flag then
				return
			end

			v7 = flag
			cancelUpdate() -- inferred equivalent call

			if updatedConnection then
				updatedConnection:Disconnect()
				updatedConnection = nil
			end

			if flag then
				FFlagController.request(p)
				updatedConnection = FFlagController.Updated:Connect(updateFlag)
				updateFlag() -- inferred equivalent call
			end
		end

		if typeof(v2) == "table" then
			local v10 = v2
			v6 = __subscribeToBinding(v10, setEnabled)
			setEnabled(v10:getValue())
		else
			setEnabled(v2)
		end

		return function()
			v8 = false
			cancelUpdate() -- inferred equivalent call

			if v6 then
				v6()
			end

			if updatedConnection then
				updatedConnection:Disconnect()
			end
		end
	end, { p, v2, v })
	return if v then v4 else state
end

return useFFlag