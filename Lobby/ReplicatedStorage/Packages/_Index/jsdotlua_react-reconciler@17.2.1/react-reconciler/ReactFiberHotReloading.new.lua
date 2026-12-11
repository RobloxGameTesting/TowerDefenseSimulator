require(script.Parent.Parent:WaitForChild("shared"))

require(script.Parent:WaitForChild("ReactInternalTypes"))

local Shared = require(script.Parent.Parent:WaitForChild("shared"))
local REACT_FORWARD_REF_TYPE = Shared.ReactSymbols.REACT_FORWARD_REF_TYPE

local function resolveFunctionForHotReloading(p) -- 1 equivalent call inferred from this helper
	if _G.__DEV__ then
	end

	return p
end

local New = {}
New.resolveFunctionForHotReloading = resolveFunctionForHotReloading

function New.resolveClassForHotReloading(p)
	return resolveFunctionForHotReloading(p) -- inferred equivalent call
end

function New.resolveForwardRefForHotReloading(p)
	if _G.__DEV__ then
	end

	return p
end

function New.isCompatibleFamilyForHotReloading(_, _): boolean
	warn("isCompatibleFamilyForHotReloading is stubbed (returns false)")
	return false
end

function New.markFailedErrorBoundaryForHotReloading(_)
	if _G.__DEV__ then
	end
end

return New