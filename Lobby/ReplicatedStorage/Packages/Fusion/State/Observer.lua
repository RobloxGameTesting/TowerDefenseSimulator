local parent = script.Parent.Parent
require(parent.PubTypes)
require(parent.Types)
local initDependency = require(parent.Dependencies.initDependency)

local v = {}
local v2 = { __index = v }

local v3 = {}

function v:update(): boolean
	for _, callback in pairs(self._changeListeners) do
		task.spawn(callback)
	end

	return false
end

function v:onChange(callback)
	local v4 = {}

	self._numChangeListeners += 1
	self._changeListeners[v4] = callback

	v3[self] = true

	local flag = false
	return function()
		if flag then
			return
		end

		flag = true
		self._changeListeners[v4] = nil
		self._numChangeListeners -= 1

		if self._numChangeListeners == 0 then
			v3[self] = nil
		end
	end
end

local function Observer(p)
	local object = setmetatable({
		type = "State",
		kind = "Observer",
		dependencySet = { [p] = true },
		dependentSet = {},
		_changeListeners = {},
		_numChangeListeners = 0
	}, v2)

	initDependency(object)

	p.dependentSet[object] = true

	return object
end

return Observer