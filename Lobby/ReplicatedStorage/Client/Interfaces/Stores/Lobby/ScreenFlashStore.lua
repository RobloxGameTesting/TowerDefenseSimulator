local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Promise = require(ReplicatedStorage.Packages.Promise)

local atom = Charm.atom({ visible = false, tweenInfo = TweenInfo.new(0) })
local ScreenFlashStore = {}

function ScreenFlashStore.getState()
	return atom()
end

local function fade(visible: boolean, tweenInfo)
	atom({ visible = visible, tweenInfo = tweenInfo })

	return Promise.delay(tweenInfo.DelayTime + tweenInfo.Time)
end

function ScreenFlashStore.fadeIn(tweenInfo)
	return fade(true, tweenInfo)
end

function ScreenFlashStore.fadeOut(tweenInfo)
	return fade(false, tweenInfo)
end

return ScreenFlashStore