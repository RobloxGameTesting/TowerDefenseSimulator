local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Interfaces = ReplicatedStorage.Client.Interfaces
local shopFocus = Interfaces.Lobby.Views.ShopFocus
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Shared = ReplicatedStorage.Shared
local ui = Shared.UI
local Packages = ReplicatedStorage.Packages

local Network = require(Shared.Modules.Network)
local NewNetwork = require(Shared.Modules.NewNetwork)
local Promise = require(Packages.Promise)
local React = require(ui.React)
local Sift = require(Packages.Sift)

local InventoryContext = require(ReplicatedStorage.Client.Interfaces.Contexts.InventoryContext)
local ShopFocusStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.ShopFocusStore)

local CrateContents = require(Interfaces.Lobby.Components.ShopRevamp.CrateContents)
local CratePreview3D = require(shopFocus.PreviewClasses.CratePreview3D)
local EmotePreview3D = require(shopFocus.PreviewClasses.EmotePreview3D)
local HudCurrency = require(Interfaces.Lobby.Components.Hud.HudCurrency)
local Icons = require(Interfaces.LegacyInterface.Icons)

local LevelPreviewNavigation = require(Interfaces.Lobby.Components.ShopRevamp.PreviewInfo.LevelPreviewNavigation)
local NametagPreview3D = require(shopFocus.PreviewClasses.NametagPreview3D)
local PreviewCamera = require(shopFocus.PreviewCamera)
local PreviewInfo = require(Interfaces.Lobby.Components.ShopRevamp.PreviewInfo)

local PurchasePrompt = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PurchasePrompt)

local RestrictedCrateView = require(Interfaces.Lobby.Components.ShopRevamp.Components.RestrictedCrateView)
local TowerPreview3D = require(shopFocus.PreviewClasses.TowerPreview3D)
local TowerPreviewPanel = require(Interfaces.Lobby.Components.ShopRevamp.TowerPreviewPanel)

local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local TroopsModel = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.TroopsModel)

local channel = Network.Channel("Streaming")
local channel2 = NewNetwork.Channel("NewShop")

local useCache = require(Hooks.useCache)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useViewEnabled = require(Hooks.useViewEnabled)

local useCallback = React.useCallback
local useBinding = React.useBinding
local useEffect = React.useEffect
local createElement = React.createElement
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState

local v = {}

local function fetchTroopModel(name: string, skin: string?) -- 1 equivalent call inferred from this helper
	return Promise.new(function(callback, callback2, callback3)
		if not name then
			callback2("Invalid shop focus data")
			return
		end

		local flag = false
		callback3(function()
			flag = true
		end)

		local lastTime = os.clock()
		local v2 = skin or "Default"
		local v3 = v[name]

		if not v3 then
			v3 = {}
			v[name] = v3
		end

		local v4 = v3[v2] == true
		v3[v2] = true

		channel:FireServer("SelectTower", name, skin)

		local troopsModel = TroopsModel(name, skin)

		if not troopsModel then
			callback2(`Failed to fetch troop model for ShopFocus: {name}, {v2}`)
			return
		end

		local v5 = os.clock() - lastTime

		if not v4 and v5 < 0.5 then
			task.wait(0.5 - v5)
		end

		if flag then
			return
		end

		callback(troopsModel)
	end)
end

local function fetchLocalCharacterModel()
	return Promise.new(function(callback, callback2, _)
		local localPlayer = Players.LocalPlayer

		if not localPlayer then
			callback2("LocalPlayer is not available")
		elseif localPlayer.Character then
			callback(localPlayer.Character)
		else
			callback2("Character model not found for local player")
		end
	end)
end

local function cleanupShopFocusModel(p) -- 1 equivalent call inferred from this helper
	return Promise.new(function(callback)
		if p.current then
			p.current:Destroy()
			p.current = nil
		end

		callback()
	end)
end

