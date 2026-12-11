local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)

local function RadioStory()
	local state, setState = React.useState(true)
	local state2, setState2 = React.useState(nil)
	local state3, setState3 = React.useState(true)

	local function fn() -- 1 equivalent call inferred from this helper
		setState2(UDim2.fromScale(0.5, 1.5))
		task.delay(0.5, function()
			setState(false)
		end)
	end

	if state then
		return React.createElement(parentModule, {
			Position = state2,
			onClose = function()
				print("Closed")
				fn() -- inferred equivalent call
			end,
			onSend = function(p, callback, callback2)
				if not state3 then
					return
				end

				if p ~= "a" then
					callback()
					return
				end

				print("Sent", p)
				callback2()
				setState3(false)
				task.delay(2.9, fn)
			end
		})
	end

	return nil
end

return {
	react = React,
	reactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox),
	story = function()
		return React.createElement(RadioStory)
	end
}