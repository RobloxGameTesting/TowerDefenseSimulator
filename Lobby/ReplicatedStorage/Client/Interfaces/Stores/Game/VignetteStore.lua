local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local v = { transparency = 1, tweenInfo = TweenInfo.new(0.5), color = Color3.new(0, 0, 0) }

local signal, v2 = Charm.signal(v)

return {
	["getState"] = signal,
	setAnimationData = function(data)
		local v3 = signal()
		local v4 = {
			transparency = data.transparency or v3.transparency,
			tweenInfo = data.tweenInfo or v3.tweenInfo,
			color = data.color or v3.color
		}

		if v4.transparency == v3.transparency and v4.tweenInfo == v3.tweenInfo and v4.color == v3.color then
			return
		end

		v2(v4)
	end
}