local function getTowerPreviewDefinition(name: string, skin: string?)
	local troops = Troops(name)
	local stats = troops and troops.Stats
	local v2 = stats and (skin and stats[skin] or stats.Default)
	local result = { [0] = "Base Level" }

	if not v2 then
		return { maxLevel = 0, branchLevel = nil, pathCount = 0 }, {}, result
	end

	local branchLevel = nil
	local result2 = {}
	local pathCount = 0

	for i, upgrade in ipairs(v2.Upgrades) do
		if type(upgrade) == "table" then
			if type(upgrade[1]) == "table" then
				local titles = {}

				for j, v3 in ipairs(upgrade) do
					titles[j] = v3.Title or `Level {i}`
				end

				result[i] = titles

				if not branchLevel then
					pathCount = #upgrade
					branchLevel = i

					for j, v3 in ipairs(upgrade) do
						table.insert(result2, {
							path = j,
							title = v3.Title or `Path {j}`
						})
					end
				end
			else
				result[i] = upgrade.Title or `Level {i}`
			end
		else
			result[i] = `Level {i}`
		end
	end

	return {
		maxLevel = #v2.Upgrades,
		branchLevel = branchLevel,
		pathCount = pathCount
	}, result2, result
end

local function getPreviewLevelName(levelNames, state) -- 1 equivalent call inferred from this helper
	local v2 = levelNames[state.level]

	if type(v2) == "table" then
		v2 = v2[state.path or state.lastPath or 1]
	end

	if type(v2) == "string" and v2 ~= "" then
		return v2
	end

	if state.level == 0 then
		return "Base Level"
	end

	return `Level {state.level}`
end

