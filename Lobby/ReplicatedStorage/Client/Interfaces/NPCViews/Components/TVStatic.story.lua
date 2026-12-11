local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChromaticAberration = require(script.Parent.ChromaticAberration)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TVStatic = require(script.Parent.TVStatic)

local function render()
	local percent, v = ReactFlow.useTween({ info = TweenInfo.new(1), start = 0, target = 0 })

	React.useEffect(function()
		local v2 = Maid.new()

		v2:Mark(task.spawn(function()
			task.wait(1)
			v({
				info = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				start = 0,
				target = 1
			})

			task.wait(5)

			v({
				info = TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				target = 0
			})
		end))

		return function()
			v2:Sweep()
		end
	end, {})

	return React.createElement("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		TVStatic = React.createElement(TVStatic, { enabled = true, windUpTime = 2 }),
		chromatic = React.createElement(ChromaticAberration, {
			objects = { workspace.e },
			enabled = true,
			windUpTime = 5,
			amplitude = 6,
			frequency = 2,
			mult = 0.02,
			percent = percent
		})
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(React.createElement(render, {}))

	return function()
		root:unmount()
	end
end