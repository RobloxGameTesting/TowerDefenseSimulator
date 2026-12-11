local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local set = luaupolyfill.Set
local map = luaupolyfill.Map

require(script.Parent:WaitForChild("ReactInternalTypes"))

local ReactRootTags = require(script.Parent:WaitForChild("ReactRootTags"))

local ReactFiberHostConfig = require(script.Parent:WaitForChild("ReactFiberHostConfig"))
local noTimeout = ReactFiberHostConfig.noTimeout
local supportsHydration = ReactFiberHostConfig.supportsHydration
local ReactFibernew = require(script.Parent:WaitForChild("ReactFiber.new"))
local createHostRootFiber = ReactFibernew.createHostRootFiber
local ReactFiberLane = require(script.Parent:WaitForChild("ReactFiberLane"))
local NoLanes = ReactFiberLane.NoLanes
local NoLanePriority = ReactFiberLane.NoLanePriority
local NoTimestamp = ReactFiberLane.NoTimestamp
local createLaneMap = ReactFiberLane.createLaneMap
local Shared = require(script.Parent.Parent:WaitForChild("shared"))
local reactFeatureFlags = Shared.ReactFeatureFlags
local enableSchedulerTracing = reactFeatureFlags.enableSchedulerTracing
local enableSuspenseCallback = reactFeatureFlags.enableSuspenseCallback

local scheduler = require(script.Parent.Parent:WaitForChild("scheduler"))
local unstable_getThreadID = scheduler.tracing.unstable_getThreadID
local ReactUpdateQueuenew = require(script.Parent:WaitForChild("ReactUpdateQueue.new"))
local initializeUpdateQueue = ReactUpdateQueuenew.initializeUpdateQueue
local LegacyRoot = ReactRootTags.LegacyRoot
local BlockingRoot = ReactRootTags.BlockingRoot
local ConcurrentRoot = ReactRootTags.ConcurrentRoot

local function FiberRootNode(containerInfo, tag, hydrate)
	local v = {
		tag = tag,
		containerInfo = containerInfo,
		pendingChildren = nil,
		current = nil,
		pingCache = nil,
		finishedWork = nil,
		timeoutHandle = noTimeout,
		context = nil,
		pendingContext = nil,
		hydrate = hydrate,
		callbackNode = nil,
		callbackPriority = NoLanePriority,
		eventTimes = createLaneMap(NoLanes),
		expirationTimes = createLaneMap(NoTimestamp),
		pendingLanes = NoLanes,
		suspendedLanes = NoLanes,
		pingedLanes = NoLanes,
		expiredLanes = NoLanes,
		mutableReadLanes = NoLanes,
		finishedLanes = NoLanes,
		entangledLanes = NoLanes,
		entanglements = createLaneMap(NoLanes)
	}

	if supportsHydration then
		v.mutableSourceEagerHydrationData = nil
	end

	if enableSchedulerTracing then
		v.interactionThreadID = unstable_getThreadID()
		v.memoizedInteractions = set.new()
		v.pendingInteractionMap = map.new()
	end

	if enableSuspenseCallback then
		v.hydrationCallbacks = nil
	end

	if not _G.__DEV__ then
		return v
	end

	if tag == BlockingRoot then
		v._debugRootType = "createBlockingRoot()"
		return v
	end

	if tag == ConcurrentRoot then
		v._debugRootType = "createRoot()"
		return v
	elseif tag == LegacyRoot then
		v._debugRootType = "createLegacyRoot()"
	end

	return v
end

return {
	createFiberRoot = function(containerInfo, tag, hydrate: boolean, hydrationCallbacks)
		local stateNode = FiberRootNode(containerInfo, tag, hydrate)

		if enableSuspenseCallback then
			stateNode.hydrationCallbacks = hydrationCallbacks
		end

		local hostRootFiber = createHostRootFiber(tag)
		stateNode.current = hostRootFiber
		hostRootFiber.stateNode = stateNode

		initializeUpdateQueue(hostRootFiber)

		return stateNode
	end
}