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
		animation[k] = { timestamp = item.timestamp }

		for k2, v in item do
			if k2 ~= "timestamp" then
				animation[k][k2] = Animations.fromDefinition(v)
			end
		end
	end

	object.playing = false
	object.listener = nil
	object.animation = animation

	table.sort(animation, function(a, b): boolean
		return a.timestamp < b.timestamp
	end)
	local v = nil

	for _, v2 in animation do
		local timestamp = v2.timestamp

		if v == timestamp then
			error("Duplicate timestamp found in sequence")
		end

		v = timestamp

		for k, v3 in v2 do
			if k == "timestamp" then
				continue
			end

			local v4 = k
			v3:SetListener(function(p)
				if object.listener then
					object.listener(v4, p)
				end
			end)
		end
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
		local v2 = {}

		for _, v3 in self.animation do
			table.insert(v2, (Promise.delay(flag and 0 or v3.timestamp):andThen(function()
				local v4 = {}

				for k, v5 in v3 do
					if k == "timestamp" then
						continue
					end

					if v[k] then
						v[k]:cancel()
					end

					local v6 = v5:Play(p[k], flag)
					v[k] = v6

					table.insert(v4, v6)
				end

				return Promise.all(v4)
			end)))
		end

		local v3 = Promise.all(v2):andThen(p2)

		callback(function()
			for _, v4 in v2 do
				v4:cancel()
			end

			v3:cancel()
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

local function useSequenceAnimation(p)
	return useMemo(function()
		return class.new(p)
	end, {})
end

return useSequenceAnimation