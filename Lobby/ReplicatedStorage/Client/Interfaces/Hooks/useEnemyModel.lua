local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EnemiesModel = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.EnemiesModel)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)

local isRunning = RunService:IsRunning()
local ENEMIES_PACKAGE_ID = SharedGameConstants.ENEMIES_PACKAGE_ID
local LEGACY_ENEMIES_PACKAGE_ID = SharedGameConstants.LEGACY_ENEMIES_PACKAGE_ID

local channel = Network.Channel("Streaming")

local useEffect = React.useEffect
local useState = React.useState

local function requestEnemyModel(childName: string, flag: boolean?)
	if isRunning then
		return EnemiesModel(childName, flag)
	end

	local ENEMY_PACKAGE = ReplicatedStorage:FindFirstChild("ENEMY_PACKAGE")
	local LEGACY_ENEMY_PACKAGE = ReplicatedStorage:FindFirstChild("LEGACY_ENEMY_PACKAGE")

	if not (ENEMY_PACKAGE or flag) then
		ENEMY_PACKAGE = InsertService:LoadAsset(ENEMIES_PACKAGE_ID):GetChildren()[1]
		ENEMY_PACKAGE.Name = "ENEMY_PACKAGE"
		ENEMY_PACKAGE.Parent = ReplicatedStorage
	end

	if not LEGACY_ENEMY_PACKAGE and flag then
		LEGACY_ENEMY_PACKAGE = InsertService:LoadAsset(LEGACY_ENEMIES_PACKAGE_ID):GetChildren()[1]
		LEGACY_ENEMY_PACKAGE.Name = "LEGACY_ENEMY_PACKAGE"
		LEGACY_ENEMY_PACKAGE.Parent = ReplicatedStorage
	end

	local v

	if flag then
		v = LEGACY_ENEMY_PACKAGE:FindFirstChild(childName)
	else
		v = ENEMY_PACKAGE:FindFirstChild(childName)
	end

	if v then
		return v:FindFirstChild("Model")
	end

	return nil
end

local function useEnemyModel(p: string?, flag: boolean?)
	local state, setState = useState(nil)

	useEffect(function()
		if not p then
			setState(nil)
			return
		end

		local flag2 = false
		local v = flag == true
		setState(nil)

		if isRunning then
			channel:FireServer("SelectEnemy", p, v)
		end

		task.spawn(function()
			local success, result = pcall(requestEnemyModel, p, v)

			if flag2 then
				return
			end

			if success then
				setState(result)
				return
			end

			warn(`Failed to load enemy model for {p}: {result}`)
			setState(nil)
		end)

		return function()
			flag2 = true

			if isRunning then
				channel:FireServer("RemoveEnemies", v, { p })
			end
		end
	end, { p, flag })

	return state
end

return useEnemyModel