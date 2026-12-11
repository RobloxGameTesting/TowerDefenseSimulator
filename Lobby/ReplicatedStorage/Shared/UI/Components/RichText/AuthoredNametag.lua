local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(data)
	local v = { DesiredType = "Word", Particle = data.particle }

	function v:render(): boolean
		local roots = {}
		self.styleRoots = roots

		for _, v2 in self.labels:Get() do
			v2.TextColor3 = data.textColor
			v2.FontFace = data.fontFace

			local root = ReactRoblox.createRoot(v2)
			table.insert(roots, root)
			ReactRoblox.flushSync(function()
				root:render(createElement(React.Fragment, nil, {
					gradient = createElement("UIGradient", data.gradient),
					stroke = createElement("UIStroke", data.stroke)
				}))
			end)
		end

		return true
	end

	function v:cleanUp()
		if self.styleRoots then
			for _, styleRoot in self.styleRoots do
				styleRoot:unmount()
			end

			self.styleRoots = nil
		end
	end

	return v
end