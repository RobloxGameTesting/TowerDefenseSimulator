local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)

local useCallback = React.useCallback
local useEffect = React.useEffect
local ViewController

if RunService:IsRunning() then
	ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
else
	ViewController = nil
end

local function useViewEvent(p: string, p2: string, callback, p3)
	useEffect(function()
		if not ViewController then
			return
		end

		if p and p2 then
			local connection = ViewController:getEmitter(p):On(p2, callback)

			return function()
				connection:Disconnect()
			end
		end
	end, p3 or { p, p2, callback })

	return useCallback(function(...)
		ViewController:getEmitter(p):Emit(p2, ...)
	end, { p, p2 })
end

return useViewEvent