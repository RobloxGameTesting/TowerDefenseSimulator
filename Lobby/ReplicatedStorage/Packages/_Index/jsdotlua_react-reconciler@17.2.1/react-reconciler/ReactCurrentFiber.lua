local __DEV__ = _G.__DEV__

require(script.Parent:WaitForChild("ReactInternalTypes"))

local Shared = require(script.Parent.Parent:WaitForChild("shared"))
local reactSharedInternals = Shared.ReactSharedInternals
local ReactFiberComponentStack = require(script.Parent:WaitForChild("ReactFiberComponentStack"))
local getStackByFiberInDevAndProd = ReactFiberComponentStack.getStackByFiberInDevAndProd
local Shared2 = require(script.Parent.Parent:WaitForChild("shared"))
local getComponentName = Shared2.getComponentName

local reactDebugCurrentFrame = reactSharedInternals.ReactDebugCurrentFrame

local ReactCurrentFiber = { current = nil, isRendering = false }

function ReactCurrentFiber.getCurrentFiberOwnerNameInDevOrNull()
	if not (__DEV__ and ReactCurrentFiber.current ~= nil) then
		return nil
	end

	local debugOwner = ReactCurrentFiber.current._debugOwner

	if debugOwner then
		return getComponentName(debugOwner.type)
	end

	return nil
end

local function getCurrentFiberStackInDev()
	if not (__DEV__ and ReactCurrentFiber.current ~= nil) then
		return ""
	end

	return getStackByFiberInDevAndProd(ReactCurrentFiber.current)
end

function ReactCurrentFiber.resetCurrentFiber()
	if __DEV__ then
		reactDebugCurrentFrame.getCurrentStack = nil
		ReactCurrentFiber.current = nil
		ReactCurrentFiber.isRendering = false
	end
end

function ReactCurrentFiber.setCurrentFiber(current)
	if __DEV__ then
		reactDebugCurrentFrame.getCurrentStack = getCurrentFiberStackInDev
		ReactCurrentFiber.current = current
		ReactCurrentFiber.isRendering = false
	end
end

function ReactCurrentFiber.setIsRendering(isRendering: boolean)
	if __DEV__ then
		ReactCurrentFiber.isRendering = isRendering
	end
end

function ReactCurrentFiber.getIsRendering()
	return if __DEV__ then ReactCurrentFiber.isRendering else false
end

return ReactCurrentFiber