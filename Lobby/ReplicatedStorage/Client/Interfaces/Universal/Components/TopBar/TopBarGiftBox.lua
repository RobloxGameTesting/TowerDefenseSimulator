local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Giftbox = require(ReplicatedStorage.Client.Controllers.Lobby.LegacyLobbyInterfaceController.Elements.Menus.Container.Modules.Giftbox)

local GiftboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.GiftboxStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local useRef = React.useRef
local useMemo = React.useMemo
local useEffect = React.useEffect
local createElement = React.createElement

local function getGiftBoxTemplate()
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local templates = assets and assets:FindFirstChild("Templates")
	local templatesUi = templates and templates:FindFirstChild("UI")
	return templatesUi and templatesUi:FindFirstChild("Giftbox")
end

local function TopBarGiftBox(p)
	local ref = useRef()

	local giftBoxOpen = p.giftBoxOpen
	local setButtonVisible = p.setButtonVisible
	local v = ReactCharm.useSignalState(GiftboxStore.getShowButton)
	local v2 = useMemo(getGiftBoxTemplate, {})

	local v3 = useMemo(function()
		if not v2 then
			return nil
		end

		local frame = v2:Clone()
		frame.Name = "Frame"
		return frame
	end, { v2 })

	local v4 = useMemo(function()
		if not v3 then
			return nil
		end

		Giftbox.Container = v3.Content
		Giftbox:Initialize()
		return Giftbox
	end, { v3 })

	useEffect(function()
		setButtonVisible(v3 ~= nil and v)
	end, { v3, v })

	useEffect(function()
		if v3 and v4 then
			return function()
				v4:Destroy()
				v3:Destroy()
			end
		end
	end, { v3, v4 })

	useEffect(function()
		if v3 and ref.current then
			v3.Parent = ref.current
		end
	end, { v3, ref })

	useEffect(function()
		if not v4 then
			return
		end

		if giftBoxOpen then
			v4:Open()
		else
			v4:Close()
		end
	end, { v4, giftBoxOpen })

	if v3 and v4 then
		return createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 36),
			Position = UDim2.fromOffset(0, 0),
			AnchorPoint = Vector2.new(0, 0),
			BackgroundTransparency = 1,
			ref = ref
		}, {})
	end

	return nil
end

return TopBarGiftBox