local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

local parentModule = require(script.Parent)
local starterPack = parentModule.StarterPack
local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useEffect = React.useEffect

local function Container()
	local v, v2 = useReactBinding(true)
	local endTime = useReactBinding(workspace:GetServerTimeNow() + 259200)

	useEffect(function()
		local thread = nil
		thread = task.delay(1, function()
			thread = nil
			v2(false)
		end)

		return function()
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end
	end, {})

	return createElement(starterPack, {
		ModalVisible = v,
		BannerVisible = v,
		EndTime = endTime,
		ToggleModal = function()
			v2(not v)
		end
	})
end

return function(p)
	local element = createElement(Container, {})
	React.mount(element, p)

	return function()
		root:unmount()
	end
end