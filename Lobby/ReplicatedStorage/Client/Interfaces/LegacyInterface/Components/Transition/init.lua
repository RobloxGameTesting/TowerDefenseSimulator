local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage:WaitForChild("Shared").UI

local Binder = require(ui.Components.Binder)
local Cleanup = require(ui.Components.Cleanup)

local v = {}
setmetatable(v, {
	__index = function(p, childName)
		local moduleScript = script:FindFirstChild(childName)
		assert(moduleScript, "Transition '" .. childName .. "' does not exist")
		assert(moduleScript:IsA("ModuleScript"), "Transition '" .. childName .. "' is not a ModuleScript")

		local module = require(moduleScript)
		rawset(p, childName, module)
		return module
	end
})

local function Transition(p: string, p2, p3, ...)
	local v2 = v[p]
	local v3 = { ... }

	Cleanup(p3, (Binder(p2, function(p4)
		v2(p4, p3, table.unpack(v3))
	end)))
	return p3
end

return Transition