return function()
	local v2 = useRef(nil)
	local v3 = useRef(nil)
	local v4 = useRef(nil)
	local v5 = useRef(nil)
	local v6 = useRef(nil)
	local v7 = useRef(false)
	local v8 = useRef(LevelPreviewNavigation.createInitialState())
	local v9 = useRef(0)
	local zoomInScalar, v10 = useBinding(1)
	local v11, v12 = useViewEnabled("ShopFocus")
	local itemData = useCharmSelector(ShopFocusStore.getShopFocusData, function(p)
		return p
	end)

	local currency = useCache("Values.Coins", 0, v11)
	local currency2 = useCache("Values.Gems", 0, v11)
	local state, setState = useState(LevelPreviewNavigation.createInitialState)
	local v13 = useRef(state)

	local state2, setState2 = useState(nil)
	local v14 = useMemo(function()
		if itemData.type ~= "tower" and itemData.type ~= "skin" then
			return {
				config = { maxLevel = 0, branchLevel = nil, pathCount = 0 },
				levelNames = { [0] = "Base Level" },
				pathOptions = {}
			}
		end

		local towerPreviewDefinition, pathOptions, levelNames = getTowerPreviewDefinition(itemData.name, itemData.skin)
		return {
			config = towerPreviewDefinition,
			levelNames = levelNames,
			pathOptions = pathOptions
		}
	end, { itemData.name, itemData.skin, itemData.type })
	local previewLevelName = getPreviewLevelName(v14.levelNames, state) -- inferred equivalent call
	local v15 = useCallback(function(current)
		v6.current = current

		if v7.current then
			return
		end

		local current2 = v9.current
		local function fn()
			if current2 ~= v9.current then
				return
			end

			local current3 = v6.current
			v6.current = nil

			local current4 = v2.current

			if not (current3 and current4 and current4.SetUpgrade) then
				v7.current = false
				return
			end

			local path = current3.path or current3.lastPath or 1

			if current4.upgradeLevel == current3.level and (current3.level == 0 or current4.path == path) then
				v8.current = current3

				if v6.current then
					fn()
				else
					v7.current = false
				end
			else
				v7.current = true

				current4:SetUpgrade(current3.level, path):andThen(function()
					if current2 ~= v9.current or v2.current ~= current4 then
						return
					end

					local model = current4.model

					local current5 = model and v3.current

					if current5 then
						current5:SetSubject(model, true)
					end

					v8.current = current3
				end):catch(function(p)
					warn(p)

					if current2 ~= v9.current or v2.current ~= current4 then
						return
					end

					v6.current = nil
					local current5 = v8.current
					v13.current = current5
					setState(current5)
				end):finally(function()
					if current2 ~= v9.current then
						return
					end

					if v6.current then
						fn()
					else
						v7.current = false
					end
				end)
			end
		end

		fn()
	end, {})

	local v16 = useCallback(function(current)
		if current == v13.current then
			return
		end

		v13.current = current
		setState(current)
		v15(current)
	end, { v15 })

	local onNextLevel = useCallback(function()
		v16(LevelPreviewNavigation.next(v13.current, v14.config))
	end, { v14.config, v16 })

	local onPreviousLevel = useCallback(function()
		v16(LevelPreviewNavigation.previous(v13.current, v14.config))
	end, { v14.config, v16 })

	local onPathSelected = useCallback(function(p: number)
		v16(LevelPreviewNavigation.selectPath(v13.current, v14.config, p))
	end, { v14.config, v16 })

	useEffect(function()
		local initialState = LevelPreviewNavigation.createInitialState()
		v9.current += 1
		v6.current = nil
		v7.current = false
		v8.current = initialState
		v13.current = initialState
		setState(initialState)
	end, { itemData })

	useEffect(function()
		if not v11 or itemData.type ~= "crate" or type(itemData.name) ~= "string" or itemData.name == "" then
			setState2(nil)
			return
		end

		local flag = false
		local name = itemData.name

		setState2(nil)
		task.spawn(function()
			local success, result = pcall(function()
				return channel2:invokeServer("getCratePreview", name)
			end)

			if flag then
				return
			end

			if success and type(result) == "table" then
				setState2(result)
			elseif not success then
				warn("[SHOP FOCUS] Failed to fetch crate preview: " .. tostring(result))
			end
		end)

		return function()
			flag = true
		end
	end, { v11, itemData.type, itemData.name })

	useEffect(function()
		local current = PreviewCamera.new()
		local v17 = nil
		v3.current = current

		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local position = current.distanceSpring:getPosition()

			if position == v17 then
				return
			end

			v17 = position
			v10(current:GetZoomInScalar())
		end)

		return function()
			renderSteppedConnection:Disconnect()

			if v3.current == current then
				v3.current = nil
			end

			current:Destroy()
		end
	end, {})

	useEffect(function()
		if v11 then
			return
		end

		local current = v3.current

		if current then
			current:Disable():catch(warn)
		end

		cleanupShopFocusModel(v2):catch(warn) -- inferred equivalent call
	end, { v11 })

	useEffect(function()
		if not v11 or Sift.Dictionary.equals(itemData, {}) then
			return
		end

		local flag = false
		local v17 = nil

		local function destroyLoadingPreview() -- 6 equivalent calls inferred from this helper
			local v18 = v17
			v17 = nil

			if v18 then
				v18:Destroy()
			end
		end

		local function handleItemError(p)
			destroyLoadingPreview() -- inferred equivalent call

			if not flag then
				warn(p)
			end
		end

		if v4.current then
			v4.current:cancel()
			v4.current = nil
		end

		if v5.current and type(v5.current) ~= "boolean" then
			v5.current:cancel()
			v5.current = nil
		end

		if v2.current then
			v2.current:Destroy()
			v2.current = nil
		end

		local current = v3.current

		if not current then
			warn("PreviewCamera not initialized for ShopFocus")
			return
		end

		local kind = itemData.type

		local current3 = current:Enable():andThenCall(cleanupShopFocusModel, v2):andThen(function()
			if flag then
				return
			end

			if kind == "tower" or kind == "skin" then
				local current2 = fetchTroopModel(itemData.name, itemData.skin):andThen(function(instance) -- inferred equivalent call
					local clone = instance:Clone()
					local current2 = TowerPreview3D.new(clone, itemData.name)
					v17 = current2
					return current2:Spawn():andThen(function()
						if flag then
							destroyLoadingPreview() -- inferred equivalent call
						else
							v17 = nil
							v2.current = current2
							v15(v13.current)
						end
					end)
				end):catch(handleItemError)
				v5.current = current2
				return current2
			else
				local function fn(callback, callback2, _)
					local localPlayer = Players.LocalPlayer

					if not localPlayer then
						callback2("LocalPlayer is not available")
					elseif localPlayer.Character then
						callback(localPlayer.Character)
					else
						callback2("Character model not found for local player")
					end
				end

				if kind == "emote" then
					local current2 = Promise.new(fn):andThen(function(instance)
						instance.Archivable = true
						local clone = instance:Clone()
						instance.Archivable = false

						local current2 = EmotePreview3D.new(clone)
						v17 = current2
						return current2:Spawn():andThen(function()
							if flag then
								destroyLoadingPreview() -- inferred equivalent call
							else
								current2:PlayEmote(itemData.name, true)
								v17 = nil
								v2.current = current2
							end
						end)
					end):catch(handleItemError)
					v5.current = current2
					return current2
				elseif kind == "nametag" then
					local current2 = Promise.new(fn):andThen(function(instance)
						instance.Archivable = true
						local clone = instance:Clone()
						instance.Archivable = false

						local current2 = NametagPreview3D.new(clone)
						v17 = current2
						current2:Spawn(Players.LocalPlayer.DisplayName, itemData.name)

						if flag then
							destroyLoadingPreview() -- inferred equivalent call
						else
							v17 = nil
							v2.current = current2
						end
					end):catch(handleItemError)
					v5.current = current2
					return current2
				else
					if kind ~= "crate" then
						warn("Unknown shop focus data type: " .. tostring(kind))
						return
					end

					local current2 = CratePreview3D.new(itemData.name)
					v17 = current2

					local current3 = current2:Spawn():andThen(function()
						if flag then
							destroyLoadingPreview() -- inferred equivalent call
						else
							v17 = nil
							v2.current = current2
						end
					end):catch(handleItemError)
					v5.current = current3
					return current3
				end
			end
		end):andThen(function()
			if flag then
				return
			end

			local current2 = v2.current
			local model = current2 and current2.model

			if model then
				current:SetSubject(model)
			else
				warn("No model found for shop focus preview object")
			end
		end):catch(warn)
		v4.current = current3

		return function()
			flag = true
			v9.current += 1
			v6.current = nil
			v7.current = false
			destroyLoadingPreview() -- inferred equivalent call
			current:ClearSubject()

			if v4.current == current3 then
				current3:cancel()
				v4.current = nil
			end

			local current2 = v5.current

			if current2 and type(current2) ~= "boolean" then
				current2:cancel()

				if v5.current == current2 then
					v5.current = nil
				end
			end
		end
	end, { v15, itemData, v11 })

	if not v11 then
		return
	end

	if Sift.Dictionary.equals(itemData, {}) then
		return
	end

	return createElement(PurchasePrompt, {
		render = function(purchasePrompt)
			local inventoryProvider = InventoryContext.inventoryProvider
			local v17 = {
				CurrencyHolder = createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.95, 0.1),
					Size = UDim2.fromScale(0.07, 0.07),
					ZIndex = 2
				}, {
					UIListLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						Padding = UDim.new(0.08, 0),
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Top
					}),
					CoinsLabel = createElement(HudCurrency, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						AutomaticSize = Enum.AutomaticSize.X,
						LayoutOrder = 0,
						Size = UDim2.fromScale(0, 0.8),
						currency = currency,
						icon = Icons.Coins,
						name = "Coins"
					}),
					GemsLabel = createElement(HudCurrency, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						AutomaticSize = Enum.AutomaticSize.X,
						LayoutOrder = 1,
						Size = UDim2.fromScale(0, 0.8),
						currency = currency2,
						icon = Icons.Gems,
						name = "Gems",
						textColor = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 201, 246)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 100, 234))
						}),
						textStokeColor = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(107, 36, 94)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 38, 99))
						})
					})
				}),
				MainFrame = 0
			}

			local v18 = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1)
			}
			local v19 = {
				UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
					AspectRatio = 2
				}),
				Panel = createElement(PreviewInfo, {
					itemData = itemData,
					levelName = previewLevelName,
					onClose = function()
						v12(itemData.returnView or "Shop")
					end,
					onNextLevel = onNextLevel,
					onPathSelected = onPathSelected,
					onPreviousLevel = onPreviousLevel,
					pathOptions = v14.pathOptions,
					previewConfig = v14.config,
					previewState = state,
					purchasePrompt = purchasePrompt
				}),
				TowerPreviewPanel = 0,
				CrateContents = 0,
				RestrictedCrateView = 0
			}
			local towerPreviewPanel

			if itemData.type == "tower" or itemData.type == "skin" then
				towerPreviewPanel = createElement(TowerPreviewPanel, {
					level = state.level,
					path = state.path or state.lastPath,
					skinName = itemData.skin,
					towerName = itemData.name,
					zoomInScalar = zoomInScalar
				})
			end

			v19.TowerPreviewPanel = towerPreviewPanel
			local crateContents

			if itemData.type == "crate" then
				crateContents = createElement(CrateContents, { crateName = itemData.name })
			end

			v19.CrateContents = crateContents
			local restrictedCrateView

			if itemData.type == "crate" and state2 then
				restrictedCrateView = createElement(RestrictedCrateView, { crate = state2 })
			end

			v19.RestrictedCrateView = restrictedCrateView
			v17.MainFrame = createElement("Frame", v18, v19)
			return createElement(inventoryProvider, {}, v17)
		end
	})
end