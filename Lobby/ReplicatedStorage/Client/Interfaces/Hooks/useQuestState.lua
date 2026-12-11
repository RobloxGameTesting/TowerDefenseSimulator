local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local QuestStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.QuestStore)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState

local isRunning = RunService:IsRunning()

local v = {
	StartMission = "The mission could not be started. Please try again.",
	TrackQuest = "The quest could not be updated. Please try again.",
	CancelQuest = "The mission could not be canceled. Please try again.",
	ClaimQuest = "The quest reward could not be claimed. Please try again.",
	PurchaseMission = "The mission could not be purchased. Check its requirements and your coins."
}

local function useQuestState(flag: boolean?, flag2: boolean?)
	local v2 = ReactCharm.useSignalState(QuestStore.getState)
	local state, setState = useState(nil)
	local state2, setState2 = useState(nil)
	local v3 = useRef(nil)

	local v4 = useMemo(function()
		return NewNetwork.Channel("Quests")
	end, {})

	local clearError = useCallback(function()
		setState2(nil)
		QuestStore.setQuestError(nil)
	end, {})

	local v5 = useCallback(function(current: string): boolean
		if v3.current ~= nil then
			return false
		end

		v3.current = current
		setState(current)
		clearError()
		return true
	end, { clearError })

	local v6 = useCallback(function()
		v3.current = nil
		setState(nil)
	end, {})

	local v7 = useCallback(function()
		local success, result = pcall(function()
			return v4:invokeServer("RequestState")
		end)

		if success and typeof(result) == "table" then
			QuestStore.setQuestState(result)
			return result
		end

		local v7 = success and "Quest data was unavailable. Please try again." or `Quest data request failed: {result}`
		QuestStore.setQuestError(v7)
		warn(v7)
		return nil
	end, { v4 })

	local requestState = useCallback(function()
		if flag and isRunning and v5("RequestState") then
			local v8 = v7()
			v6()
			return v8
		end

		return nil
	end, { flag, v5, v7, v6 })

	local v8 = useCallback(function(p: string, ...)
		if not (flag and isRunning and v5(p)) then
			return false
		end

		local v8 = { ... }
		local success, result, v9 = pcall(function()
			return v4:invokeServer(p, table.unpack(v8))
		end)
		local v10 = success and result == true

		if v10 then
			v7()
		else
			local v11

			if success and typeof(v9) == "string" and v9 ~= "" then
				v11 = v9
			else
				v11 = v[p] or `The quest action "{p}" could not be completed.`
			end

			setState2(v11)
			local v12

			if success and v9 ~= nil then
				v12 = tostring(v9)
			else
				v12 = tostring(result)
			end

			warn(`Quest request "{p}" failed: {v12}`)
		end

		v6()
		return v10
	end, { flag, v4, v5, v7, v6 })

	local v9 = useMemo(function()
		return {
			RequestState = requestState,
			ClearError = clearError,
			StartMission = function(p: string)
				return v8("StartMission", p)
			end,
			TrackQuest = function(p: string?)
				return v8("TrackQuest", p)
			end,
			CancelQuest = function(p: string)
				return v8("CancelQuest", p)
			end,
			ClaimQuest = function(p: string)
				return v8("ClaimQuest", p)
			end,
			PurchaseMission = function(p: string)
				return v8("PurchaseMission", p)
			end
		}
	end, { requestState, clearError, v8 })

	useEffect(function()
		if flag and isRunning then
			local v10 = v4:onEvent("QuestStateUpdated", function(p)
				QuestStore.setQuestState(p)
				setState2(nil)
			end)

			return function()
				if v10 then
					v10()
				end
			end
		end
	end, { flag, v4 })

	useEffect(function()
		if flag and flag2 ~= false then
			requestState()
		end
	end, { flag, flag2, requestState })

	return {
		State = v2.State,
		Loaded = v2.Loaded,
		Error = state2 or v2.Error,
		PendingAction = state
	}, v9
end

return useQuestState