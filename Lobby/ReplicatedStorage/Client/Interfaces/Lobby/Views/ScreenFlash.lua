local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ScreenFlashStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.ScreenFlashStore)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef

local function ScreenFlash(p)
	local setDisplayOrder = p.setDisplayOrder
	local setIgnoreGuiInset = p.setIgnoreGuiInset
	local v = useAtom(ScreenFlashStore.getState)
	local ref = useRef(nil)

	useEffect(function()
		setDisplayOrder(1000)
		setIgnoreGuiInset(true)
	end, { setDisplayOrder, setIgnoreGuiInset })

	useEffect(function()
		local current = ref.current

		if not current then
			return
		end

		local tween = TweenService:Create(current, v.tweenInfo, {
			BackgroundTransparency = v.visible and 0 or 1
		})

		tween:Play()

		return function()
			tween:Cancel()
		end
	end, { v })

	return createElement("Frame", {
		Name = "Flash",
		Active = v.visible,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ref = ref
	})
end

return ScreenFlash