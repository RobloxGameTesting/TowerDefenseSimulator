local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local signals = {}

local function getSignal(p: string) -- 2 equivalent calls inferred from this helper
	local signal = signals[p]

	if not signal then
		signal = Signal.new()
		signals[p] = signal
	end

	return signal
end

local GlobalBus = {}

function GlobalBus:Connect(callback)
	local connection = getSignal(self):Connect(callback) -- inferred equivalent call

	return function()
		connection:Disconnect()
	end
end

function GlobalBus:Fire(...)
	local v = signals[self]

	if v then
		v:Fire(...)
	end
end

function GlobalBus:Wait()
	return getSignal(self):Wait() -- inferred equivalent call
end

return GlobalBus