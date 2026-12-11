local Promise = require(script.Parent.Parent.Promise)
local Animations = require(script.Parent.Parent.Animations)

local React = require(script.Parent.Parent.React)
local useMemo = React.useMemo

local class = {}
class.__index = class

function class.new(items)
	local object = setmetatable({}, class)
	local animation = {}

	for k, item in items do
		animation[k] = Animations.fromDefinition(item)
	end

	object.playing = false
	object.listener = nil
	object.animation = animation

	for k, v in animation do
		v:SetListener(function(p)
			if object.listener then
				object.listener(k, p)
			end
		end)
	end

	return object
end

function class:SetListener(listener)
	self.listener = listener
end

function class:Play(p, flag: boolean?)
	if self.playing then
		self:Stop()
	end

	local player = Promise.new(function(p2, _, callback)
		local v = {}

		for k, v2 in self.animation do
			table.insert(v, (v2:Play(p[k], flag)))
		end

		local v2 = Promise.all(v):andThen(p2)

		callback(function()
			v2:cancel()

			for _, v3 in v do
				v3:cancel()
			end
		end)
	end)

	self.playing = true
	self.player = player

	return player
end

function class:Stop()
	if not self.playing then
		return
	end

	if self.player then
		self.player:cancel()
		self.player = nil
	end

	self.playing = false
end

local function useAnimation(p)
	return useMemo(function()
		return class.new(p)
	end, {})
end

return useAnimation