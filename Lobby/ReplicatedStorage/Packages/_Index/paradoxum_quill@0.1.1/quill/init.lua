local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local Types = require(script.Types)
local Config = require(script.Config)
local Commands = require(script.Commands)
local Dependencies = require(script.Dependencies)
local Graph = require(script.Graph)
local AssetUtils = require(script.AssetUtils)
local TemplateString = require(script.TemplateString)
local LookBones = require(script.Runtime.LookBones)

local v = nil
local v2 = nil

local v3 = {}
local v4 = false
local flag = false
local config = nil
local maid = nil
local atoms = nil
local npcModule = nil

local function getAtoms() -- 3 equivalent calls inferred from this helper
	if not atoms then
		local Atoms = require(script.Atoms)
		atoms = Atoms
	end

	return atoms
end

local function getNPCModule() -- 1 equivalent call inferred from this helper
	if not npcModule then
		local NPC = require(script.Runtime.NPC)
		npcModule = NPC
	end

	return npcModule
end

local function getTrove() -- 1 equivalent call inferred from this helper
	return Dependencies.get("Trove")
end

local Quill = {}

Quill.atoms = setmetatable({}, {
	__index = function(_, p)
		return getAtoms()[p] -- inferred equivalent call
	end,
	__newindex = function(_, p, p2)
		local atoms = getAtoms() -- inferred equivalent call
		atoms[p] = p2
	end
})
Quill.Config = Config
Quill.Graph = Graph
Quill.AssetUtils = AssetUtils
Quill.Commands = Commands
Quill.LookBones = LookBones
Quill.TemplateString = TemplateString
Quill.Dependencies = Dependencies
Quill.Types = Types

function Quill._getConfig()
	return config
end

local function init(p)
	if p then
		Dependencies.init(p.dependencies)
	end

	config = p

	if not RunService:IsClient() then
		v4 = true
		return
	end

	if v2 == nil then
		local DialogTextRevealUtil = require(script.UI.DialogTextRevealUtil)
		v2 = DialogTextRevealUtil
	end

	local v5 = v2

	local sounds = p and p.sounds

	if sounds and sounds.playBlip then
		v5.setPlayBlip(sounds.playBlip)
	elseif sounds and typeof(sounds.dialogBlip) == "string" then
		local dialogBlip = sounds.dialogBlip
		v5.setPlayBlip(function(value: string, _: string?)
			if value:match("^%s+$") then
				return
			end

			local sound = Instance.new("Sound")
			sound.SoundId = dialogBlip
			sound.Volume = 0.35
			sound.PlaybackSpeed = 1 + (math.random() - 0.5) * 0.1
			sound.Parent = SoundService
			sound:Play()
			Debris:AddItem(sound, 1.5)
		end)
	else
		v5.setPlayBlip(nil)
	end

	v4 = true
end

Quill.init = init
Quill.configure = init

function Quill.registerNPC(p)
	if v3[p.id] then
		warn(`[Quill] NPC "{p.id}" already registered, skipping`)
		return
	end

	if p.lookBones then
		LookBones.register(p.id, p.lookBones)
	end

	local id = p.id
	v3[id] = getNPCModule().new(p) -- inferred equivalent call
end

function Quill.registerCommand(p: string, callback)
	Commands.register(p, callback)
end

function Quill.start()
	if not RunService:IsClient() then
		warn("[Quill] Quill.start() should only be called on the client")
		return
	end

	if flag then
		warn("[Quill] Already started")
		return
	end

	if not v4 then
		warn("[Quill] Quill.init() was not called before start(). Using defaults.")
	end

	flag = true
	maid = getTrove().new() -- inferred equivalent call

	local localPlayer = Players.LocalPlayer

	if not localPlayer then
		warn("[Quill] No LocalPlayer found, cannot mount UI")
		return
	end

	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")

	if not playerGui then
		warn("[Quill] No PlayerGui found, cannot mount UI")
		return
	end

	local react = Dependencies.get("React")
	local reactRoblox = Dependencies.get("ReactRoblox")
	local quillDialog = Instance.new("ScreenGui")
	quillDialog.Name = "QuillDialog"
	quillDialog.ResetOnSpawn = false
	quillDialog.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	quillDialog.IgnoreGuiInset = true
	quillDialog.DisplayOrder = 300
	quillDialog.Parent = playerGui

	local root = reactRoblox.createRoot(quillDialog)

	if v == nil then
		local DialogApp = require(script.UI.DialogApp)
		v = DialogApp
	end

	local v5 = v

	root:render((react.createElement(react.StrictMode, nil, { DialogApp = react.createElement(v5) })))

	maid:Add(function()
		root:unmount()
		quillDialog:Destroy()
	end)
end

function Quill.getNPC(p: string)
	return v3[p]
end

function Quill.destroy()
	flag = false

	if maid then
		maid:Destroy()
		maid = nil
	end

	for _, v5 in v3 do
		v5:destroy()
	end

	table.clear(v3)

	if atoms then
		local atoms2 = getAtoms() -- inferred equivalent call
		atoms2.currentNpcId(nil)
		atoms2.inDialogMode(false)
	end

	if v2 then
		v2.setPlayBlip(nil)
	end

	config = nil
	v4 = false
end

return Quill