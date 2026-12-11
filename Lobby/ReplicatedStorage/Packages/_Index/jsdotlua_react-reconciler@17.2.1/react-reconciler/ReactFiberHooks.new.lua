local function unimplemented(p: string) -- 1 equivalent call inferred from this helper
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("UNIMPLEMENTED ERROR: " .. p)
	error("FIXME (roblox): " .. p .. " is unimplemented")
end
local __DEV__ = _G.__DEV__
local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error
local object = luaupolyfill.Object

local react = require(script.Parent.Parent:WaitForChild("react"))
local createRef = react.createRef
local react2 = require(script.Parent.Parent:WaitForChild("react"))
local createBinding = react2.createBinding

local Shared = require(script.Parent.Parent:WaitForChild("shared"))
local console = Shared.console

require(script.Parent.Parent:WaitForChild("shared"))

require(script.Parent:WaitForChild("ReactInternalTypes"))

local ReactFiberLane = require(script.Parent:WaitForChild("ReactFiberLane"))

local ReactHookEffectTags = require(script.Parent:WaitForChild("ReactHookEffectTags"))

local Shared2 = require(script.Parent.Parent:WaitForChild("shared"))
local reactSharedInternals = Shared2.ReactSharedInternals
local Shared3 = require(script.Parent.Parent:WaitForChild("shared"))
local reactFeatureFlags = Shared3.ReactFeatureFlags
local enableDebugTracing = reactFeatureFlags.enableDebugTracing
local enableSchedulingProfiler = reactFeatureFlags.enableSchedulingProfiler
local enableNewReconciler = reactFeatureFlags.enableNewReconciler

local enableDoubleInvokingEffects = reactFeatureFlags.enableDoubleInvokingEffects

local ReactTypeOfMode = require(script.Parent:WaitForChild("ReactTypeOfMode"))
local DebugTracingMode = ReactTypeOfMode.DebugTracingMode
local NoLane = ReactFiberLane.NoLane
local NoLanes = ReactFiberLane.NoLanes

local isSubsetOfLanes = ReactFiberLane.isSubsetOfLanes
local mergeLanes = ReactFiberLane.mergeLanes
local removeLanes = ReactFiberLane.removeLanes
local markRootEntangled = ReactFiberLane.markRootEntangled
local markRootMutableRead = ReactFiberLane.markRootMutableRead

local ReactFiberNewContextnew = require(script.Parent:WaitForChild("ReactFiberNewContext.new"))
local readContext = ReactFiberNewContextnew.readContext
local ReactFiberFlags = require(script.Parent:WaitForChild("ReactFiberFlags"))
local Update = ReactFiberFlags.Update
local Passive = ReactFiberFlags.Passive
local PassiveStatic = ReactFiberFlags.PassiveStatic
local MountLayoutDev = ReactFiberFlags.MountLayoutDev
local MountPassiveDev = ReactFiberFlags.MountPassiveDev
local HasEffect = ReactHookEffectTags.HasEffect
local Layout = ReactHookEffectTags.Layout
local passive = ReactHookEffectTags.Passive
local ReactFiberWorkLoopnew = require(script.Parent:WaitForChild("ReactFiberWorkLoop.new"))

local warnIfNotCurrentlyActingUpdatesInDEV = ReactFiberWorkLoopnew.warnIfNotCurrentlyActingUpdatesInDEV
local scheduleUpdateOnFiber = ReactFiberWorkLoopnew.scheduleUpdateOnFiber
local warnIfNotScopedWithMatchingAct = ReactFiberWorkLoopnew.warnIfNotScopedWithMatchingAct
local requestEventTime = ReactFiberWorkLoopnew.requestEventTime
local requestUpdateLane = ReactFiberWorkLoopnew.requestUpdateLane
local markSkippedUpdateLanes = ReactFiberWorkLoopnew.markSkippedUpdateLanes
local getWorkInProgressRoot = ReactFiberWorkLoopnew.getWorkInProgressRoot

local warnIfNotCurrentlyActingEffectsInDEV = ReactFiberWorkLoopnew.warnIfNotCurrentlyActingEffectsInDEV

local Shared4 = require(script.Parent.Parent:WaitForChild("shared"))
local invariant = Shared4.invariant
local Shared5 = require(script.Parent.Parent:WaitForChild("shared"))
local getComponentName = Shared5.getComponentName

local function is(p, p2): boolean -- 9 equivalent calls inferred from this helper
	if p == p2 and (p ~= 0 or 1 / p == 1 / p2) then
		return true
	elseif p == p then
		return false
	else
		return p2 ~= p2
	end
end

local ReactFiberBeginWorknew = require(script.Parent:WaitForChild("ReactFiberBeginWork.new"))
local markWorkInProgressReceivedUpdate = ReactFiberBeginWorknew.markWorkInProgressReceivedUpdate

local ReactFiberHydrationContextnew = require(script.Parent:WaitForChild("ReactFiberHydrationContext.new"))
local getIsHydrating = ReactFiberHydrationContextnew.getIsHydrating

local ReactFiberHostConfig = require(script.Parent:WaitForChild("ReactFiberHostConfig"))
local makeClientId = ReactFiberHostConfig.makeClientId

local ReactMutableSourcenew = require(script.Parent:WaitForChild("ReactMutableSource.new"))
local warnAboutMultipleRenderersDEV = ReactMutableSourcenew.warnAboutMultipleRenderersDEV
local getWorkInProgressVersion = ReactMutableSourcenew.getWorkInProgressVersion
local setWorkInProgressVersion = ReactMutableSourcenew.setWorkInProgressVersion
local markSourceAsDirty = ReactMutableSourcenew.markSourceAsDirty

local DebugTracing = require(script.Parent:WaitForChild("DebugTracing"))
local logStateUpdateScheduled = DebugTracing.logStateUpdateScheduled
local SchedulingProfiler = require(script.Parent:WaitForChild("SchedulingProfiler"))
local markStateUpdateScheduled = SchedulingProfiler.markStateUpdateScheduled

local reactCurrentDispatcher = reactSharedInternals.ReactCurrentDispatcher

local v = __DEV__ and {} or nil

