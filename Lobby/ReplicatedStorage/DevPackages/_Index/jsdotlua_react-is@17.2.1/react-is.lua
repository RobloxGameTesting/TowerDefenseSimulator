local Shared = require(script.Parent:WaitForChild("shared"))
local console = Shared.console

local Shared2 = require(script.Parent:WaitForChild("shared"))
local reactSymbols = Shared2.ReactSymbols

local REACT_CONTEXT_TYPE = reactSymbols.REACT_CONTEXT_TYPE
local REACT_ELEMENT_TYPE = reactSymbols.REACT_ELEMENT_TYPE
local REACT_FORWARD_REF_TYPE = reactSymbols.REACT_FORWARD_REF_TYPE
local REACT_FRAGMENT_TYPE = reactSymbols.REACT_FRAGMENT_TYPE
local REACT_LAZY_TYPE = reactSymbols.REACT_LAZY_TYPE
local REACT_MEMO_TYPE = reactSymbols.REACT_MEMO_TYPE
local REACT_PORTAL_TYPE = reactSymbols.REACT_PORTAL_TYPE
local REACT_PROFILER_TYPE = reactSymbols.REACT_PROFILER_TYPE
local REACT_PROVIDER_TYPE = reactSymbols.REACT_PROVIDER_TYPE
local REACT_STRICT_MODE_TYPE = reactSymbols.REACT_STRICT_MODE_TYPE
local REACT_SUSPENSE_TYPE = reactSymbols.REACT_SUSPENSE_TYPE
local REACT_SUSPENSE_LIST_TYPE = reactSymbols.REACT_SUSPENSE_LIST_TYPE

local Shared3 = require(script.Parent:WaitForChild("shared"))
local isValidElementType = Shared3.isValidElementType

local REACT_BINDING_TYPE = reactSymbols.REACT_BINDING_TYPE

local function typeOf(p)
	if typeof(p) ~= "table" or p == nil then
		return nil
	end

	local Typeof = p["$$typeof"]

	if Typeof == REACT_ELEMENT_TYPE then
		local v = p.type

		if
			v == REACT_FRAGMENT_TYPE
			or v == REACT_PROFILER_TYPE
			or v == REACT_STRICT_MODE_TYPE
			or v == REACT_SUSPENSE_TYPE
			or v == REACT_SUSPENSE_LIST_TYPE
		then
			return v
		end

		if v then
			v = typeof(v) == "table" and v["$$typeof"]
		end

		if
			v == REACT_CONTEXT_TYPE
			or v == REACT_FORWARD_REF_TYPE
			or v == REACT_LAZY_TYPE
			or v == REACT_MEMO_TYPE
			or v == REACT_PROVIDER_TYPE
		then
			return v
		end

		return Typeof
	elseif Typeof == REACT_PORTAL_TYPE or Typeof == REACT_BINDING_TYPE then
		return Typeof
	end

	return nil
end

local ReactIs = {}
ReactIs.typeOf = typeOf
ReactIs.ContextConsumer = REACT_CONTEXT_TYPE
ReactIs.ContextProvider = REACT_PROVIDER_TYPE
ReactIs.Element = REACT_ELEMENT_TYPE
ReactIs.ForwardRef = REACT_FORWARD_REF_TYPE
ReactIs.Fragment = REACT_FRAGMENT_TYPE
ReactIs.Lazy = REACT_LAZY_TYPE
ReactIs.Memo = REACT_MEMO_TYPE
ReactIs.Portal = REACT_PORTAL_TYPE
ReactIs.Profiler = REACT_PROFILER_TYPE
ReactIs.StrictMode = REACT_STRICT_MODE_TYPE
ReactIs.Suspense = REACT_SUSPENSE_TYPE
ReactIs.Binding = reactSymbols.REACT_BINDING_TYPE
ReactIs.isValidElementType = isValidElementType
local v = false
local v2 = false
function ReactIs.isAsyncMode(_): boolean
	if _G.__DEV__ and not v then
		v = true
		console.warn("The ReactIs.isAsyncMode() alias has been deprecated, and will be removed in React 18+.")
	end

	return false
end
function ReactIs.isConcurrentMode(_): boolean
	if _G.__DEV__ and not v2 then
		v2 = true
		console.warn("The ReactIs.isConcurrentMode() alias has been deprecated, and will be removed in React 18+.")
	end

	return false
end
function ReactIs.isContextConsumer(p): boolean
	return typeOf(p) == REACT_CONTEXT_TYPE
end
function ReactIs.isContextProvider(p): boolean
	return typeOf(p) == REACT_PROVIDER_TYPE
end
function ReactIs.isElement(p): boolean
	return typeof(p) == "table" and p ~= nil and p["$$typeof"] == REACT_ELEMENT_TYPE
end
function ReactIs.isForwardRef(p): boolean
	return typeOf(p) == REACT_FORWARD_REF_TYPE
end
function ReactIs.isFragment(p): boolean
	return typeOf(p) == REACT_FRAGMENT_TYPE
end
function ReactIs.isLazy(p): boolean
	return typeOf(p) == REACT_LAZY_TYPE
end
function ReactIs.isMemo(p): boolean
	return typeOf(p) == REACT_MEMO_TYPE
end
function ReactIs.isPortal(p): boolean
	return typeOf(p) == REACT_PORTAL_TYPE
end
function ReactIs.isProfiler(p): boolean
	return typeOf(p) == REACT_PROFILER_TYPE
end
function ReactIs.isStrictMode(p): boolean
	return typeOf(p) == REACT_STRICT_MODE_TYPE
end
function ReactIs.isSuspense(p): boolean
	return typeOf(p) == REACT_SUSPENSE_TYPE
end

function ReactIs.isBinding(p): boolean
	return typeOf(p) == REACT_BINDING_TYPE
end

return ReactIs