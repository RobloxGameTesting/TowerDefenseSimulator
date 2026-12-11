local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local CutsceneStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
local EmoteWheel = require(ReplicatedStorage.Client.Interfaces.Universal.Components.EmoteWheel)
local HotKey = require(ReplicatedStorage.Client.Modules.HotKey)
local Network = require(ReplicatedStorage.Shared.UI.Network)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local React = require(ReplicatedStorage.Shared.UI.React)
local Stickers = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Stickers)
local StickerController = require(ReplicatedStorage.Client.Controllers.Shared.StickerController)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useView = require(ReplicatedStorage.Client.Interfaces.Hooks.useView)

local useRef = React.useRef
local useState = React.useState
local useMemo = React.useMemo
local useEffect = React.useEffect
local useCallback = React.useCallback
local createElement = React.createElement

local content = Content("Sticker")
local content2 = Content("Emote")

local channel = Network.Channel("Inventory")

local function getLocalCharacter(flag: boolean?)
	local v, v2

	if flag == false then
		v = PlayerReplicator.GetEntityFromPlayer(Players.LocalPlayer)
		v2 = not (v == nil)
	else
		v2, v = PlayerReplicator.GetLocalPlayer():await()
	end

	if v2 and v.Character then
		return v.Character
	end
end

local function usePages(items, items2)
	local state, setState = useState(1)

	local v = useMemo(function()
		local v = {}
		local count = 0
		local v2 = {}
		local v3 = {}

		for k in items do
			tbl.insert(v, k)
		end

		for k, item in items2 do
			local v4 = tbl.find(v, item)

			if not v4 then
				continue
			end

			local v5 = v[v4]
			v[v4] = v[k]
			v[k] = v5
		end

		for _, v4 in v do
			count += 1

			if v4 == "" then
				v4 = nil
			end

			tbl.insert(v2, v4)

			if not (count >= 6) then
				continue
			end

			tbl.insert(v3, v2)
			count = 0
			v2 = {}
		end

		if #v2 > 0 then
			tbl.insert(v3, v2)
		end

		return v3
	end, { items, items2 })

	return useMemo(function()
		return {
			index = state,
			page = v[state] or {},
			maxPages = math.max(1, #v),
			setPage = function(value: number)
				if #v < 2 then
					return
				end

				local v2 = math.clamp(value, 1, #v)

				if v2 ~= state then
					setState(v2)
				end
			end
		}
	end, { state, v, setState })
end

local function Emotes(_)
	local v = useRef(false)

	local v2, v3 = useView(true)
	local v4 = useSound("Swoosh", true)

	local state, setState = useState(false)
	local state2, setState2 = useState(nil)

	local v5 = useRef(nil)
	local v6 = useRef(nil)

	v6.current = state
	v5.current = state2 ~= nil

	local v7 = useCache("Inventory.Emotes", {})
	local v8 = useCache("Inventory.Stickers", {})

	local v9 = useMemo(function()
		return tbl.filter(v7, function(_, childName): boolean
			return content2:FindFirstChild(childName) ~= nil
		end)
	end, { v7 })

	local v10 = useMemo(function()
		return tbl.filter(v8, function(_, childName): boolean
			return content:FindFirstChild(childName) ~= nil
		end)
	end, { v8 })

	local v11 = useCache("Equipped.Emotes", {})
	local v12 = useCache("Equipped.Stickers", {})

	local v13 = usePages(v9, v11)
	local v14 = usePages(v10, v12)

	local items = useMemo(function()
		local v15 = {}

		for _, name in v13.page do
			tbl.insert(v15, { name = name, animation = true })
		end

		return v15
	end, { v13.page })

	local v15 = useMemo(function()
		local v15 = {}

		for _, name in v14.page do
			local stickers = Stickers(name)

			if stickers then
				tbl.insert(v15, { name = name, displayName = stickers.Name, icon = stickers.Icon })
			end
		end

		return v15
	end, { v14.page })

	local v16 = useMemo(function()
		return HotKey.new("Emote Wheel", Enum.KeyCode.DPadDown)
	end, {})

	local v17 = useMemo(function()
		return HotKey.new("Sticker Wheel", Enum.KeyCode.DPadUp)
	end, {})

	local v18 = useCallback(function()
		local v18 = v.current and "Inventory" or "Hotbar"
		v.current = false
		v3(v18)
	end)

	useEffect(function()
		local function isWheelOpeningBlocked() -- 2 equivalent calls inferred from this helper
			return v2:getValue() == "Tutorial" or CutsceneStore.getState().enabled
		end

		local function onWheelPressed(p, p2)
			if not p then
				return
			end

			local v19 = v2:getValue() == "Emotes"

			if not v19 and (v2:getValue() == "Tutorial" or CutsceneStore.getState().enabled) then
				return
			end

			if not v19 then
				if not p2 then
					local v20, v21 = PlayerReplicator.GetLocalPlayer():await()
					local character

					if v20 and v21.Character then
						character = v21.Character
					end

					if character and character:StopEmoting() then
						return
					end
				end

				v4()
			end

			local v20 = v.current and "Inventory" or "Hotbar"

			if v19 and v5.current then
				setState2(nil)
				v.current = false
			end

			v3(v19 and v20 or "Emotes")

			if v6.current ~= p2 then
				setState(p2)
			end
		end

		local pressedConnection = v16.Pressed:Connect(function(p)
			if not p then
				return
			end

			v.current = false
			onWheelPressed(p, false)
		end)

		local pressedConnection2 = v17.Pressed:Connect(function(p)
			if not p then
				return
			end

			v.current = false
			onWheelPressed(p, true)
		end)

		local emitter = ViewController:getEmitter("EquipEmote")
		local emitter2 = ViewController:getEmitter("ShowWheel")

		local connection = emitter:On("Equip", function(name, sticker)
			if isWheelOpeningBlocked() then -- inferred equivalent call
				return
			end

			setState2({ name = name, sticker = sticker })

			v.current = true
			setState(sticker == true)
			v3("Emotes")
		end)

		local connection2 = emitter2:On("Show", function(p, p2)
			if isWheelOpeningBlocked() then -- inferred equivalent call
				return
			end

			if p ~= "Stickers" then
				local v19, v20 = PlayerReplicator.GetLocalPlayer():await()
				local character

				if v19 and v20.Character then
					character = v20.Character
				end

				if character and character:StopEmoting() then
					return
				end
			end

			v.current = p2 ~= false
			setState(p == "Stickers")
			v3("Emotes")
		end)

		local v19 = ViewController:onViewChange(function(p)
			if p ~= "Emotes" and v5.current then
				setState2(nil)
			end
		end)

		return function()
			v19()

			connection:Disconnect()
			v16:Destroy()

			v17:Destroy()
			pressedConnection:Disconnect()

			pressedConnection2:Disconnect()
			connection2:Disconnect()
		end
	end, {})

	local onClose = useCallback(function()
		v18()
	end, {})

	local updatePage = useCallback(function(p)
		if state then
			v14.setPage(p)
		else
			v13.setPage(p)
		end
	end, { state, v13, v14 })

	local useItem = useCallback(function(p: number, p2)
		if not (p2 and p2.name) then
			return
		end

		if state then
			if state2 then
				v3("Loading")

				local v19, v20 = StickerController.equipSticker(state2.name, p):await()

				if not v19 then
					warn(v20)
				end

				v18()
				setState2(nil)

				return
			end

			StickerController.createSticker(p2.name)
		elseif state2 then
			v3("Loading")
			channel:FireServer("Equip", "Emote", state2.name, p)

			v18()
			setState2(nil)

			return
		else
			local v19, v20 = PlayerReplicator.GetLocalPlayer():await()
			local character

			if v19 and v20.Character then
				character = v20.Character
			end

			if character then
				character:StartEmoting(p2.name)
			end
		end

		v18()
	end, { state, items, v15, state2 })

	local v19 = {
		Visible = v2:map(function(p): boolean
			return p == "Emotes"
		end),
		page = state and v14.index or v13.index,
		maxPages = state and v14.maxPages or v13.maxPages,
		items = 0,
		onClose = 0,
		updatePage = 0,
		useItem = 0
	}
	items = state and v15 or items
	v19.items = items

	v19.onClose = onClose
	v19.updatePage = updatePage
	v19.useItem = useItem
	return createElement(EmoteWheel, v19)
end

return Emotes