local New = {}

local v2 = NoLanes

local v3 = nil

local v4 = nil

local v5 = nil

local flag = false

local flag2 = false

local v6 = nil

local debugHookTypes = nil
local count = 0

local current2 = nil
local current3 = nil
local current4 = nil
local v7 = nil
local current5 = nil
local current6 = nil
local current7 = nil

local function getHighestIndex(items) -- 2 equivalent calls inferred from this helper
	local highestIndex = 0

	for k, _ in items do
		if highestIndex < k then
			highestIndex = k
		end
	end

	return highestIndex
end

local function isArrayOrSparseArray(items): boolean -- 1 equivalent call inferred from this helper
	if type(items) ~= "table" then
		return false
	end

	for k, _ in items do
		if type(k) ~= "number" then
			return false
		end
	end

	return true
end

local function mountHookTypesDev() -- 26 equivalent calls inferred from this helper
	if __DEV__ then
		local v8 = v6

		if debugHookTypes == nil then
			debugHookTypes = { v8 }
		else
			table.insert(debugHookTypes, v8)
		end
	end
end

function updateHookTypesDev()
	if __DEV__ then
		local v8 = v6

		if debugHookTypes ~= nil then
			count += 1

			if debugHookTypes[count] ~= v8 then
				warnOnHookMismatchInDev(v8)
			end
		end
	end
end

local function checkDepsAreArrayDev(items) -- 6 equivalent calls inferred from this helper
	if __DEV__ and items ~= nil and not isArrayOrSparseArray(items) then -- inferred equivalent call
		console.error(
			"%s received a final argument that is not an array (instead, received `%s`). When specified, the final argument must be an array.",
			v6,
			(type(items))
		)
	end
end

function warnOnHookMismatchInDev(p)
	if __DEV__ then
		local v8 = getComponentName(v3.type) or "Component"

		if not v[v8] then
			v[v8] = true

			if debugHookTypes ~= nil then
				local v9 = ""

				for i = 1, count do
					local v10 = debugHookTypes[i]

					local v11 = if i == count then p else v10

					local v12 = tostring(i) .. ". " .. (v10 or "undefined")

					while string.len(v12) < 30 do
						v12 ..= " "
					end

					v9 ..= v12 .. v11 .. "\n"
				end

				console.error(
					"React has detected a change in the order of Hooks called by %s. This will lead to bugs and errors if not fixed. For more information, read the Rules of Hooks: https://reactjs.org/link/rules-of-hooks\n\n   Previous render            Next render\n   ------------------------------------------------------\n%s   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\n",
					v8,
					v9
				)
			end
		end
	end
end

