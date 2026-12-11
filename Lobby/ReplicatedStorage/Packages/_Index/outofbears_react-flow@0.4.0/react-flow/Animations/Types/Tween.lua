local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Base = require(script.Parent.Parent.Base)
local Promise = require(script.Parent.Parent.Parent.Promise)
local LinearValue = require(script.Parent.Parent.Parent.Utility.LinearValue)
local Symbols = require(script.Parent.Parent.Symbols)

local Tween = {}
Tween.__index = Tween

local v = {}
local renderSteppedConnection = nil

local function pooledUpdate(fn)
	v[fn] = true

	if not renderSteppedConnection then
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			local v2 = false

			for k in v do
				k(dt)
				v2 = true
			end

			if not v2 and renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
		end)
	end

	return function()
		v[fn] = nil

		if next(v) == nil and renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end
end

local function playTween(tweenInfo, callback, callback2)
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 0
	numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		callback(numberValue.Value)
	end)

	local tween = TweenService:Create(numberValue, tweenInfo, { Value = 1 })

	tween.Completed:Once(function()
		numberValue:Destroy()
		callback2()
	end)

	return function()
		callback(0)
		tween:Play()
	end, function()
		numberValue:Destroy()
		tween:Cancel()
	end
end

local function playTween2(info, fn, fn2)
	local v2 = nil

	local count = 0
	local v3 = 0

	local time = info.Time
	local delayTime = info.DelayTime

	local repeatCount = info.RepeatCount
	local reverses = info.Reverses

	local easingStyle = info.EasingStyle
	local easingDirection = info.EasingDirection

	assert(reverses == false, "Tween reverses is not supported")

	local function stop() -- 1 equivalent call inferred from this helper
		if v2 then
			v2()
			v2 = nil
		end
	end

	local function play()
		v3 = 0
		count = 0

		if delayTime and delayTime > 0 then
			v3 = -delayTime
		end

		if not v2 then
			v2 = pooledUpdate(function(p)
				v3 += p

				local v4 = math.clamp(v3 / time, 0, 1)
				fn((TweenService:GetValue(v4, easingStyle, easingDirection)))

				if v4 >= 1 then
					if repeatCount == 0 or not (count < repeatCount) then
						stop() -- inferred equivalent call
						fn2()
					else
						count += 1
						v3 = 0
					end
				end
			end)
		end
	end

	return play, stop
end

function Tween.definition(p)
	return { Symbols.Tween, p }
end

function Tween.new(props)
	local self = setmetatable(Base.new(), Tween)

	self.props = props
	self.player = nil

	return self
end

function Tween:Play(p, flag: boolean?)
	if self.playing then
		self:Stop()
	end

	local info = self.props.info
	local startImmediate = self.props.startImmediate or self.props.start or p
	local target = self.props.target

	local v2 = self.props.startImmediate ~= nil
	local delay = self.props.delay

	if delay then
		if v2 then
			assert(delay > 0, "DelayTime must be greater than zero")
		end
	else
		assert(v2 == false, "Cannot start immediately without a delay")
	end

	assert(startImmediate, "No start value provided")
	assert(target, "No target value provided")

	assert(info, "No tween info provided")
	assert(info.RepeatCount == 0, "RepeatCount must be 0")
	assert(info.Reverses == false, "Reverses must be false")
	assert(info.DelayTime == 0, "DelayTime must be 0")

	if startImmediate == target then
		return Promise.resolve()
	end

	local v3 = LinearValue.fromValue(startImmediate)
	local v4 = LinearValue.fromValue(target)

	if flag then
		self.listener(target)

		self.playing = false
		self.player = nil

		return Promise.resolve()
	else
		local player = Promise.new(function(callback, _, callback2)
			local play, stop = playTween2(info, function(p2)
				local value = v3:Lerp(v4, p2):ToValue()
				self.listener(value)
			end, function()
				self.playing = false
				self.player = nil
				callback()
			end)

			callback2(stop)

			if not delay then
				play()
				return
			end

			if v2 then
				self.listener(startImmediate)
			end

			task.wait(delay)
			play()
		end)

		self.playing = true
		self.player = player

		return player
	end
end

function Tween:Stop()
	if not self.playing then
		return
	end

	if self.player then
		self.player:cancel()
		self.player = nil
	end

	self.playing = false
end

return Tween