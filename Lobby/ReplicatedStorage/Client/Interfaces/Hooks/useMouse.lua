local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local RuntimeLib = require(ReplicatedStorage2:WaitForChild("rbxts"):WaitForChild("RuntimeLib"))
local React = require(ReplicatedStorage.Shared.UI.React)
local usePooledEvent = require(script.Parent.usePooledEvent)
local useBinding = React.useBinding
local useMemo = React.useMemo
local import = RuntimeLib.import
local script2 = script
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local players = import(script2, ReplicatedStorage3, "rbxts", "node_modules", "@rbxts", "services").Players
local import2 = RuntimeLib.import
local script = script
local ReplicatedStorage4 = game:GetService("ReplicatedStorage")
import2(script, ReplicatedStorage4, "Client", "Interfaces", "Hooks", "useEvent")

return function()
	local v, v2 = useBinding(0)
	local v3, v4 = useBinding(0)
	local v5, v6 = useBinding(0)
	local v7, v8 = useBinding(0)

	local v9 = useMemo(function()
		return players.LocalPlayer:GetMouse()
	end, {})
	usePooledEvent(v9.Move, function()
		v6(v9.X - v:getValue())
		v8(v9.Y - v3:getValue())

		v2(v9.X)
		v4(v9.Y)
	end)
	return v, v3, v5, v7
end