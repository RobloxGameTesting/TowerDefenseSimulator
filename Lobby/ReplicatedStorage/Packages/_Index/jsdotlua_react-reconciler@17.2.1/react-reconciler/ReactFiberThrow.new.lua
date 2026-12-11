local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object

local Shared = require(script.Parent.Parent:WaitForChild("shared"))
local console = Shared.console

require(script.Parent:WaitForChild("ReactInternalTypes"))

local ReactFiberLane = require(script.Parent:WaitForChild("ReactFiberLane"))

require(script.Parent:WaitForChild("ReactCapturedValue"))

local ReactUpdateQueuenew = require(script.Parent:WaitForChild("ReactUpdateQueue.new"))

require(script.Parent.Parent:WaitForChild("shared"))

local ReactFiberSuspenseContextnew = require(script.Parent:WaitForChild("ReactFiberSuspenseContext.new"))

local Shared2 = require(script.Parent.Parent:WaitForChild("shared"))
local getComponentName = Shared2.getComponentName

local ReactWorkTags = require(script.Parent:WaitForChild("ReactWorkTags"))
local ClassComponent = ReactWorkTags.ClassComponent
local HostRoot = ReactWorkTags.HostRoot
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local IncompleteClassComponent = ReactWorkTags.IncompleteClassComponent

local ReactFiberFlags = require(script.Parent:WaitForChild("ReactFiberFlags"))
local DidCapture = ReactFiberFlags.DidCapture
local Incomplete = ReactFiberFlags.Incomplete
local NoFlags = ReactFiberFlags.NoFlags
local ShouldCapture = ReactFiberFlags.ShouldCapture
local LifecycleEffectMask = ReactFiberFlags.LifecycleEffectMask
local ForceUpdateForLegacySuspense = ReactFiberFlags.ForceUpdateForLegacySuspense

local ReactFiberSuspenseComponentnew = require(script.Parent:WaitForChild("ReactFiberSuspenseComponent.new"))
local shouldCaptureSuspense = ReactFiberSuspenseComponentnew.shouldCaptureSuspense
local ReactTypeOfMode = require(script.Parent:WaitForChild("ReactTypeOfMode"))
local NoMode = ReactTypeOfMode.NoMode
local BlockingMode = ReactTypeOfMode.BlockingMode
local DebugTracingMode = ReactTypeOfMode.DebugTracingMode
local Shared3 = require(script.Parent.Parent:WaitForChild("shared"))
local reactFeatureFlags = Shared3.ReactFeatureFlags
local enableDebugTracing = reactFeatureFlags.enableDebugTracing
local enableSchedulingProfiler = reactFeatureFlags.enableSchedulingProfiler
local ReactCapturedValue = require(script.Parent:WaitForChild("ReactCapturedValue"))
local createCapturedValue = ReactCapturedValue.createCapturedValue

local enqueueCapturedUpdate = ReactUpdateQueuenew.enqueueCapturedUpdate
local createUpdate = ReactUpdateQueuenew.createUpdate
local CaptureUpdate = ReactUpdateQueuenew.CaptureUpdate
local ForceUpdate = ReactUpdateQueuenew.ForceUpdate
local enqueueUpdate = ReactUpdateQueuenew.enqueueUpdate
local ReactFiberHotReloadingnew = require(script.Parent["ReactFiberHotReloading.new"])
local markFailedErrorBoundaryForHotReloading = ReactFiberHotReloadingnew.markFailedErrorBoundaryForHotReloading

local hasSuspenseContext = ReactFiberSuspenseContextnew.hasSuspenseContext

local InvisibleParentSuspenseContext = ReactFiberSuspenseContextnew.InvisibleParentSuspenseContext
local suspenseStackCursor = ReactFiberSuspenseContextnew.suspenseStackCursor

local v = nil
local markLegacyErrorBoundaryAsFailed = nil
local isAlreadyFailedLegacyErrorBoundary = nil
local pingSuspendedRoot = nil