local function throwInvalidHookError()
	error(err.new([[
Invalid hook call. Hooks can only be called inside of the body of a function component. This could happen for one of the following reasons:
1. You might have mismatching versions of React and the renderer (such as React DOM)
2. You might be breaking the Rules of Hooks
3. You might have more than one copy of React in the same app
See https://reactjs.org/link/invalid-hook-call for tips about how to debug and fix this problem.]]))
end

local function areHookInputsEqual(list, list2): boolean
	if list2 == nil then
		if __DEV__ then
			console.error(
				"%s received a final argument during this render, but not during the previous render. Even though the final argument is optional, its type cannot change between renders.",
				v6
			)
		end

		return false
	else
		local highestIndex = getHighestIndex(list) -- inferred equivalent call
		local highestIndex2 = getHighestIndex(list2) -- inferred equivalent call

		if highestIndex ~= highestIndex2 then
			return false
		end

		for i = 1, math.min(highestIndex2, highestIndex) do
			if not is(list[i], list2[i]) then -- inferred equivalent call
				return false
			end
		end

		return true
	end
end

function New:bailoutHooks(p, p2)
	p.updateQueue = self.updateQueue

	if __DEV__ and enableDoubleInvokingEffects then
		p.flags = bit32.band(p.flags, (bit32.bnot((bit32.bor(MountPassiveDev, Passive, MountLayoutDev, Update)))))
	else
		p.flags = bit32.band(p.flags, (bit32.bnot((bit32.bor(Passive, Update)))))
	end

	self.lanes = removeLanes(self.lanes, p2)
end

local v8 = false
function New.resetHooksAfterThrow()
	reactCurrentDispatcher.current = New.ContextOnlyDispatcher

	if flag then
		local v9 = v3.memoizedState

		while v9 ~= nil do
			local queue = v9.queue

			if queue ~= nil then
				queue.pending = nil
			end

			v9 = v9.next
		end

		flag = false
	end

	v2 = NoLanes
	v3 = nil

	v4 = nil
	v5 = nil

	if __DEV__ then
		debugHookTypes = nil
		count = 0

		v6 = nil

		v8 = false
	end

	flag2 = false
end

local function mountWorkInProgressHook() -- 8 equivalent calls inferred from this helper
	local v9 = {
		memoizedState = nil,
		baseState = nil,
		baseQueue = nil,
		queue = nil,
		next = nil
	}

	if v5 == nil then
		v3.memoizedState = v9
	else
		v5.next = v9
	end

	v5 = v9

	return v5
end

local function updateWorkInProgressHook()
	local v9

	if v4 == nil then
		local alternate = v3.alternate

		if alternate ~= nil then
			v9 = alternate.memoizedState
		end
	else
		v9 = v4.next
	end

	local v10 = if v5 == nil then v3.memoizedState else v5.next

	if v10 == nil then
		if v9 == nil then
			error(err.new("Rendered more hooks than during the previous render."))
		end

		v4 = v9

		local v11 = {
			memoizedState = v4.memoizedState,
			baseState = v4.baseState,
			baseQueue = v4.baseQueue,
			queue = v4.queue,
			next = nil
		}

		if v5 == nil then
			v5 = v11
			v3.memoizedState = v11
		else
			v5.next = v11
			v5 = v11
		end
	else
		v5 = v10
		local _next = v5.next

		v4 = v9
	end

	return v5
end

function basicStateReducer(p, callback)
	if type(callback) == "function" then
		return callback(p)
	end

	return callback
end

function mountReducer(lastRenderedReducer, baseState, callback)
	local v9 = mountWorkInProgressHook() -- inferred equivalent call

	if callback ~= nil then
		baseState = callback(baseState)
	end

	v9.baseState = baseState
	v9.memoizedState = v9.baseState

	local queue = {
		pending = nil,
		dispatch = nil,
		lastRenderedReducer = lastRenderedReducer,
		lastRenderedState = baseState
	}

	v9.queue = queue

	local v10 = v3

	local function fn(p, ...)
		dispatchAction(v10, queue, p, ...)
	end
	queue.dispatch = fn

	return v9.memoizedState, fn
end

function updateReducer(lastRenderedReducer, _, _)
	local v9 = updateWorkInProgressHook()
	local queue = v9.queue

	assert(queue ~= nil, "Should have a queue. This is likely a bug in React. Please file an issue.")

	queue.lastRenderedReducer = lastRenderedReducer

	local v10 = v4

	local v11 = v10.baseQueue

	local pending = queue.pending

	if pending ~= nil then
		if v11 ~= nil then
			local nextNode = v11.next
			v11.next = pending.next
			pending.next = nextNode
		end

		v10.baseQueue = pending
		queue.pending = nil
		v11 = pending
	end

	if v11 ~= nil then
		local nextNode = v11.next
		local v12 = v10.baseState
		local v13 = nextNode
		local baseQueue = nil
		local nextNode2 = nil
		local baseState = nil

		repeat
			local lane = v13.lane

			if bit32.band(v2, lane) == lane then
				if baseQueue ~= nil then
					baseQueue.next = {
						lane = NoLane,
						action = v13.action,
						eagerReducer = v13.eagerReducer,
						eagerState = v13.eagerState,
						next = nil
					}
					baseQueue = baseQueue.next
				end

				if v13.eagerReducer == lastRenderedReducer then
					v12 = v13.eagerState
				else
					v12 = lastRenderedReducer(v12, v13.action)
				end
			else
				local nextNode3 = {
					lane = lane,
					action = v13.action,
					eagerReducer = v13.eagerReducer,
					eagerState = v13.eagerState,
					next = nil
				}

				if baseQueue == nil then
					baseState = v12
					nextNode2 = nextNode3
					baseQueue = nextNode2
				else
					baseQueue.next = nextNode3
					baseQueue = baseQueue.next
				end

				v3.lanes = mergeLanes(v3.lanes, lane)
				markSkippedUpdateLanes(lane)
			end

			v13 = v13.next
		until v13 == nil or v13 == nextNode

		if baseQueue == nil then
			baseState = v12
		else
			baseQueue.next = nextNode2
		end

		if not is(v12, v9.memoizedState) then -- inferred equivalent call
			markWorkInProgressReceivedUpdate()
		end

		v9.memoizedState = v12
		v9.baseState = baseState
		v9.baseQueue = baseQueue

		queue.lastRenderedState = v12
	end

	local dispatch = queue.dispatch

	return v9.memoizedState, dispatch
end

function rerenderReducer(lastRenderedReducer, _, _)
	local v9 = updateWorkInProgressHook()
	local queue = v9.queue

	assert(queue ~= nil, "Should have a queue. This is likely a bug in React. Please file an issue.")

	queue.lastRenderedReducer = lastRenderedReducer

	local dispatch = queue.dispatch
	local pending = queue.pending
	local memoizedState = v9.memoizedState

	if pending == nil then
		return memoizedState, dispatch
	end

	queue.pending = nil

	local nextNode = pending.next
	local v10 = nextNode

	repeat
		memoizedState = lastRenderedReducer(memoizedState, v10.action)
		v10 = v10.next
	until v10 == nextNode

	if not is(memoizedState, v9.memoizedState) then -- inferred equivalent call
		markWorkInProgressReceivedUpdate()
	end

	v9.memoizedState = memoizedState

	if v9.baseQueue == nil then
		v9.baseState = memoizedState
	end

	queue.lastRenderedState = memoizedState

	return memoizedState, dispatch
end

function readFromUnsubcribedMutableSource(p, p2, callback)
	if __DEV__ then
		warnAboutMultipleRenderersDEV(p2)
	end

	local version = p2._getVersion(p2._source)

	local workInProgressVersion = getWorkInProgressVersion(p2)
	local v9

	if workInProgressVersion == nil then
		v9 = isSubsetOfLanes(v2, p.mutableReadLanes)

		if v9 then
			setWorkInProgressVersion(p2, version)
		end
	else
		v9 = workInProgressVersion == version
	end

	if v9 then
		local v10 = callback(p2._source)

		if __DEV__ and type(v10) == "function" then
			console.error("Mutable source should not return a function as the snapshot value. Functions may close over mutable values and cause tearing.")
		end

		return v10
	end

	markSourceAsDirty(p2)

	error(err.new("Cannot read from mutable source during the current render without tearing. This is a bug in React. Please file an issue."))
end

function useMutableSource(p, source2, getSnapshot, subscribe2)
	local workInProgressRoot = getWorkInProgressRoot()
	invariant(
		workInProgressRoot ~= nil,
		"Expected a work-in-progress root. This is a bug in React. Please file an issue."
	)

	local getVersion = source2._getVersion
	local version = getVersion(source2._source)

	local current = reactCurrentDispatcher.current

	assert(current ~= nil, "dispatcher was nil, this is a bug in React")

	local state, setState = current.useState(function()
		return readFromUnsubcribedMutableSource(workInProgressRoot, source2, getSnapshot)
	end)

	local v9 = state

	local v10 = v5

	local memoizedState = p.memoizedState

	if memoizedState.refs == nil then
		error((tostring(debug.traceback())))
	end

	local refs = memoizedState.refs
	local getSnapshot2 = refs.getSnapshot
	local source = memoizedState.source
	local subscribe = memoizedState.subscribe

	local v11 = v3

	p.memoizedState = { refs = refs, source = source2, subscribe = subscribe2 }

	current.useEffect(function()
		refs.getSnapshot = getSnapshot

		refs.setSnapshot = setState

		if not is(version, getVersion(source2._source)) then -- inferred equivalent call
			local snapshot = getSnapshot(source2._source)

			if __DEV__ and type(snapshot) == "function" then
				console.error("Mutable source should not return a function as the snapshot value. Functions may close over mutable values and cause tearing.")
			end

			if not is(v9, snapshot) then -- inferred equivalent call
				setState(snapshot)

				markRootMutableRead(workInProgressRoot, (requestUpdateLane(v11)))
			end

			markRootEntangled(workInProgressRoot, workInProgressRoot.mutableReadLanes)
		end
	end, { getSnapshot, source2, subscribe2 })

	current.useEffect(function()
		local function fn()
			local getSnapshot3 = refs.getSnapshot
			local setSnapshot = refs.setSnapshot

			local success, result = pcall(function()
				setSnapshot(getSnapshot3(source2._source))

				markRootMutableRead(workInProgressRoot, (requestUpdateLane(v11)))
			end)

			if not success then
				setSnapshot(function()
					error(result)
				end)
			end
		end

		local v12 = subscribe2(source2._source, fn)

		if __DEV__ and type(v12) ~= "function" then
			console.error("Mutable source subscribe function must return an unsubscribe function.")
		end

		return v12
	end, { source2, subscribe2 })
	local queue, v12

	if is(getSnapshot2, getSnapshot) then -- inferred equivalent call
		if is(source, source2) then -- inferred equivalent call
			if not is(subscribe, subscribe2) then -- inferred equivalent call
				queue = {
					pending = nil,
					dispatch = nil,
					lastRenderedReducer = basicStateReducer,
					lastRenderedState = v9
				}

				v12 = v3

				setState = function(...)
					dispatchAction(v12, queue, ...)
				end
				queue.dispatch = setState
				v10.queue = queue
				v10.baseQueue = nil
				v9 = readFromUnsubcribedMutableSource(workInProgressRoot, source2, getSnapshot)
				v10.baseState = v9
				v10.memoizedState = v10.baseState
			end
		else
			queue = {
				pending = nil,
				dispatch = nil,
				lastRenderedReducer = basicStateReducer,
				lastRenderedState = v9
			}

			v12 = v3

			setState = function(...)
				dispatchAction(v12, queue, ...)
			end
			queue.dispatch = setState
			v10.queue = queue
			v10.baseQueue = nil
			v9 = readFromUnsubcribedMutableSource(workInProgressRoot, source2, getSnapshot)
			v10.baseState = v9
			v10.memoizedState = v10.baseState
		end
	else
		queue = {
			pending = nil,
			dispatch = nil,
			lastRenderedReducer = basicStateReducer,
			lastRenderedState = v9
		}

		v12 = v3

		setState = function(...)
			dispatchAction(v12, queue, ...)
		end
		queue.dispatch = setState
		v10.queue = queue
		v10.baseQueue = nil
		v9 = readFromUnsubcribedMutableSource(workInProgressRoot, source2, getSnapshot)
		v10.baseState = v9
		v10.memoizedState = v10.baseState
	end

	return v9
end

function mountMutableSource(source, getSnapshot, subscribe)
	local v9 = mountWorkInProgressHook() -- inferred equivalent call
	v9.memoizedState = {
		refs = { getSnapshot = getSnapshot, setSnapshot = nil },
		source = source,
		subscribe = subscribe
	}

	return useMutableSource(v9, source, getSnapshot, subscribe)
end

function updateMutableSource(p, p2, p3)
	local v9 = updateWorkInProgressHook()
	return useMutableSource(v9, p, p2, p3)
end

function mountState(baseState)
	local v9 = mountWorkInProgressHook() -- inferred equivalent call

	if type(baseState) == "function" then
		baseState = baseState()
	end

	v9.baseState = baseState
	v9.memoizedState = v9.baseState
	local queue = {
		pending = nil,
		dispatch = nil,
		lastRenderedReducer = basicStateReducer,
		lastRenderedState = baseState
	}

	v9.queue = queue

	local v10 = v3
	local function fn(p, ...)
		dispatchAction(v10, queue, p, ...)
	end
	queue.dispatch = fn

	return v9.memoizedState, fn
end

function updateState(p)
	return updateReducer(basicStateReducer, p)
end

function rerenderState(p)
	return rerenderReducer(basicStateReducer, p)
end

local function pushEffect(tag, create, destroy, deps)
	local v9 = {
		tag = tag,
		create = create,
		destroy = destroy,
		deps = deps,
		next = nil
	}

	local updateQueue = v3.updateQueue

	if updateQueue == nil then
		local updateQueue2 = { lastEffect = nil }

		v3.updateQueue = updateQueue2
		v9.next = v9
		updateQueue2.lastEffect = v9
		return v9
	else
		local lastEffect = updateQueue.lastEffect

		if lastEffect == nil then
			updateQueue.lastEffect = v9
			v9.next = v9
			return v9
		else
			local nextNode = lastEffect.next
			lastEffect.next = v9
			v9.next = nextNode
			updateQueue.lastEffect = v9

			return v9
		end
	end
end

function mountBinding(p)
	local v9 = mountWorkInProgressHook() -- inferred equivalent call
	local binding, v10 = createBinding(p)

	v9.memoizedState = { binding, v10 }
	return binding, v10
end

function updateBinding(_)
	return unpack(updateWorkInProgressHook().memoizedState)
end

function mountRef(current)
	local v9 = mountWorkInProgressHook() -- inferred equivalent call
	local ref = createRef()
	ref.current = current

	v9.memoizedState = ref
	return ref
end

function updateRef(_)
	return updateWorkInProgressHook().memoizedState
end

local function mountEffectImpl(p, layout, fn, joined) -- 4 equivalent calls inferred from this helper
	local v9 = mountWorkInProgressHook() -- inferred equivalent call
	v3.flags = bit32.bor(v3.flags, p)

	v9.memoizedState = pushEffect(bit32.bor(HasEffect, layout), fn, nil, joined)
end

function updateEffectImpl(p, tag, create, deps)
	local v9 = updateWorkInProgressHook()
	local destroy

	if v4 ~= nil then
		local memoizedState = v4.memoizedState
		destroy = memoizedState.destroy

		if deps ~= nil and areHookInputsEqual(deps, memoizedState.deps) then
			v9.memoizedState = pushEffect(tag, create, destroy, deps)
			return
		end
	end

	v3.flags = bit32.bor(v3.flags, p)

	v9.memoizedState = pushEffect(bit32.bor(HasEffect, tag), create, destroy, deps)
end

local function mountEffect(create, deps)
	if __DEV__ and (type(_G.jest) ~= "nil" or _G.__TESTEZ_RUNNING_TEST__) then
		warnIfNotCurrentlyActingEffectsInDEV(v3)
	end

	if __DEV__ and enableDoubleInvokingEffects then
		mountEffectImpl(bit32.bor(MountPassiveDev, Passive, PassiveStatic), passive, create, deps) -- inferred equivalent call
	else
		mountEffectImpl(bit32.bor(Passive, PassiveStatic), passive, create, deps) -- inferred equivalent call
	end
end

local function updateEffect(callback, p)
	if __DEV__ and (type(_G.jest) ~= "nil" or _G.__TESTEZ_RUNNING_TEST__) then
		warnIfNotCurrentlyActingEffectsInDEV(v3)
	end

	updateEffectImpl(Passive, passive, callback, p)
end

local function mountLayoutEffect(create, deps)
	if __DEV__ and enableDoubleInvokingEffects then
		mountEffectImpl(bit32.bor(MountLayoutDev, Update), Layout, create, deps) -- inferred equivalent call
	else
		mountEffectImpl(Update, Layout, create, deps) -- inferred equivalent call
	end
end

local function updateLayoutEffect(callback, p)
	updateEffectImpl(Update, Layout, callback, p)
end

function imperativeHandleEffect(callback, callback2)
	if callback2 ~= nil and type(callback2) == "function" then
		callback2((callback()))
		return function()
			return callback2(nil)
		end
	end

	if callback2 == nil then
		return nil
	end

	if __DEV__ then
		local v9

		if getmetatable(callback2) == nil then
			v9 = false
		else
			v9 = #object.keys(callback2) == 0
		end

		if not v9 then
			console.error(
				"Expected useImperativeHandle() first argument to either be a ref callback or React.createRef() object. Instead received: %s.",
				"an object with keys {" .. array.join(object.keys(callback2), ", ") .. "}"
			)
		end
	end

	callback2.current = callback()
	return function()
		callback2.current = nil
	end
end

function mountImperativeHandle(p, callback, p2)
	if __DEV__ and type(callback) ~= "function" then
		console.error(
			"Expected useImperativeHandle() second argument to be a function that creates a handle. Instead received: %s.",
			callback == nil and "nil" or type(callback)
		)
	end

	local joined

	if p2 ~= nil then
		joined = array.concat(p2, { p })
	end

	if __DEV__ and enableDoubleInvokingEffects then
		return mountEffectImpl(bit32.bor(MountLayoutDev, Update), Layout, function()
			return imperativeHandleEffect(callback, p)
		end, joined)
	end

	return mountEffectImpl(Update, Layout, function()
		return imperativeHandleEffect(callback, p)
	end, joined)
end

function updateImperativeHandle(p, callback, p2)
	if __DEV__ and type(callback) ~= "function" then
		local v9 = not callback and "nil" or type(callback)

		console.error(
			"Expected useImperativeHandle() second argument to be a function that creates a handle. Instead received: %s.",
			v9
		)
	end

	local clone

	if p2 ~= nil then
		clone = table.clone(p2)
		table.insert(clone, p)
	end

	return updateEffectImpl(Update, Layout, function()
		return imperativeHandleEffect(callback, p)
	end, clone)
end

function mountDebugValue(_, _) end

local mountDebugValue2 = mountDebugValue

function mountCallback(p, p2)
	local mountWorkInProgressHook_2 = mountWorkInProgressHook() -- inferred equivalent call
	mountWorkInProgressHook_2.memoizedState = { p, p2 }
	return p
end

function updateCallback(p, p2)
	local v9 = updateWorkInProgressHook()

	local memoizedState = v9.memoizedState

	if memoizedState ~= nil and p2 ~= nil and areHookInputsEqual(p2, memoizedState[2]) then
		return memoizedState[1]
	end

	v9.memoizedState = { p, p2 }
	return p
end

function mountMemo(callback, p)
	local v9 = mountWorkInProgressHook() -- inferred equivalent call
	local v10 = { callback() }
	v9.memoizedState = { v10, p }
	return unpack(v10)
end

function updateMemo(callback, p)
	local v9 = updateWorkInProgressHook()

	local memoizedState = v9.memoizedState

	if memoizedState ~= nil and p ~= nil and areHookInputsEqual(p, memoizedState[2]) then
		return unpack(memoizedState[1])
	end

	local v10 = { callback() }
	v9.memoizedState = { v10, p }
	return unpack(v10)
end

function New.getIsUpdatingOpaqueValueInRenderPhaseInDEV(): nil | boolean
	return if __DEV__ then false else nil
end

function mountOpaqueIdentifier()
	local v9 = nil

	if __DEV__ then
		console.warn("!!! unimplemented: warnOnOpaqueIdentifierAccessInDEV")
	else
		v9 = makeClientId
	end

	if getIsHydrating() then
		unimplemented("ReactFiberHooks: getIsHydrating() true") -- inferred equivalent call
		return nil
	else
		local v10 = v9()
		mountState(v10)
		return v10
	end
end

function updateOpaqueIdentifier()
	local v9, _ = updateState(nil)
	return v9
end

function rerenderOpaqueIdentifier()
	local v9, _ = rerenderState(nil)
	return v9
end

function dispatchAction(data, state, action, ...)
	if __DEV__ then
		local v9

		if select("#", ...) == 1 then
			v9 = select(1, ...)
		end

		if type(v9) == "function" then
			console.error("State updates from the useState() and useReducer() Hooks don't support the second callback argument. To execute a side effect after rendering, declare it in the component body with useEffect().")
		end
	end

	local v9 = requestEventTime()
	local lane = requestUpdateLane(data)

	local v10 = {
		lane = lane,
		action = action,
		eagerReducer = nil,
		eagerState = nil,
		next = nil
	}

	local pending = state.pending

	if pending == nil then
		v10.next = v10
	else
		v10.next = pending.next
		pending.next = v10
	end

	state.pending = v10

	local alternate = data.alternate

	if data == v3 or alternate ~= nil and alternate == v3 then
		flag = true
		flag2 = true
	else
		if data.lanes == NoLanes and (alternate == nil or alternate.lanes == NoLanes) then
			local lastRenderedReducer = state.lastRenderedReducer

			if lastRenderedReducer ~= nil then
				local current

				if __DEV__ then
					current = reactCurrentDispatcher.current
					reactCurrentDispatcher.current = current6
				end

				local lastRenderedState = state.lastRenderedState

				local success, result = pcall(lastRenderedReducer, lastRenderedState, action)

				if success then
					v10.eagerReducer = lastRenderedReducer
					v10.eagerState = result
				end

				if __DEV__ then
					reactCurrentDispatcher.current = current
				end

				if is(result, lastRenderedState) then -- inferred equivalent call
					return
				end
			end
		end

		if __DEV__ and (type(_G.jest) ~= "nil" or _G.__TESTEZ_RUNNING_TEST__) then
			warnIfNotScopedWithMatchingAct(data)
			warnIfNotCurrentlyActingUpdatesInDEV(data)
		end

		scheduleUpdateOnFiber(data, lane, v9)
	end

	if __DEV__ and enableDebugTracing and bit32.band(data.mode, DebugTracingMode) ~= 0 then
		logStateUpdateScheduled(getComponentName(data.type) or "Unknown", lane, action)
	end

	if enableSchedulingProfiler then
		markStateUpdateScheduled(data, lane)
	end
end

local v9 = {
	readContext = readContext,
	useCallback = throwInvalidHookError,
	useContext = throwInvalidHookError,
	useEffect = throwInvalidHookError,
	useImperativeHandle = throwInvalidHookError,
	useLayoutEffect = throwInvalidHookError,
	useMemo = throwInvalidHookError,
	useReducer = throwInvalidHookError,
	useRef = throwInvalidHookError,
	useBinding = throwInvalidHookError,
	useState = throwInvalidHookError,
	useDebugValue = throwInvalidHookError,
	useMutableSource = throwInvalidHookError,
	useOpaqueIdentifier = throwInvalidHookError,
	unstable_isNewReconciler = enableNewReconciler
}

New.ContextOnlyDispatcher = v9

local v10 = {
	readContext = readContext,
	useCallback = mountCallback,
	useContext = readContext,
	useEffect = mountEffect,
	useImperativeHandle = mountImperativeHandle,
	useLayoutEffect = mountLayoutEffect,
	useMemo = mountMemo,
	useReducer = mountReducer,
	useRef = mountRef,
	useBinding = mountBinding,
	useState = mountState,
	useDebugValue = mountDebugValue,
	useMutableSource = mountMutableSource,
	useOpaqueIdentifier = mountOpaqueIdentifier,
	unstable_isNewReconciler = enableNewReconciler
}

local v11 = {
	readContext = readContext,
	useCallback = updateCallback,
	useContext = readContext,
	useEffect = updateEffect,
	useImperativeHandle = updateImperativeHandle,
	useLayoutEffect = updateLayoutEffect,
	useMemo = updateMemo,
	useReducer = updateReducer,
	useRef = updateRef,
	useBinding = updateBinding,
	useState = updateState,
	useDebugValue = mountDebugValue2,
	useMutableSource = updateMutableSource,
	useOpaqueIdentifier = updateOpaqueIdentifier,
	unstable_isNewReconciler = enableNewReconciler
}

local v12 = {
	readContext = readContext,
	useCallback = updateCallback,
	useContext = readContext,
	useEffect = updateEffect,
	useImperativeHandle = updateImperativeHandle,
	useLayoutEffect = updateLayoutEffect,
	useMemo = updateMemo,
	useReducer = rerenderReducer,
	useRef = updateRef,
	useBinding = updateBinding,
	useState = rerenderState,
	useDebugValue = mountDebugValue2,
	useMutableSource = updateMutableSource,
	useOpaqueIdentifier = rerenderOpaqueIdentifier,
	unstable_isNewReconciler = enableNewReconciler
}

local function fn() -- 3 equivalent calls inferred from this helper
	console.error("Context can only be read while React is rendering. In classes, you can read it in the render method or getDerivedStateFromProps. In function components, you can read it directly in the function body, but not inside Hooks like useReducer() or useMemo().")
end

local function fn2() -- 39 equivalent calls inferred from this helper
	console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
end

if __DEV__ then
	current2 = {
		readContext = function(p, p2)
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v6 = "useCallback"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(p2) -- inferred equivalent call
			return mountCallback(p, p2)
		end,
		useContext = function(p, p2)
			v6 = "useContext"
			mountHookTypesDev() -- inferred equivalent call
			return readContext(p, p2)
		end,
		useEffect = function(create, deps)
			v6 = "useEffect"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			return mountEffect(create, deps)
		end,
		useImperativeHandle = function(p, callback, p2)
			v6 = "useImperativeHandle"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(p2) -- inferred equivalent call
			return mountImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(create, deps)
			v6 = "useLayoutEffect"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			return mountLayoutEffect(create, deps)
		end,
		useMemo = function(callback, p)
			v6 = "useMemo"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(p) -- inferred equivalent call
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current5

			local v13 = { pcall(mountMemo, callback, p) }
			reactCurrentDispatcher.current = current

			if not v13[1] then
				error(v13[2])
			end

			return unpack(v13, 2)
		end,
		useReducer = function(callback, p, callback2)
			v6 = "useReducer"
			mountHookTypesDev() -- inferred equivalent call
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current5
			local success, result, v13 = pcall(mountReducer, callback, p, callback2)

			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useRef = function(p)
			v6 = "useRef"
			mountHookTypesDev() -- inferred equivalent call
			return mountRef(p)
		end,
		useBinding = function(p)
			v6 = "useBinding"
			mountHookTypesDev() -- inferred equivalent call
			return mountBinding(p)
		end,
		useState = function(p)
			v6 = "useState"
			mountHookTypesDev() -- inferred equivalent call
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current5

			local success, result, v13 = pcall(mountState, p)
			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useDebugValue = function(p, callback)
			v6 = "useDebugValue"
			mountHookTypesDev() -- inferred equivalent call
			return mountDebugValue(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v6 = "useMutableSource"
			mountHookTypesDev() -- inferred equivalent call
			return mountMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v6 = "useOpaqueIdentifier"
			mountHookTypesDev() -- inferred equivalent call
			return mountOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}

	current3 = {
		readContext = function(p, p2)
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v6 = "useCallback"
			updateHookTypesDev()
			checkDepsAreArrayDev(p2) -- inferred equivalent call
			return mountCallback(p, p2)
		end,
		useContext = function(p, p2)
			v6 = "useContext"
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(create, deps)
			v6 = "useEffect"
			updateHookTypesDev()
			return mountEffect(create, deps)
		end,
		useImperativeHandle = function(p, callback, p2)
			v6 = "useImperativeHandle"
			updateHookTypesDev()
			return mountImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(create, deps)
			v6 = "useLayoutEffect"
			updateHookTypesDev()
			return mountLayoutEffect(create, deps)
		end,
		useMemo = function(callback, p)
			v6 = "useMemo"
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current5

			local v13 = { pcall(mountMemo, callback, p) }
			reactCurrentDispatcher.current = current

			if not v13[1] then
				error(v13[2])
			end

			return unpack(v13, 2)
		end,
		useReducer = function(callback, p, callback2)
			v6 = "useReducer"
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current5
			local success, result, v13 = pcall(mountReducer, callback, p, callback2)

			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useRef = function(p)
			v6 = "useRef"
			updateHookTypesDev()
			return mountRef(p)
		end,
		useBinding = function(p)
			v6 = "useBinding"
			updateHookTypesDev()
			return mountBinding(p)
		end,
		useState = function(p)
			v6 = "useState"
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current5

			local success, result, v13 = pcall(mountState, p)
			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useDebugValue = function(p, callback)
			v6 = "useDebugValue"
			updateHookTypesDev()
			return mountDebugValue(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v6 = "useMutableSource"
			updateHookTypesDev()
			return mountMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v6 = "useOpaqueIdentifier"
			updateHookTypesDev()
			return mountOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}

	current4 = {
		readContext = function(p, p2)
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v6 = "useCallback"
			updateHookTypesDev()
			return updateCallback(p, p2)
		end,
		useContext = function(p, p2)
			v6 = "useContext"
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(callback, p)
			v6 = "useEffect"
			updateHookTypesDev()
			return updateEffect(callback, p)
		end,
		useImperativeHandle = function(p, callback, p2)
			v6 = "useImperativeHandle"
			updateHookTypesDev()
			return updateImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(callback, p)
			v6 = "useLayoutEffect"
			updateHookTypesDev()
			return updateLayoutEffect(callback, p)
		end,
		useMemo = function(callback, p)
			v6 = "useMemo"
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current6

			local v13 = { pcall(updateMemo, callback, p) }
			reactCurrentDispatcher.current = current

			if not v13[1] then
				error(v13[2])
			end

			return unpack(v13, 2)
		end,
		useReducer = function(callback, p, callback2)
			v6 = "useReducer"
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current6
			local success, result, v13 = pcall(updateReducer, callback, p, callback2)

			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useRef = function(p)
			v6 = "useRef"
			updateHookTypesDev()
			return updateRef(p)
		end,
		useBinding = function(p)
			v6 = "useBinding"
			updateHookTypesDev()
			return updateBinding(p)
		end,
		useState = function(p)
			v6 = "useState"
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current6

			local success, result, v13 = pcall(updateState, p)
			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useDebugValue = function(p, callback)
			v6 = "useDebugValue"
			updateHookTypesDev()
			return mountDebugValue2(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v6 = "useMutableSource"
			updateHookTypesDev()
			return updateMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v6 = "useOpaqueIdentifier"
			updateHookTypesDev()
			return updateOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}

	v7 = {
		readContext = function(p, p2)
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v6 = "useCallback"
			updateHookTypesDev()
			return mountCallback(p, p2)
		end,
		useContext = function(p, p2)
			v6 = "useContext"
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(callback, p)
			v6 = "useEffect"
			updateHookTypesDev()
			return updateEffect(callback, p)
		end,
		useImperativeHandle = function(p, callback, p2)
			v6 = "useImperativeHandle"
			updateHookTypesDev()
			return updateImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(callback, p)
			v6 = "useLayoutEffect"
			updateHookTypesDev()
			return updateLayoutEffect(callback, p)
		end,
		useMemo = function(callback, p)
			v6 = "useMemo"
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current7

			local v13 = { pcall(updateMemo, callback, p) }
			reactCurrentDispatcher.current = current

			if not v13[1] then
				error(v13[2])
			end

			return unpack(v13, 2)
		end,
		useReducer = function(callback, p, callback2)
			v6 = "useReducer"
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current7

			local success, result, v13 = pcall(rerenderReducer, callback, p, callback2)

			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useRef = function(p)
			v6 = "useRef"
			updateHookTypesDev()
			return updateRef(p)
		end,
		useBinding = function(p)
			v6 = "useBinding"
			updateHookTypesDev()
			return updateBinding(p)
		end,
		useState = function(p)
			v6 = "useState"
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current7

			local success, result, v13 = pcall(rerenderState, p)
			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useDebugValue = function(p, callback)
			v6 = "useDebugValue"
			updateHookTypesDev()
			return mountDebugValue2(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v6 = "useMutableSource"
			updateHookTypesDev()
			return updateMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v6 = "useOpaqueIdentifier"
			updateHookTypesDev()
			return rerenderOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}

	current5 = {
		readContext = function(p, p2)
			fn() -- inferred equivalent call
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v6 = "useCallback"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountCallback(p, p2)
		end,
		useContext = function(p, p2)
			v6 = "useContext"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return readContext(p, p2)
		end,
		useEffect = function(create, deps)
			v6 = "useEffect"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountEffect(create, deps)
		end,
		useImperativeHandle = function(p, callback, p2)
			v6 = "useImperativeHandle"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(create, deps)
			v6 = "useLayoutEffect"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountLayoutEffect(create, deps)
		end,
		useMemo = function(callback, p)
			v6 = "useMemo"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current5

			local v13 = { pcall(mountMemo, callback, p) }
			reactCurrentDispatcher.current = current

			if not v13[1] then
				error(v13[2])
			end

			return unpack(v13, 2)
		end,
		useReducer = function(callback, p, callback2)
			v6 = "useReducer"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current5
			local success, result, v13 = pcall(mountReducer, callback, p, callback2)

			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useRef = function(p)
			v6 = "useRef"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountRef(p)
		end,
		useBinding = function(p)
			v6 = "useBinding"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountBinding(p)
		end,
		useState = function(p)
			v6 = "useState"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current5

			local success, result, v13 = pcall(mountState, p)
			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useDebugValue = function(p, callback)
			v6 = "useDebugValue"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountDebugValue(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v6 = "useMutableSource"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v6 = "useOpaqueIdentifier"
			fn2() -- inferred equivalent call
			mountHookTypesDev() -- inferred equivalent call
			return mountOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}

	current6 = {
		readContext = function(p, p2)
			fn() -- inferred equivalent call
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v6 = "useCallback"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return mountCallback(p, p2)
		end,
		useContext = function(p, p2)
			v6 = "useContext"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(callback, p)
			v6 = "useEffect"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateEffect(callback, p)
		end,
		useImperativeHandle = function(p, callback, p2)
			v6 = "useImperativeHandle"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(callback, p)
			v6 = "useLayoutEffect"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateLayoutEffect(callback, p)
		end,
		useMemo = function(callback, p)
			v6 = "useMemo"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current6

			local v13 = { pcall(updateMemo, callback, p) }
			reactCurrentDispatcher.current = current

			if not v13[1] then
				error(v13[2])
			end

			return unpack(v13, 2)
		end,
		useReducer = function(callback, p, callback2)
			v6 = "useReducer"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current6
			local success, result, v13 = pcall(updateReducer, callback, p, callback2)

			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useRef = function(p)
			v6 = "useRef"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateRef(p)
		end,
		useBinding = function(p)
			v6 = "useBinding"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateBinding(p)
		end,
		useState = function(p)
			v6 = "useState"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current6

			local success, result, v13 = pcall(updateState, p)
			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useDebugValue = function(p, callback)
			v6 = "useDebugValue"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return mountDebugValue2(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v6 = "useMutableSource"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v6 = "useOpaqueIdentifier"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}

	current7 = {
		readContext = function(p, p2)
			fn() -- inferred equivalent call
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v6 = "useCallback"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateCallback(p, p2)
		end,
		useContext = function(p, p2)
			v6 = "useContext"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(callback, p)
			v6 = "useEffect"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateEffect(callback, p)
		end,
		useImperativeHandle = function(p, callback, p2)
			v6 = "useImperativeHandle"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(callback, p)
			v6 = "useLayoutEffect"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateLayoutEffect(callback, p)
		end,
		useMemo = function(callback, p)
			v6 = "useMemo"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current6

			local v13 = { pcall(updateMemo, callback, p) }
			reactCurrentDispatcher.current = current

			if not v13[1] then
				error(v13[2])
			end

			return unpack(v13, 2)
		end,
		useReducer = function(callback, p, callback2)
			v6 = "useReducer"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current6

			local success, result, v13 = pcall(rerenderReducer, callback, p, callback2)

			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useRef = function(p)
			v6 = "useRef"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateRef(p)
		end,
		useBinding = function(p)
			v6 = "useBinding"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateBinding(p)
		end,
		useState = function(p)
			v6 = "useState"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			local current = reactCurrentDispatcher.current
			reactCurrentDispatcher.current = current6

			local success, result, v13 = pcall(rerenderState, p)
			reactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v13
		end,
		useDebugValue = function(p, callback)
			v6 = "useDebugValue"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return mountDebugValue2(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v6 = "useMutableSource"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return updateMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v6 = "useOpaqueIdentifier"
			fn2() -- inferred equivalent call
			updateHookTypesDev()
			return rerenderOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}
end

function New:renderWithHooks(p, callback, p2, p3, p4)
	v2 = p4
	v3 = p

	if __DEV__ then
		local v13

		if self ~= nil then
			v13 = self._debugHookTypes
		end

		debugHookTypes = v13

		count = 0
	end

	p.memoizedState = nil

	p.updateQueue = nil
	p.lanes = NoLanes

	if __DEV__ then
		if self == nil or self.memoizedState == nil then
			if debugHookTypes == nil then
				reactCurrentDispatcher.current = current2
			else
				reactCurrentDispatcher.current = current3
			end
		else
			reactCurrentDispatcher.current = current4
		end
	else
		reactCurrentDispatcher.current = (self == nil or self.memoizedState == nil) and v10 or v11
	end

	local v13 = callback(p2, p3)

	if flag2 then
		local count2 = 0

		repeat
			flag2 = false

			if count2 >= 25 then
				error(err.new("Too many re-renders. React limits the number of renders to prevent an infinite loop."))
			end

			count2 += 1

			v4 = nil
			v5 = nil

			p.updateQueue = nil

			if __DEV__ then
				count = 0
			end

			reactCurrentDispatcher.current = __DEV__ and v7 or v12

			v13 = callback(p2, p3)
		until not flag2
	end

	reactCurrentDispatcher.current = v9

	if __DEV__ then
		p._debugHookTypes = debugHookTypes
	end

	local v14

	if v4 == nil then
		v14 = false
	else
		v14 = v4.next ~= nil
	end

	v2 = NoLanes
	v3 = nil

	v4 = nil
	v5 = nil

	if __DEV__ then
		v6 = nil
		debugHookTypes = nil
		count = 0
	end

	flag = false

	if v14 then
		error(err.new("Rendered fewer hooks than expected. This may be caused by an accidental early return statement."))
	end

	return v13
end

return New