local v = {
	Mobile = {
		{
			ActionText = "FIRE",
			FireStick = true,
			Text = "FIRE",
			Icon = "",
			Position = UDim2.new(0.2, 0, 0.7, 0),
			Size = 100,
			CallBack = function(_) end
		},
		{
			Icon = "",
			ActionText = "RELOAD",
			FireStick = false,
			Text = "RELOAD",
			Position = UDim2.new(0.72, 0, 0.6, 0),
			Size = 60,
			CallBack = function(_) end
		},
		{
			Icon = "",
			ActionText = "EXIT",
			FireStick = false,
			Text = "EXIT",
			Position = UDim2.new(0.83, 0, 0.56, 0),
			Size = 60,
			CallBack = function(_) end
		}
	},
	Console = {
		{
			Key = Enum.KeyCode.ButtonX,
			ActionText = "RELOAD",
			CallBack = function(_) end,
			Layout = 2
		},
		{
			Key = Enum.KeyCode.ButtonB,
			ActionText = "EXIT",
			CallBack = function(_) end,
			Layout = 3
		},
		{
			Key = Enum.KeyCode.ButtonR2,
			ActionText = "FIRE",
			CallBack = function(_) end,
			Layout = 1
		}
	},
	PC = {
		{
			Key = Enum.KeyCode.R,
			ActionText = "RELOAD",
			CallBack = function(_) end,
			Layout = 2
		},
		{
			Key = Enum.KeyCode.X,
			ActionText = "EXIT",
			CallBack = function(_) end,
			Layout = 3
		},
		{
			Key = Enum.UserInputType.MouseButton1,
			ActionText = "FIRE",
			CallBack = function(_) end,
			Layout = 1
		}
	}
}

return function(p, p2)
	local clones = {}

	for _, v2 in v[p] or v.PC do
		local clone = table.clone(v2)
		function clone.CallBack(p3)
			if p2._inputCallbacks[v2.ActionText] then
				p2._inputCallbacks[v2.ActionText](p3)
			end
		end

		table.insert(clones, clone)
	end

	return clones
end