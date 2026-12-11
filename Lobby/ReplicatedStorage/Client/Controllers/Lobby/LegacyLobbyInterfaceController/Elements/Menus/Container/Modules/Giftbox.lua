local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ui = Shared.UI

local Confetti = require(ui.Components.Confetti)
local GiftboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.GiftboxStore)
local Network = require(Shared.Modules.Network)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local RichText = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Components.RichText)
local Seasons = require(Shared.Data.Seasons)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local channel = Network.Channel("Gifts")
local channel2 = Network.Channel("Seasons")

local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quad)
local tweenInfo2 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local tweenInfo3 = TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local color = Color3.fromRGB(255, 170, 0)

local Giftbox = {}
Giftbox.__index = Giftbox

Giftbox.Opened = Signal.new()
Giftbox.Closed = Signal.new()

local function merge(gifts, seasons)
	local result = {}

	for _, item in ipairs(gifts) do
		table.insert(result, item)
	end

	for _, item in ipairs(seasons) do
		table.insert(result, item)
	end

	return result
end

local function disconnect(cleanup) -- 1 equivalent call inferred from this helper
	if cleanup == nil then
		return
	end

	if typeof(cleanup) == "RBXScriptConnection" then
		cleanup:Disconnect()
	elseif type(cleanup) == "function" then
		cleanup()
	elseif typeof(cleanup) == "Instance" then
		cleanup:Destroy()
	end
end

local function applyProperties(instance, goal) -- 1 equivalent call inferred from this helper
	if not instance then
		return
	end

	for k, item in goal do
		instance[k] = item
	end
end

local function playTween(p, instance, tweenInfo4, goal) -- 24 equivalent calls inferred from this helper
	if not instance then
		return
	end

	if tweenInfo4 then
		local tween = TweenService:Create(instance, tweenInfo4, goal)
		table.insert(p.Tweens, tween)
		tween:Play()
	else
		applyProperties(instance, goal) -- inferred equivalent call
	end
end

local function cancelTweens(p) -- 3 equivalent calls inferred from this helper
	for _, tween in p.Tweens do
		tween:Cancel()
	end

	table.clear(p.Tweens)
end

local function removeFromList(list, p): boolean -- 2 equivalent calls inferred from this helper
	local index = table.find(list, p)

	if not index then
		return false
	end

	table.remove(list, index)
	return true
end

function Giftbox:_addCleanup(p)
	table.insert(self._cleanups, p)
end

function Giftbox:_clearItems()
	for _, renderedItem in self._renderedItems do
		renderedItem:Destroy()
	end

	table.clear(self._renderedItems)
end

function Giftbox:_setContainerTransparency(transparency: number, p)
	self._transparency = transparency

	for _, renderedItem in self._renderedItems do
		renderedItem:SetTransparency(transparency, p)
	end
end

function Giftbox:_playContainerTween(flag: boolean)
	local container = self.Container

	if not container then
		return
	end

	self._visibilityTweenToken += 1
	local visibilityTweenToken = self._visibilityTweenToken

	if self._containerTween then
		self._containerTween:Cancel()
		self._containerTween = nil
	end

	container.Visible = true

	self:_setContainerTransparency(flag and 0 or 1, tweenInfo)

	local tween = TweenService:Create(container, tweenInfo, {
		Position = UDim2.new(1, -10, 1, flag and 8 or 40),
		BackgroundTransparency = flag and 0.2 or 1
	})

	self._containerTween = tween
	tween:Play()

	task.delay(tweenInfo.Time, function()
		if self._visibilityTweenToken ~= visibilityTweenToken or self.Container ~= container then
			return
		end

		if not flag then
			container.Visible = false
		end
	end)
end

function Giftbox:_applyContainerState(visible: boolean)
	local container = self.Container

	if not container then
		return
	end

	self._visibilityTweenToken += 1

	if self._containerTween then
		self._containerTween:Cancel()
		self._containerTween = nil
	end

	container.Visible = visible
	container.Position = UDim2.new(1, -10, 1, visible and 8 or 40)
	container.BackgroundTransparency = visible and 0.2 or 1
	self:_setContainerTransparency(visible and 0 or 1, nil)
