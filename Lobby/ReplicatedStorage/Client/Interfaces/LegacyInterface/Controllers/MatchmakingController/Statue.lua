local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local content = Content("Maps")

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local MatchmakingStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.MatchmakingStore)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local Charm = require(ReplicatedStorage.Packages.Charm)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Emitter = require(ReplicatedStorage.Shared.Modules.Emitter)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MapRotationController = require(ReplicatedStorage.Client.Controllers.Lobby.MapRotationController)

local LocalPlayer = Players.LocalPlayer
local Level = LocalPlayer:WaitForChild("Level")

local v = FFlagController.get("event.impossibleActive", false)

local v2 = {
	sandbox = "Sandbox",
	survival = "Survival",
	hardcore = "Hardcore",
	pvp = "PVP",
	halloween_live_event2025 = "halloween_live_event2025",
	halloween_act_1 = "HalloweenNight1",
	halloween_act_2 = "HalloweenNight2",
	halloween_act_3 = "HalloweenNight3",
	christmas2025 = "Christmas 2025",
	adidas_map_1 = "Map1Adidas",
	adidas_map_2 = "Map2Adidas",
	adidas_map_3 = "Map3Adidas"
}

local v3 = {
	["PVP_lowRanks"] = Color3.new(0.368627, 1, 0),
	PVP_midRanks = Color3.new(1, 0.482353, 0),
	PVP_highRanks = Color3.new(1, 0.14902, 0)
}

local v4 = {
	Act1Easy = "Easy",
	Act2Easy = "Easy",
	Act3Easy = "Easy",
	Act1 = "Hard",
	Act2 = "Hard",
	Act3 = "Hard",
	PlsDonate = "Easy",
	PlsDonateHard = "Hard",
	PVP_lowRanks = "Easy",
	PVP_midRanks = "Medium",
	PVP_highRanks = "Hard",
	SummerEasy = "Easy",
	SummerMedium = "Medium",
	SummerHard = "Hard",
	SummerExperimental = "Experimental"
}

local v5 = {
	badlands = 25,
	polluted = 25,
	halloween = 25,
	hardcore = 50,
	sandbox = 250,
	act1 = 5,
	act2 = 5,
	act3 = 5
}

local Statue = {}

function Statue.__index(_, p)
	return Emitter[p] or Statue[p]
end

function Statue.new(instance, emitter)
	local characters = instance:FindFirstChild("Characters") or instance:WaitForChild("Character")
	local boundary = instance:WaitForChild("Boundary")

	local mode = instance:GetAttribute("Mode")
	local challenge = instance:GetAttribute("Challenge")
	local night = instance:GetAttribute("Night")
	local disabled = instance:GetAttribute("Disabled")
	local difficulties = instance:GetAttribute("Difficulties")
		and string.split(instance:GetAttribute("Difficulties"), ",")
		or {}

	if mode == "hunt_2025" then
		local cache = Cache("Flags")
		local v6 = cache:Get():expect()

		if v6 and v6.Hunt2025 and not table.find(difficulties, "Mega") then
			table.insert(difficulties, "Mega")
		end

		cache.Updated:Connect(function()
			v6 = cache:Get():expect()

			if v6 and v6.Hunt2025 then
				if not table.find(difficulties, "Mega") then
					table.insert(difficulties, "Mega")
				end
			else
				local index = table.find(difficulties, "Mega")

				if index then
					table.remove(difficulties, index)
				end
			end
		end)

		if v() and not table.find(difficulties, "Impossible") then
			table.insert(difficulties, "Impossible")
		end

		FFlagController.Updated:Connect(function()
			if v() then
				if not table.find(difficulties, "Impossible") then
					table.insert(difficulties, "Impossible")
				end
			else
				local index = table.find(difficulties, "Impossible")

				if index then
					table.remove(difficulties, index)
				end
			end
		end)
	end

	assert(mode, "Statue must have matchmaking mode")
	assert(not night or type(night) == "number", "Statue night must be a number")

	local maid = Maid.new()

	local level = v5[mode] or 0
	local locked = Level.Value < level

	local object = setmetatable({
		Events = {},
		_shown = false,
		_enabled = instance:GetAttribute("Enabled") ~= false,
		_showNewMenu = instance:GetAttribute("ShowNewMenu") ~= false,
		_disabled = disabled,
		_noMatchmaking = mode == "sandbox",
		_emitter = emitter,
		_locked = locked,
		_level = level,
		_mode = mode,
		_challenge = challenge,
		_night = night,
		_difficulties = difficulties,
		_christmas = instance:HasTag("CHRISTMAS_STATUE"),
		_character = characters,
		_boundary = boundary,
		_statue = instance,
		_maid = maid
	}, Statue)

	object:init()
	object:On("show_prompt", function(p)
		if object._locked then
			return
		end

		if object._enabled then
			object:SetShown(p)
		else
			object:SetShown(false)
		end
	end)

	object._maid:Mark(instance:GetAttributeChangedSignal("Enabled"):Connect(function()
		object:SetEnabled(instance:GetAttribute("Enabled") == true)
	end))

	return object
