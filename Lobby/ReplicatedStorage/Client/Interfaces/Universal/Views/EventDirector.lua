local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Definitions = require(ReplicatedStorage.Shared.Modules.LiveEvents.Definitions)
local EventDirector = require(script.Parent.Parent.Components.EventDirector)

local EventDirectorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.EventDirectorStore)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
require(script.Parent.Parent.Components.EventDirector.Types)
local useAtomSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtomSelector)
local useReplicatorValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatorValue)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)

local createElement = React.createElement
local channel = NewNetwork.Channel("EventDirector")

local function useDirectorRequests()
	local ref = React.useRef(true)
	local ref2 = React.useRef({})
	local ref3 = React.useRef({})
	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(nil)
	local state4, setState4 = React.useState(nil)

	React.useEffect(function()
		ref.current = true
		return function()
			ref.current = false

			for k in ref2.current do
				pcall(task.cancel, k)
			end

			table.clear(ref2.current)
		end
	end, {})

	local v = React.useCallback(function(state5)
		if not ref.current or state5.inFlight or state5.settled then
			return
		end

		state5.inFlight = true
		setState(function(p)
			return p + 1
		end)

		setState3(nil)
		setState4(nil)
		local thread = nil
		thread = task.defer(function()
			local success, result = pcall(function()
				return channel:invokeServer("Request", state5.body)
			end)

			ref2.current[thread] = nil
			state5.inFlight = false

			if not ref.current then
				return
			end

			setState(function(p)
				return p - 1
			end)

			if success and type(result) == "table" and type(result.ok) == "boolean" and result.retryable ~= true then
				state5.settled = true

				for k, v in ref3.current do
					if v.body.requestId == state5.body.requestId then
						table.remove(ref3.current, k)
						break
					end
				end

				setState2(#ref3.current > 0)

				if not result.ok then
					setState3((tostring(result.error or "The server rejected this request.")))
					return
				end

				local data = result.data or {}
				setState4(data.message)
				state5.onSuccess(data)
			else
				local v = false

				for _, v2 in ref3.current do
					if v2.body.requestId == state5.body.requestId then
						v = true
					end
				end

				if not v then
					table.insert(ref3.current, state5)
				end

				setState2(true)
				setState3((not success or type(result) ~= "table" or type(result.error) ~= "string") and "The request was not confirmed. Retry the same request before making further changes." or result.error)
			end
		end)
		ref2.current[thread] = true
	end, {})

	return React.useCallback(function(operation: string, options, onSuccess)
		local clone = table.clone(options or {})
		clone.operation = operation
		clone.requestId = HttpService:GenerateGUID(false)
		v({ body = clone, onSuccess = onSuccess })
	end, { v }), React.useCallback(function()
		if ref3.current[1] then
			v(ref3.current[1])
		end
	end, { v }), state > 0, state2, state3, state4
end

local function EventDirectorView(p)
	local state, setState = React.useState(false)
	local ref = React.useRef(0)
	local v = useAtomSelector(EventDirectorStore.getState, function(p2)
		return p2.open
	end)

	local state2, setState2 = React.useState("Connecting")
	local state3, setState3 = React.useState({ canRunCommands = false, canBroadcast = false })

	local v2, onRetry, busy, retryable, v3, message = useDirectorRequests()

	local v4 = useReplicatorValue(
		useTagReplicatorInstance(p.screen.Parent, "EventDirectorState", "EventDirectorState"),
		"Snapshot"
	)

	local v5 = React.useCallback(function()
		v2("bootstrap", nil, function(data)
			setState(true)
			setState2(data.environment or "Unknown environment")
			setState3({
				canRunCommands = data.canRunCommands == true,
				canBroadcast = data.canBroadcast == true,
				broadcastModes = data.broadcastModes,
				broadcastUnavailableReason = data.broadcastUnavailableReason,
				placeContext = data.placeContext,
				commandUnavailableReason = data.commandUnavailableReason
			})
		end)
	end, { v2 })

	React.useEffect(function()
		local liveEventControl = p.screen:GetAttribute("LiveEventControl")
		p.screen:SetAttribute("LiveEventControl", true)
		return function()
			p.screen:SetAttribute("LiveEventControl", liveEventControl)
		end
	end, { p.screen })

	React.useEffect(function()
		if not v then
			return
		end

		local displayOrder = p.screen.DisplayOrder
		p.setDisplayOrder(900000)
		return function()
			p.screen.DisplayOrder = displayOrder
		end
	end, { p.screen, p.setDisplayOrder, v })

	React.useEffect(function()
		EventDirectorStore.setAvailable(state or v4 ~= nil)
	end, { state, v4 })

	React.useEffect(function()
		return function()
			EventDirectorStore.setAvailable(false)
			EventDirectorStore.setOpen(false)
		end
	end, {})

	React.useEffect(function()
		local flag = true
		local v6 = nil
		local thread = task.defer(function()
			v6 = channel:onEvent("Open", function()
				if flag then
					EventDirectorStore.setOpen(true)
					v5()
				end
			end)

			if flag then
				v5()
			elseif v6 then
				v6()
			end
		end)
		return function()
			flag = false
			pcall(task.cancel, thread)

			if v6 then
				v6()
			end
		end
	end, { v5 })

	React.useEffect(function()
		if state or busy or not retryable or ref.current >= 3 then
			return
		end

		local v6 = math.min(ref.current + 1, 2)
		local thread = task.delay(v6, function()
			ref.current += 1
			onRetry()
		end)
		return function()
			pcall(task.cancel, thread)
		end
	end, { state, busy, retryable, onRetry })

	local clone = table.clone(v4 or { phase = "Hydrating", environment = state2 })
	clone.error = v3 or clone.error
	clone.message = message
	local clone2 = table.clone(state3)
	local canRunCommands

	if v4 == nil then
		canRunCommands = false
	elseif v4.canRunCommands == nil then
		canRunCommands = state3.canRunCommands == true
	else
		canRunCommands = v4.canRunCommands
	end

	clone2.canRunCommands = canRunCommands
	local canBroadcast

	if v4 == nil then
		canBroadcast = false
	elseif v4.canBroadcast == nil then
		canBroadcast = state3.canBroadcast == true
	else
		canBroadcast = v4.canBroadcast
	end

	clone2.canBroadcast = canBroadcast
	local broadcastModes

	if v4 and v4.broadcastModes then
		broadcastModes = v4.broadcastModes
	else
		broadcastModes = state3.broadcastModes
	end

	clone2.broadcastModes = broadcastModes

	if v4 and v4.canBroadcast ~= nil then
		clone2.broadcastUnavailableReason = v4.broadcastUnavailableReason
	end

	if v4 and v4.canRunCommands ~= nil then
		clone2.commandUnavailableReason = v4.commandUnavailableReason
	end

	if state or v4 then
		local function control(p2: string, options)
			local clone3 = table.clone(options or {})
			clone3.expectedRevision = clone3.revision
			clone3.revision = nil
			local runId

			if v4 then
				runId = v4.runId
			end

			clone3.runId = runId
			local controlRevision

			if v4 then
				controlRevision = v4.controlRevision
			end

			clone3.controlRevision = controlRevision
			v2(p2, clone3, function() end)
		end

		return createElement(React.Fragment, {}, {
			Panel = v and createElement("Frame", {
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Active = true
			}, {
				Director = createElement(EventDirector, {
					actions = Definitions.Actions,
					status = clone,
					busy = busy,
					retryable = retryable,
					onRetry = onRetry,
					capabilities = clone2,
					onRunCommand = function(data)
						local v6 = {
							actionId = data.actionId,
							version = data.version,
							target = data.target,
							parameters = data.parameters,
							runId = 0,
							controlRevision = 0
						}
						local runId

						if v4 then
							runId = v4.runId
						end

						v6.runId = runId
						local controlRevision

						if v4 then
							controlRevision = v4.controlRevision
						end

						v6.controlRevision = controlRevision
						v2("run-command", v6, function() end)
					end,
					onAction = control,
					onClose = function()
						EventDirectorStore.setOpen(false)
					end
				})
			})
		})
	end

	return nil
end

return EventDirectorView