end

function Giftbox:_setItems(gifts, seasons)
	if gifts then
		self.Gifts = gifts
	end

	if seasons then
		self.Seasons = seasons
	end

	self:_refreshItems()
end

function Giftbox:_refreshItems()
	local container = self.Container

	if not (container and self.Template) then
		return
	end

	local v = merge(self.Gifts, self.Seasons)
	local count = #v

	GiftboxStore.setShowButton(count > 0)

	if count < 1 and self.Visible then
		self:Close()
	end

	self:_clearItems()

	for _, v2 in ipairs(v) do
		local template = self:CreateTemplate({
			Cover = v2.Cover,
			Sender = v2.Sender,
			Reward = v2.Reward,
			Rewards = v2.Rewards or {},
			RewardIcon = v2.RewardIcon,
			Clicked = function(): boolean
				if not v2.Clicked or v2.Clicked() then
					task.delay(0.4, function()
						if removeFromList(self.Seasons, v2) then -- inferred equivalent call
							self:_refreshItems()
						elseif removeFromList(self.Gifts, v2) then -- inferred equivalent call
							self:_refreshItems()
						end
					end)

					return true
				end

				return false
			end
		})

		template.Root.Parent = container
		template:SetTransparency(self._transparency, nil)
		table.insert(self._renderedItems, template)
	end
end

function Giftbox:Initialize(data)
	local container = self.Container
	self:Destroy()
	self.Container = container

	self.Gifts = {}
	self.Seasons = {}
	self.Visible = false
	self._cleanups = {}
	self._renderedItems = {}
	self._transparency = 1
	self._visibilityTweenToken = 0

	local template = container:FindFirstChild("Template")
	assert(template, "Giftbox container is missing Template")
	template.Parent = nil

	self.Template = template
	self:_applyContainerState(false)
	GiftboxStore.setShowButton(false)

	if data and (data.Gifts or data.Seasons) then
		self:_setItems(data.Gifts or {}, data.Seasons or {})
	end

	if data and data.Open then
		self:Open()
	end

	if not data or data.ListenForUpdates ~= false then
		self:_addCleanup(channel:On("Update", function()
			self:LoadGiftbox()
		end))
	end

	if not data or data.Load ~= false then
		task.spawn(function()
			self:LoadGiftbox()
			self:LoadSeasons()
		end)
	end
end