end

function Statue:init()
	if not RunService:IsRunning() then
		return
	end

	local statue = self._statue
	local maid = self._maid

	local prompt = Create("ProximityPrompt", {
		Name = "Interaction",
		RequiresLineOfSight = false,
		Style = Enum.ProximityPromptStyle.Custom,
		Exclusivity = (statue:HasTag("NIGHT_STATUE") or statue:HasTag("CHRISTMAS_STATUE")) and Enum.ProximityPromptExclusivity.OneGlobally or statue:GetAttribute("Exclusivity") and Enum.ProximityPromptExclusivity[statue:GetAttribute("Exclusivity")] or Enum.ProximityPromptExclusivity.AlwaysShow,
		ObjectText = self._statue:GetAttribute("DisplayText") or string.format("Play a %s game", statue.Name),
		Enabled = self._enabled and not self._locked,
		MaxActivationDistance = self._statue:GetAttribute("Range") or 10,
		Parent = self._boundary
	})

	prompt:SetAttribute("BaseText", prompt.ObjectText)

	local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad)
	local highlight = Instance.new("Highlight")
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillTransparency = 1
	highlight.OutlineTransparency = 1
	highlight.Enabled = false
	highlight.Parent = statue

	local maps = statue:FindFirstChild("Maps", true)
	local mapReset = statue:FindFirstChild("MapReset", true)

	if maps then
		local images = {}

		for _, image in ipairs(maps:GetChildren()) do
			if image:IsA("ImageLabel") then
				table.insert(images, image)
			end
		end

		local v6 = 0

		local function updateMapResetText()
			if not mapReset then
				return
			end

			local v7 = math.max(v6 - os.time(), 0)

			local v8 = math.floor(v7 / 3600)
			local v9 = math.floor(v7 % 3600 / 60)
			local v10 = math.floor(v7 % 60)

			mapReset.Text = string.format("Maps reset | %02d:%02d:%02d", v8, v9, v10)
		end

		local function updateRotationVisuals(data)
			local maps2 = data and data.maps or {}
			local currentTime = data and data.currentTime
			local endTime = data and data.endTime

			if currentTime and endTime then
				v6 = os.time() + (endTime.UnixTimestamp - currentTime.UnixTimestamp)
			else
				v6 = 0
			end

			updateMapResetText()

			for i, v7 in ipairs(images) do
				local map = maps2[i]
				local module = nil

				if map then
					local child = content:FindFirstChild(map, true)

					if child then
						module = require(child)
					else
						warn("Map asset not found: " .. map)
					end
				end

				v7.Visible = module ~= nil
				v7.Image = string.format("rbxassetid://%d", module and module.Icon or 0)
			end
		end

		maid:Mark(Charm.listen(MapRotationController.getRotation, updateRotationVisuals))

		if mapReset then
			local v7 = true
			local thread = task.spawn(function()
				while v7 and statue:IsDescendantOf(workspace) do
					updateMapResetText()
					task.wait(1)
				end
			end)

			maid:Mark(function()
				v7 = false

				if coroutine.status(thread) ~= "dead" then
					task.cancel(thread)
				end
			end)
		end

		self._mapReset = mapReset
		self._maps = maps
	end

	local highlight2 = self._character:FindFirstChildOfClass("Highlight")
	local levelLock = self._boundary:FindFirstChild("LevelLock")
	local billboardGui = self._boundary:FindFirstChild("BillboardGui")

	if highlight2 then
		highlight2.Enabled = not self._enabled or self._locked
		self._highlightLocked = highlight2
	end

	if billboardGui then
		billboardGui.Enabled = not self._locked
	end

	if levelLock then
		levelLock.Enabled = self._locked
		levelLock.Status.TextLabel.Text = `Lv. {self._level}`
	end

	self._prompt = prompt
	self._highlight = highlight
	self._highlightTweenInfo = tweenInfo

	self:SetDisabled(self._disabled)

	maid:Mark(function()
		if self._highlightTween then
			self._highlightTween:Cancel()
			self._highlightTween = nil
		end
	end)
	maid:Mark(prompt)
	maid:Mark(highlight)

	if self._mode == "sandbox" then
		local function updateOnSandbox() -- 1 equivalent call inferred from this helper
			if LocalPlayer:GetAttribute("SandboxAccess") then
				self._locked = false
				self._level = 0

				prompt.Enabled = true

				if levelLock then
					levelLock.Enabled = false
				end

				if highlight2 then
					highlight2.Enabled = false
				end

				if billboardGui then
					billboardGui.Enabled = true
				end
			end
		end

		maid:Mark(LocalPlayer:GetAttributeChangedSignal("SandboxAccess"):Connect(updateOnSandbox))
		updateOnSandbox() -- inferred equivalent call
	end

	maid:Mark(Level.Changed:Connect(function(p)
		self._locked = p < self._level

		prompt.Enabled = self._enabled and not self._locked

		if levelLock then
			levelLock.Enabled = self._locked
		end

		if highlight2 then
			highlight2.Enabled = not self._enabled or self._locked
		end

		if billboardGui then
			billboardGui.Enabled = not self._locked
		end
	end))

	maid:Mark(prompt.PromptShown:Connect(function()
		self:Emit("show_prompt", true)
	end))

	maid:Mark(prompt.PromptHidden:Connect(function()
		self:Emit("show_prompt", false)
	end))

	maid:Mark(prompt.Triggered:Connect(function(player)
		if player ~= LocalPlayer or self._disabled or not self._enabled or self._locked then
			return
		end

		local night = self:GetNight()
		local nights = LocalPlayer:FindFirstChild("Nights")

		if night and nights and (nights:GetAttribute(statue:GetAttribute("Event") or "Adidas2026") or 1) < night then
			Notification.Create({
				Text = "You have not unlocked this map yet!",
				Color = Color3.fromRGB(236, 0, 0)
			})
		elseif self._showNewMenu and statue:GetAttribute("DirectMatchmaking") == true then
			MatchmakingStore.setDirectStatue(statue)
			ViewController:setView("PromptMatchmaking")
		else
			local v6 = v2[self._mode]

			if v6 and self._showNewMenu then
				local v7 = (v6 == "Survival" or v6 == "PVP" or self._statue:GetAttribute("ShowDifficulty"))
					and "Difficulty"
					or "Player"

				if self._statue.Name == "SpecialGamemodes" then
					v6 = "Special Modes"
					v7 = "Difficulty"
				end

				if ViewController:getCurrentView() == "PromptMatchmaking" then
					return
				end

				ViewController:getEmitter("MatchmakingPrompt"):Emit("Show", v6, nil, v7)
			else
				if not self._noMatchmaking then
					if next(self._difficulties) then
						ViewController:setView("Matchmaking")
						local buttons = {}

						for _, difficulty in ipairs(self._difficulties) do
							table.insert(buttons, {
								Text = v4[difficulty] or difficulty,
								Color = v3[difficulty] or Color3.new(0, 0.749019, 1),
								Clicked = function()
									ViewController:closePrompt()

									self:Emit(
										"triggered",
										self:GetMode(),
										self:GetNight(),
										self:GetChristmas(),
										difficulty,
										self:GetChallenge()
									)
								end
							})
						end

						table.insert(buttons, {
							Text = "Cancel",
							Clicked = function()
								ViewController:setView("Hotbar")
								ViewController:closePrompt()
							end
						})

						ViewController:prompt({
							Override = true,
							Subject = "Select Difficulty",
							Description = "Choose a difficulty to play on",
							Icon = "rbxassetid://10777737541",
							Buttons = buttons
						})
					else
						self:Emit(
							"triggered",
							self:GetMode(),
							self:GetNight(),
							self:GetChristmas(),
							nil,
							self:GetChallenge()
						)
					end
				end

				if not self._noMatchmaking then
					return
				end

				self._emitter:Emit("manualMatch", self:GetMode())
			end
		end
	end))
