local JsonPatch = require(script.Parent.JsonPatch)
require(script.Parent.Types)
local Promise = require(script.Parent.Promise)
local dataStoreRetry = require(script.Parent.dataStoreRetry)

local dataStoreGetOptions = Instance.new("DataStoreGetOptions")
dataStoreGetOptions.UseCache = false

return {
	readTx = function(p)
		local txInfo = p.txInfo

		local txId = txInfo.txId

		if txId == nil then
			return Promise.resolve(txInfo.committedData)
		end

		return dataStoreRetry(function()
			return p.store:GetAsync(txId, dataStoreGetOptions)
		end):andThen(function(p2)
			if p2 ~= nil then
				return txInfo.committedData
			end

			if txInfo.txPatch == nil then
				return Promise.reject(`Transaction '{txId}' is committed but has no patch`)
			end

			return JsonPatch.applyPatch(txInfo.committedData, txInfo.txPatch)
		end)
	end
}