local UserInputService = game:GetService("UserInputService")

local Input = {}

local v = {}
v.__index = v

function v.new() end

function Input.Add(_) end

function Input.Remove(_) end

local function _wrapFunction(fn) -- 1 equivalent call inferred from this helper
	return function(p, p2)
		return not p2 and fn(p)
	end
end

local function fn(_) end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	return not gameProcessed and fn(input)
end)

local function fn2(_) end
UserInputService.InputEnded:Connect(_wrapFunction(fn2)) -- inferred equivalent call

return Input