end

function Statue:Destroy()
	self._maid:Sweep()
	table.clear(self)

	setmetatable(self, nil)
end

function Statue:GetMode()
	return self._mode
end

function Statue:GetNight()
	return self._night
end

function Statue:GetChristmas()
	return self._christmas
end

function Statue:GetChallenge()
	return self._challenge
end

function Statue:SetShown(shown)
	if self._shown == shown then
		return
	end

	self._shown = shown

	if self._highlightTween then
		self._highlightTween:Cancel()
	end

	self._highlightTween = TweenService:Create(self._highlight, self._highlightTweenInfo, {
		FillTransparency = shown and 0.4 or 1,
		OutlineTransparency = shown and 0 or 1
	})

	self._highlightTween:Play()
end

function Statue:SetDisabled(disabled)
	local color

	if disabled then
		color = Color3.new(1, 0, 0)
	else
		color = Color3.new(1, 1, 1)
	end

	self._disabled = disabled
	self._highlight.OutlineColor = color
	self._highlight.FillColor = color

	self._prompt.ObjectText = disabled and "[DISABLED] " or "" .. self._prompt:GetAttribute("BaseText")
end

function Statue:SetEnabled(enabled)
	self._enabled = enabled
	self._prompt.Enabled = self._enabled and not self._locked

	if not self._enabled then
		self:SetShown(false)
	end

	if self._highlightLocked then
		self._highlightLocked.Enabled = not self._enabled or self._locked
	end
end

return Statue