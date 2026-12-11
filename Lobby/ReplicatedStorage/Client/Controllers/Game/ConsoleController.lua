local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

task.spawn(function()
	local HotbarStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.HotbarStore)

	local Cache = require(ReplicatedStorage.Client.Modules.Cache)

	local ConsumableController = require(ReplicatedStorage.Client.Controllers.Shared.ConsumableController)
	local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
	local Hotbar = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Elements.Hotbar)

	local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

	local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)

	local PathPlacementCursorController2 = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
	local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)
	local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
	local upgradeHandler = require(ReplicatedStorage.Client.Controllers.Game.LegacyGameInterfaceController.Upgrade.upgradeHandler)

	local v = 0
	local v2 = 0
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		local expect = PlayerReplicator.GetLocalPlayer():expect()

		local cache = Cache("Inventory.Troops")
		local v3 = expect.Replicator:Get(GameState.GameMode == "PVP" and "EquippedPVPTowers" or "EquippedTowers")

		local v4 = expect.Replicator:Get(GameState.GameMode == "PVP" and "EquippedPVPConsumables" or "EquippedConsumables")
			or {}

		if not gameProcessed then
			if input.KeyCode == Enum.KeyCode.ButtonR1 then
				if HotbarStore.getState().consumablesEnabled then
					if PathPlacementCursorController.active then
						local count = #v4

						if count == 0 then
							return
						end

						v2 = (v2 + 1) % count

						local v5 = v4[v2 + 1]

						NewPlacementController:Stop()
						ConsumableController.Unequip()
						ConsumableController.Equip(v5)
					end
				elseif NewPlacementController.Active then
					v = (v + 1) % #v3
					local v5 = v3[v + 1]

					local v6 = v5 and cache._data[v5]

					if not v6 then
						return
					end

					Hotbar.Clicked:Fire(v5, v6.Skin, v6.GoldenPerks)
				else
					local place = PathPlacementCursorController2.active and PathPlacementCursorController2.Place

					if place then
						place:Fire()
					end
				end
			elseif input.KeyCode == Enum.KeyCode.ButtonB then
				GuiService.SelectedObject = nil

				if NewPlacementController.Active then
					NewPlacementController:Stop()
				else
					upgradeHandler:clearTroop()
				end

				if PathPlacementCursorController2.active then
					PathPlacementCursorController2:Stop()
				end
			elseif input.KeyCode == Enum.KeyCode.ButtonL1 then
				if HotbarStore.getState().consumablesEnabled then
					if NewPlacementController.Active then
						local count = #v4

						if count == 0 then
							return
						end

						v2 = (v2 - 1) % count
						local v5 = v4[v2 + 1]

						NewPlacementController:Stop()
						ConsumableController.Unequip()
						ConsumableController.Equip(v5)
					end
				elseif NewPlacementController.Active then
					v = (v - 1) % #v3
					local v5 = v3[v + 1]

					local v6 = v5 and cache._data[v5]

					if not v6 then
						return
					end

					Hotbar.Clicked:Fire(v5, v6.Skin, v6.GoldenPerks)
				end
			elseif input.KeyCode == Enum.KeyCode.ButtonY then
				if HotbarStore.getState().consumablesEnabled then
					local replicator = GameState.Replicator

					if not replicator:Get("GameStarted") or replicator:Get("GameOver") then
						Notification.Create({
							Text = "You can only use consumables during a game!",
							Color = Color3.fromRGB(255, 0, 0)
						})

						return
					end

					if not replicator:Get("TowerInteraction") then
						Notification.Create({
							Text = "You can't use consumables right now!",
							Color = Color3.fromRGB(255, 0, 0)
						})

						return
					end

					local v5 = v4[v2 + 1]

					if not v5 then
						return
					end

					NewPlacementController:Stop()
					ConsumableController.Unequip()
					ConsumableController.Equip(v5)
				else
					local v5 = v3[v + 1]

					local v6 = v5 and cache._data[v5]

					if not v6 then
						return
					end

					Hotbar.Clicked:Fire(v5, v6.Skin, v6.GoldenPerks)
				end
			elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
				if NewPlacementController.Active then
					NewPlacementController.Rotate:Fire()
				else
					v2 = 0
				end
			end
		end
	end)
end)
return {}