local function fn(...)
	if not markLegacyErrorBoundaryAsFailed then
		local ReactFiberWorkLoopnew = require(script.Parent:WaitForChild("ReactFiberWorkLoop.new"))
		v = ReactFiberWorkLoopnew
		markLegacyErrorBoundaryAsFailed = v.markLegacyErrorBoundaryAsFailed
	end

	return markLegacyErrorBoundaryAsFailed(...)
end

local function fn2(...)
	if v == nil then
		local ReactFiberWorkLoopnew = require(script.Parent:WaitForChild("ReactFiberWorkLoop.new"))
		v = ReactFiberWorkLoopnew
	end

	pingSuspendedRoot = v.pingSuspendedRoot
	return pingSuspendedRoot(...)
end

local function fn3(...)
	if v == nil then
		local ReactFiberWorkLoopnew = require(script.Parent:WaitForChild("ReactFiberWorkLoop.new"))
		v = ReactFiberWorkLoopnew
	end

	isAlreadyFailedLegacyErrorBoundary = v.isAlreadyFailedLegacyErrorBoundary
	return isAlreadyFailedLegacyErrorBoundary(...)
end

local ReactFiberErrorLogger = require(script.Parent:WaitForChild("ReactFiberErrorLogger"))
local logCapturedError = ReactFiberErrorLogger.logCapturedError
local DebugTracing = require(script.Parent:WaitForChild("DebugTracing"))
local logComponentSuspended = DebugTracing.logComponentSuspended
local SchedulingProfiler = require(script.Parent:WaitForChild("SchedulingProfiler"))
local markComponentSuspended = SchedulingProfiler.markComponentSuspended

local SyncLane = ReactFiberLane.SyncLane
local NoTimestamp = ReactFiberLane.NoTimestamp
local includesSomeLane = ReactFiberLane.includesSomeLane
local mergeLanes = ReactFiberLane.mergeLanes
local pickArbitraryLane = ReactFiberLane.pickArbitraryLane

function createRootErrorUpdate(p, p2, p3, callback)
	local update = createUpdate(NoTimestamp, p3)

	update.tag = CaptureUpdate

	update.payload = { element = object.None }
	local value = p2.value
	function update.callback()
		if callback ~= nil then
			callback(value)
		end

		logCapturedError(p, p2)
	end
	return update
end

function createClassErrorUpdate(data, p, p2)
	local update = createUpdate(NoTimestamp, p2)
	update.tag = CaptureUpdate
	local getDerivedStateFromError = data.type.getDerivedStateFromError

	if typeof(getDerivedStateFromError) == "function" then
		local value = p.value
		function update.payload()
			logCapturedError(data, p)
			return getDerivedStateFromError(value)
		end
	end

	local stateNode = data.stateNode

	if stateNode ~= nil and typeof(stateNode.componentDidCatch) == "function" then
		function update.callback()
			if _G.__DEV__ then
				markFailedErrorBoundaryForHotReloading(data)
			end

			if typeof(getDerivedStateFromError) ~= "function" then
				fn(stateNode)

				logCapturedError(data, p)
			end

			stateNode:componentDidCatch(p.value, {
				componentStack = p.stack or ""
			})

			if
				_G.__DEV__
				and typeof(getDerivedStateFromError) ~= "function"
				and not includesSomeLane(data.lanes, SyncLane)
			then
				console.error(
					"%s: Error boundaries should implement getDerivedStateFromError(). In that method, return a state update to display an error message or fallback UI.",
					getComponentName(data.type) or "Unknown"
				)
			end
		end

		return update
	end

	if _G.__DEV__ then
		function update.callback()
			markFailedErrorBoundaryForHotReloading(data)
		end
	end

	return update
end

local function attachPingListener(p, object2, lanes)
	local pingCache = p.pingCache
	local v2

	if pingCache == nil then
		v2 = {}
		p.pingCache = { [object2] = v2 }

		local _pingCache = p.pingCache
	else
		v2 = pingCache[object2]

		if v2 == nil then
			v2 = {}
			pingCache[object2] = v2
		end
	end

	if not v2[lanes] then
		v2[lanes] = true
		local function fn4()
			return fn2(p, object2, lanes)
		end

		object2:andThen(fn4, fn4)
	end
