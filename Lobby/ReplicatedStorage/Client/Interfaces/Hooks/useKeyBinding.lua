local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local isRunning = RunService:IsRunning()

local KeyCode = require(ReplicatedStorage.Shared.Modules.KeyCode)
local HotKey

if isRunning then
	HotKey = require(ReplicatedStorage.Client.Modules.HotKey)
else
	HotKey = nil
end

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useBinding = React.useBinding

local function useKeyBinding(p: string, callback, callback2, flag: boolean?, flag2: boolean?, p2)
	local v = flag2 or false

	local v2, v3 = useBinding(false)
	local v4, v5 = useBinding()
	local v6, v7 = useBinding()

	if not isRunning then
		return v2, v4
	end

	useEffect(function()
		local v8 = HotKey.new(p, p2)
		v5(v8.KeyCode)
		v7(v8.ConsoleKeyCode)

		v8.KeyCodeChanged:Connect(function(p3)
			v5(p3)
		end)

		v8.Pressed:Connect(function(p3)
			if v or GameState.State.HotkeysDisabled and flag then
				return
			end

			v3(p3)

			if callback2 then
				callback2(p3)
			end

			if not p3 and callback then
				callback()
			end
		end)

		return function()
			v8:Destroy()
		end
	end, { p, callback, flag, GameState.State.HotkeysDisabled, v })

	return v2, v4:map(function(p3)
		return p3 and KeyCode(p3) or ""
	end), v6:map(function(p3)
		return p3 and UserInputService:GetImageForKeyCode(p3)
	end)
end

return useKeyBinding