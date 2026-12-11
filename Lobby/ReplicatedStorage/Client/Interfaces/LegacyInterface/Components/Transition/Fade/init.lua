local TweenService = game:GetService("TweenService")

local Property = require(script.Property)

return function(p, folder, options, flag: boolean)
	local duration = (options or {}).Duration or 0.2
	local v = p == true
	local descendants = folder:GetDescendants()

	if flag then
		table.insert(descendants, folder)
	end

	for _, instance in ipairs(descendants) do
		local v2 = {}

		Property(instance, v, function(p2, p3, p4)
			instance[p2] = p3
			v2[p2] = p4
		end)

		if next(v2) then
			TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In), v2):Play()
		end
	end
end