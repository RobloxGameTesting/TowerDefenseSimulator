local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local ReactRoblox = require(ReplicatedStorage2.Shared.UI.ReactRoblox)

local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local RuntimeLib = require(ReplicatedStorage3:WaitForChild("rbxts"):WaitForChild("RuntimeLib"))
local import = RuntimeLib.import
local script2 = script
local ReplicatedStorage4 = game:GetService("ReplicatedStorage")
local v = import(script2, ReplicatedStorage4, "Client", "Interfaces", "Hooks", "useServerTick")

local import2 = RuntimeLib.import
local script3 = script
local ReplicatedStorage5 = game:GetService("ReplicatedStorage")
local banner = import2(
	script3,
	ReplicatedStorage5,
	"Client",
	"Interfaces",
	"Lobby",
	"Components",
	"StarterPack",
	"Banner"
).Banner
local import3 = RuntimeLib.import
local script4 = script
local ReplicatedStorage6 = game:GetService("ReplicatedStorage")
local v2 = import3(script4, ReplicatedStorage6, "Client", "Interfaces", "Components", "LargeUpsell")

local import4 = RuntimeLib.import
local script = script
local ReplicatedStorage7 = game:GetService("ReplicatedStorage")
local modal = import4(script, ReplicatedStorage7, "Client", "Interfaces", "Lobby", "Components", "StarterPack", "Modal").Modal
return {
	StarterPack = function(props)
		local currentTime = v()
		local endTime = props.EndTime
		local mapped = React.joinBindings({ currentTime = currentTime, endTime = endTime }):map(function(p)
			local v3 = math.max(0, p.endTime - p.currentTime)
			local v4 = math.floor(v3 % 60)
			local v5 = math.floor(v3 / 60 % 60)
			local v6 = math.floor(v3 / 3600)
			return string.format("%02d:%02d:%02d", v6, v5, v4)
		end)
		local banner2

		if props.BannerPortal then
			banner2 = React.createElement(v2, {
				Artwork = "rbxassetid://16455010681",
				Duration = mapped,
				ForegroundArtwork = "rbxassetid://16455010332",
				OnActivated = function()
					return props.ToggleModal(true)
				end,
				OriginalPrice = 740,
				ProductId = 1759399952,
				Title = "Starter Bundle!",
				Visible = props.BannerVisible
			})
		end

		local element = React.createElement(banner, {
			Clicked = function()
				return props.ToggleModal(true)
			end,
			Visible = props.BannerVisible,
			Duration = mapped
		})

		local createElement = React.createElement
		local fragment = React.Fragment
		local portalBanner

		if props.BannerPortal then
			portalBanner = ReactRoblox.createPortal({ Banner = banner2 }, props.BannerPortal)
		end

		return createElement(fragment, {}, {
			Banner = element,
			PortalBanner = portalBanner,
			Modal = React.createElement(modal, {
				Visible = props.ModalVisible,
				LeaveModal = function()
					return props.ToggleModal(false)
				end,
				Purchase = props.Purchase,
				Duration = mapped
			})
		})
	end
}