function Giftbox:CreateTemplate(data)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 100)
	frame.Position = UDim2.fromScale(0, 0)
	frame.Visible = false

	local clone = self.Template:Clone()
	local button = clone.Frame.Button
	local bindableEvent = Instance.new("BindableEvent")
	local uiScale = Instance.new("UIScale")

	local template = {
		Root = frame,
		UI = clone,
		Button = button,
		Event = bindableEvent,
		Tweens = {},
		FadeOut = false
	}
	local v = false
	local v2 = nil

	for _, v3 in data.Rewards or {} do
		if v3.type == "tag" then
			local tag = v3.tag:lower()

			v2 = RichText({
				Size = clone.Value.Size,
				Position = clone.Value.Position,
				AnchorPoint = clone.Value.AnchorPoint,
				Animated = false,
				Text = string.format("<%s>%s</%s>", tag, data.Reward, tag)
			})
			v = true
			break
		end
	end

	local confetti = Confetti({
		Event = bindableEvent,
		AlwaysOnTop = true,
		Emitters = {
			{
				Amount = 40,
				Direction = Vector2.new(-0.9, 0),
				Lifetime = 1,
				Force = 20,
				Radius = 5
			}
		}
	})

	confetti.Parent = frame

	clone.Size = UDim2.fromScale(1, 1)
	clone.Position = UDim2.fromScale(0, 0)
	clone.Image = string.format("rbxassetid://%d", data.Cover or 0)
	clone.BackgroundTransparency = 1
	clone.Parent = frame

	clone.Reward.Icon.Image = string.format("rbxassetid://%d", data.RewardIcon or 0)
	clone.Season.Text = data.Sender or ""
	clone.Season.Visible = data.Sender ~= nil
	clone.Value.Text = v and "" or data.Reward or ""

	if v2 then
		v2.Parent = clone
	end

	uiScale.Parent = button

	function template:SetTransparency(p: number, tweenInfo4)
		local v3 = self.FadeOut and 1 or p
		local v4 = v3 < 1

		if v4 then
			self.Root.Visible = true
		end

		cancelTweens(self) -- inferred equivalent call
		playTween(self, clone, tweenInfo4, { ImageTransparency = v3 }) -- inferred equivalent call

		playTween(self, clone.UIStroke, tweenInfo4, { Transparency = v3 }) -- inferred equivalent call

		playTween(self, clone.Reward.Glow, tweenInfo4, { ImageTransparency = v3 }) -- inferred equivalent call

		playTween(self, clone.Reward.Icon, tweenInfo4, { ImageTransparency = v3 }) -- inferred equivalent call

		playTween(self, clone.Season, tweenInfo4, { TextTransparency = v3 }) -- inferred equivalent call

		playTween(self, clone.Season.UIStroke, tweenInfo4, { Transparency = v3 }) -- inferred equivalent call

		playTween(self, clone.Value, tweenInfo4, { TextTransparency = v3 }) -- inferred equivalent call

		playTween(self, clone.Value.UIStroke, tweenInfo4, { Transparency = v3 }) -- inferred equivalent call

		playTween(self, button, tweenInfo4, { ImageTransparency = v3 }) -- inferred equivalent call

		playTween(self, button.Value, tweenInfo4, { TextTransparency = v3 }) -- inferred equivalent call

		playTween(self, button.Value.UIStroke, tweenInfo4, { Transparency = v3 }) -- inferred equivalent call

		if v4 or not tweenInfo4 then
			if not v4 then
				self.Root.Visible = false
			end
		else
			task.delay(tweenInfo4.Time, function()
				if self.Root.Parent and not self.FadeOut then
					self.Root.Visible = false
				end
			end)
		end
	end

	function template:SetHover(flag: boolean)
		playTween(self, button, tweenInfo2, { -- inferred equivalent call
			ImageColor3 = color:Lerp(Color3.new(0, 0, 0), flag and 0.5 or 0)
		})

		playTween(self, uiScale, tweenInfo3, { -- inferred equivalent call
			Scale = flag and 1.1 or 1
		})
	end

	function template:Fade(flag: boolean)
		self.FadeOut = true
		self.Root.Visible = true
		cancelTweens(self) -- inferred equivalent call
		playTween(self, clone, tweenInfo, { -- inferred equivalent call
			Position = UDim2.fromScale(flag and 1 or 0, 0),
			ImageTransparency = 1
		})

		playTween(self, clone.UIStroke, tweenInfo, { Transparency = 1 }) -- inferred equivalent call

		playTween(self, clone.Reward.Glow, tweenInfo, { ImageTransparency = 1 }) -- inferred equivalent call

		playTween(self, clone.Reward.Icon, tweenInfo, { ImageTransparency = 1 }) -- inferred equivalent call

		playTween(self, clone.Season, tweenInfo, { TextTransparency = 1 }) -- inferred equivalent call

		playTween(self, clone.Season.UIStroke, tweenInfo, { Transparency = 1 }) -- inferred equivalent call

		playTween(self, clone.Value, tweenInfo, { TextTransparency = 1 }) -- inferred equivalent call

		playTween(self, clone.Value.UIStroke, tweenInfo, { Transparency = 1 }) -- inferred equivalent call

		playTween(self, button, tweenInfo, { ImageTransparency = 1 }) -- inferred equivalent call

		playTween(self, button.Value, tweenInfo, { TextTransparency = 1 }) -- inferred equivalent call

		playTween(self, button.Value.UIStroke, tweenInfo, { Transparency = 1 }) -- inferred equivalent call

		task.delay(tweenInfo.Time, function()
			if self.Root.Parent then
				self.Root.Visible = false
			end
		end)
	end

	local function cleanupItem() -- 2 equivalent calls inferred from this helper
		if template.Destroyed then
			return
		end

		template.Destroyed = true
		cancelTweens(template) -- inferred equivalent call
		bindableEvent:Destroy()
	end

	function template:Destroy()
		local v3 = not self.Destroyed
		cleanupItem() -- inferred equivalent call

		if v3 then
			frame:Destroy()
		end
	end

	button.Activated:Connect(function()
		Sound("Click"):Play()

		if not data.Clicked or data.Clicked() then
			Sound("Obtain"):Play()
			bindableEvent:Fire()
			template:Fade(self._transparency < 1)
		end
	end)

	button.MouseEnter:Connect(function()
		template:SetHover(true)
	end)

	button.MouseLeave:Connect(function()
		template:SetHover(false)
	end)

	frame.Destroying:Once(function()
		cleanupItem() -- inferred equivalent call
	end)

	template:SetHover(false)
	return template