end

function throwException(p, state, state2, p2, lanes, p3, callback)
	state2.flags = bit32.bor(state2.flags, Incomplete)

	if p2 ~= nil and typeof(p2) == "table" and typeof(p2.andThen) == "function" then
		if _G.__DEV__ and enableDebugTracing and bit32.band(state2.mode, DebugTracingMode) ~= 0 then
			logComponentSuspended(getComponentName(state2.type) or "Unknown", p2)
		end

		if enableSchedulingProfiler then
			markComponentSuspended(state2, p2)
		end

		if bit32.band(state2.mode, BlockingMode) == NoMode then
			local alternate = state2.alternate

			if alternate then
				state2.updateQueue = alternate.updateQueue
				state2.memoizedState = alternate.memoizedState
				state2.lanes = alternate.lanes
			else
				state2.updateQueue = nil
				state2.memoizedState = nil
			end
		end

		local suspenseContext = hasSuspenseContext(suspenseStackCursor.current, InvisibleParentSuspenseContext)
		local v2 = state

		repeat
			if v2.tag == SuspenseComponent and shouldCaptureSuspense(v2, suspenseContext) then
				local updateQueue = v2.updateQueue

				if updateQueue == nil then
					v2.updateQueue = { [p2] = true }
				else
					updateQueue[p2] = true
				end

				if bit32.band(v2.mode, BlockingMode) == NoMode then
					v2.flags = bit32.bor(v2.flags, DidCapture)
					state2.flags = bit32.bor(state2.flags, ForceUpdateForLegacySuspense)

					state2.flags = bit32.band(state2.flags, (bit32.bnot((bit32.bor(LifecycleEffectMask, Incomplete)))))

					if state2.tag == ClassComponent then
						if state2.alternate == nil then
							state2.tag = IncompleteClassComponent
						else
							local update = createUpdate(NoTimestamp, SyncLane)
							update.tag = ForceUpdate
							enqueueUpdate(state2, update)
						end
					end

					state2.lanes = mergeLanes(state2.lanes, SyncLane)
				else
					attachPingListener(p, p2, lanes)

					v2.flags = bit32.bor(v2.flags, ShouldCapture)
					v2.lanes = lanes
				end

				return
			end

			v2 = v2.return_
		until v2 == nil

		p2 = (getComponentName(state2.type) or "A React component") .. [[
 suspended while rendering, but no fallback UI was specified.

Add a <Suspense fallback=...> component higher in the tree to provide a loading indicator or placeholder to display.]]
	end

	callback()

	local capturedValue = createCapturedValue(p2, state2)

	while state.tag ~= HostRoot do
		if state.tag == ClassComponent then
			local kind = state.type
			local stateNode = state.stateNode

			if
				bit32.band(state.flags, DidCapture) == NoFlags
				and (typeof(kind.getDerivedStateFromError) == "function" or stateNode ~= nil and typeof(stateNode.componentDidCatch) == "function" and not fn3(stateNode))
			then
				state.flags = bit32.bor(state.flags, ShouldCapture)
				local v2 = pickArbitraryLane(lanes)
				state.lanes = mergeLanes(state.lanes, v2)

				enqueueCapturedUpdate(state, (createClassErrorUpdate(state, capturedValue, v2)))
				return
			end
		end

		state = state.return_

		if state == nil then
			return
		end
	end

	state.flags = bit32.bor(state.flags, ShouldCapture)
	local v2 = pickArbitraryLane(lanes)
	state.lanes = mergeLanes(state.lanes, v2)

	enqueueCapturedUpdate(state, (createRootErrorUpdate(state, capturedValue, v2, p3)))
end

return {
	throwException = throwException,
	createRootErrorUpdate = createRootErrorUpdate,
	createClassErrorUpdate = createClassErrorUpdate
}