local parent = script.Parent.Parent
require(parent.PubTypes)
local defaultProps = require(parent.Instances.defaultProps)
local semiWeakRef = require(parent.Instances.semiWeakRef)
local applyInstanceProps = require(parent.Instances.applyInstanceProps)
local logError = require(parent.Logging.logError)

local function New(p: string)
	return function(p2)
		local success, result = pcall(Instance.new, p)

		if not success then
			logError("cannotCreateClass", nil, p)
		end

		local defaultProp = defaultProps[p]

		if defaultProp ~= nil then
			for k, v in pairs(defaultProp) do
				result[k] = v
			end
		end

		applyInstanceProps(p2, semiWeakRef(result))

		return result
	end
end

return New