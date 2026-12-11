local React = require(script.Parent.Parent.React)
local useBinding = React.useBinding
local useMemo = React.useMemo

local class = {}
class.__index = class

function class.new(animations, state, setters)
	local object = setmetatable({}, class)

	object.currentState = "Default"
	object.animations = animations

	object.state = state
	object.setters = setters

	for k, animation in animations do
		animation:SetListener(function(p, p2)
			if object.currentState ~= k then
				return
			end

			object.state[p] = p2
			object.setters[p](p2)
		end)
	end

	return object
end

function class:Play(currentState: string, flag: boolean?)
	local animation = self.animations[currentState]
	assert(animation, `No animation found for state {currentState}`)

	self.currentState = currentState

	if self.currentAnimation then
		self.currentAnimation:Stop()
	end

	self.currentAnimation = animation
	animation:Play(self.state, flag)
end

function class:Stop()
	if self.currentAnimation then
		self.currentAnimation:Stop()
		self.currentAnimation = nil
	end
end

function class:UpdateSetters(setters)
	self.setters = setters
end

local function getStateContainer(items)
	local result = {}
	local result2 = {}

	for k, item in items do
		local v, v2 = useBinding(item)

		result[k] = v2
		result2[k] = v
	end

	return result, result2
end

local function useGroupAnimation(p, p2)
	local v = useMemo(function()
		return p2
	end, {})

	local stateContainer, v2 = getStateContainer(v)
	local v3 = useMemo(function()
		local v3 = class.new(p, v, stateContainer)

		return {
			updateSetters = function(p3)
				v3:UpdateSetters(p3)
			end,
			play = function(value: string, flag: boolean?)
				assert(typeof(value) == "string", "useGroupAnimation expects a string 'state'")
				v3:Play(value, flag)
			end,
			stop = function()
				v3:Stop()
			end
		}
	end, {})

	v3.updateSetters(stateContainer)

	return v2, v3.play, v3.stop
end

return useGroupAnimation