end

function Giftbox:Toggle()
	if self.Visible then
		self:Close()
	else
		self:Open()
	end
end

function Giftbox:Open()
	self.Visible = true
	self:_playContainerTween(true)
	self.Opened:Fire()
end

function Giftbox:Close()
	self.Visible = false
	self:_playContainerTween(false)
	self.Closed:Fire()
end

function Giftbox:LoadGiftbox()
	if not self.Container then
		return
	end

	local v = channel:InvokeServer("Request") or {}
	local v2 = {}

	for _, v3 in pairs(v) do
		table.insert(v2, {
			Cover = v3.cover,
			Sender = v3.sender,
			Reward = v3.name,
			Rewards = v3.rewards,
			RewardIcon = v3.icon,
			Clicked = function()
				local success, result = pcall(function()
					local v4, v5 = channel:InvokeServer("Claim", v3.id)

					if not v4 then
						return error(v5, 2)
					end

					Notification.Create({
						Text = string.format("You have claimed %q!", v3.name)
					})

					return v5
				end)

				if success then
					return success
				end

				Notification.Create({
					Text = result or "An error occurred while attempting to claim reward",
					Color = Color3.fromRGB(236, 0, 0)
				})

				return false
			end
		})
	end

	if self.Container then
		self:_setItems(v2, nil)
	end
end

function Giftbox:LoadSeasons()
	if not self.Container then
		return
	end

	local seasons = Seasons.Seasons
	local v = channel2:InvokeServer("GetUnclaimed") or {}
	local v2 = {}

	for _, v3 in pairs(v) do
		local season = seasons[v3.season]

		if not season or season.hidePostSeasonUnclaimedRewards and Seasons.InactiveSeasons[v3.season] then
			continue
		end

		local tier = season.tiers[v3.tier]

		if tier then
			table.insert(v2, {
				Cover = season.cover,
				Season = season.name,
				Reward = tier.name,
				RewardIcon = tier.icon,
				Clicked = function()
					local success, result = pcall(function()
						local v4, v5 = channel2:InvokeServer("Claim", v3.season, v3.tier)

						if v4 then
							return v5
						end

						return error(v5, 2)
					end)

					if success then
						return success
					end

					Notification.Create({
						Text = result or "An error occurred while attempting to claim reward",
						Color = Color3.fromRGB(236, 0, 0)
					})

					return false
				end
			})
		end
	end

	if self.Container then
		self:_setItems(nil, v2)
	end
end

function Giftbox:Destroy()
	if self._containerTween then
		self._containerTween:Cancel()
		self._containerTween = nil
	end

	if self._cleanups then
		for _, cleanup in self._cleanups do
			disconnect(cleanup) -- inferred equivalent call
		end

		table.clear(self._cleanups)
	end

	if self._renderedItems then
		self:_clearItems()
	end

	if self.Template then
		self.Template:Destroy()
		self.Template = nil
	end

	self.Container = nil
	self.Visible = false
	self.Gifts = {}
	self.Seasons = {}
	self._transparency = 1
	self._visibilityTweenToken = (self._visibilityTweenToken or 0) + 1
	GiftboxStore.setShowButton(false)
end

return Giftbox