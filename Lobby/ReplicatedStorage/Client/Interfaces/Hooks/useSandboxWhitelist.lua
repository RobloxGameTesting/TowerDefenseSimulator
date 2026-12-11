local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SandboxWhitelistHandler = require(ReplicatedStorage.Shared.Data.SharedData.SandboxWhitelistHandler)
local useAtomBinding = require(script.Parent.useAtomBinding)
local useReactBindings = require(script.Parent.useReactBindings)

local React = require(ReplicatedStorage.Shared.UI.React)

local function convert(items) -- 2 equivalent calls inferred from this helper
	local result = {}

	for _, item in items do
		result[item] = true
	end

	return result
end

return function(p: string)
	local v = useAtomBinding((React.useMemo(function()
		return SandboxWhitelistHandler(p)
	end, { p })))
	local state, setState = React.useState(function()
		return convert(v:getValue()) -- inferred equivalent call
	end)

	useReactBindings(function(items)
		setState(convert(items)) -- inferred equivalent call
	end, { v })

	return state
end