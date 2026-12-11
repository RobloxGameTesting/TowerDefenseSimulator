local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Network = require(ReplicatedStorage.Shared.UI.Network)
local Player = require(ServerStorage.Server.Modules.Player)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local Controller = {}

function Controller.CreateContext(state)
	local cframe = CFrame.new(state.position, state.position - state.direction * Vector3.new(1, 0, 1))

	state.startPosition = cframe * CFrame.new(0, 60, -300)
	state.endPosition = cframe * CFrame.new(0, 60, 300)

	state.cashGiven = 1000
	state.tweenTime = 9
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, _, callback2)
		TimescaleUtilities.Delay(p.Context.tweenTime / 2 + 5.499, function()
			local create = Create("Sound", { SoundId = "rbxassetid://17431361510", Volume = 1 })

			local clone = ReplicatedStorage.Assets.Effects.Client["Supply Drop"]:Clone()
			create.Parent = clone.PrimaryPart
			create:Play()

			clone.Parachute.Transparency = 1
			clone:PivotTo(CFrame.new(p.Context.position))
			clone.Parent = workspace.Terrain
			clone.PrimaryPart.Pickup.ProximityPrompt.Enabled = true

			clone.PrimaryPart.UI.BillboardGui.Frame.Owner.Text = `{Players:GetNameFromUserIdAsync(p.Context.playerId)}'s`

			clone.PrimaryPart.UI.BillboardGui.Frame.Value.Text = `${Comma(p.Context.cashGiven)}`

			spr.target(clone.PrimaryPart.UI.BillboardGui.Frame.UIScale, 0.6, 3, { Scale = 1 })

			clone.PrimaryPart.Pickup.ProximityPrompt.Triggered:Connect(function(player)
				if player.UserId ~= p.Context.playerId then
					Network.Channel("Notification"):FireClient(player, "Create", {
						Text = "Error: This supply drop belongs to another player",
						Color = Color3.fromRGB(255, 0, 0)
					})

					return
				end

				clone:Destroy()

				Network.Channel("ConsumableEvent"):FireAllClients(
					"SupplyDropEffect",
					p.Context.position + Vector3.new(0, 1, 0)
				)

				Network.Channel("Notification"):FireClient(player, "Create", {
					Text = `Claimed {Comma(p.Context.cashGiven)} cash!`,
					Color = Color3.fromRGB(0, 255, 106)
				})

				Player.GetEntityFromPlayer(player):AddCash(p.Context.cashGiven)
			end)

			TimescaleUtilities.Delay(60, function()
				if clone and clone.Parent then
					clone:Destroy()
				end

				callback()
			end)

			callback2(function()
				if clone and clone.Parent then
					clone:Destroy()
				end
			end)
		end)
	end)
end

return Controller