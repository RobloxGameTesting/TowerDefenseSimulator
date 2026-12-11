local ultimatelist = script:FindFirstAncestor("ultimate-list")

local DataSourceMethods = require(ultimatelist.DataSources.DataSourceMethods)
require(ultimatelist.DataSources)
require(ultimatelist.Dimensions)
local DimensionsMethods = require(ultimatelist.Dimensions.DimensionsMethods)
local binarySearchIndexRangeInView = require(script.binarySearchIndexRangeInView)
local createDebugLogger = require(ultimatelist.Util.createDebugLogger)
local exhaustiveMatch = require(ultimatelist.Util.exhaustiveMatch)

local debugLogger = createDebugLogger("createVirtualizedListController")

local function createVirtualizedListController(dataSource, lastDimensions, p: string)
	local v = {
		range = 0,
		canvasSize = 0,
		windowSize = 0,
		lastDimensions = 0,
		scrollSizeAxis = 0,
		cachedLastResult = 0,
		dataSource = 0
	}
	v.range = Vector3.new()
	v.canvasSize = UDim2.new()
	v.windowSize = Vector2.new()
	v.lastDimensions = lastDimensions

	v.cachedLastResult = {}
	v.dataSource = dataSource

	local v2 = 0

	local v3 = 0
	local windowSize = Vector2.new()

	local function getIndexRangeInViewForSize(p2: number) -- 2 equivalent calls inferred from this helper
		return (Vector3.new(v2 // p2 + 1, (v2 + v3) // p2 + 1))
	end

	local function getIndexRangeInViewForUDim2(udim: UDim2)
		local amountPerNonDominantInGrid = DimensionsMethods.getAmountPerNonDominantInGrid(udim, windowSize, p)
		local v4

		if p == "x" then
			v4 = udim.X.Offset
		elseif p == "y" then
			v4 = udim.Y.Offset
		else
			v4 = exhaustiveMatch(p)
		end

		local v5 = 1 + v2 // v4 * amountPerNonDominantInGrid
		local v6 = (1 + (v2 + v3) // v4) * amountPerNonDominantInGrid

		debugLogger(
			"getIndexRangeInView: amountPerNonDominant = %d, scrollAxis = %d, dominantSize = %d. Going from %d to %d",
			amountPerNonDominantInGrid,
			v2,
			v4,
			v5,
			v6
		)

		return (Vector3.new(v5, v6))
	end

	local function getIndexRangeInView()
		if lastDimensions.type == "consistentUDim2" then
			return getIndexRangeInViewForUDim2(lastDimensions.udim2)
		end

		if lastDimensions.type == "consistentSize" then
			return getIndexRangeInViewForSize(lastDimensions.size) -- inferred equivalent call
		end

		if lastDimensions.type == "getter" then
			return binarySearchIndexRangeInView(dataSource, lastDimensions.callback, v2, v3, p)
		end

		if lastDimensions.type ~= "spaced" then
			return exhaustiveMatch(lastDimensions.type)
		end

		if lastDimensions.inner.type == "consistentSize" then
			return getIndexRangeInViewForSize(lastDimensions.inner.size + lastDimensions.spacing) -- inferred equivalent call
		end

		if lastDimensions.inner.type == "consistentUDim2" then
			return getIndexRangeInViewForUDim2(lastDimensions.inner.udim2 + UDim2.fromOffset(
				p ~= "x" and 0 or lastDimensions.spacing,
				p ~= "y" and 0 or lastDimensions.spacing
			))
		end

		if lastDimensions.inner.type ~= "spaced" and lastDimensions.inner.type ~= "getter" then
			return exhaustiveMatch(lastDimensions.inner.type)
		end

		error("Unsupported spaced dimensions")
	end

	local v4 = {}

	local function callUpdateCallbacks() -- 2 equivalent calls inferred from this helper
		for k in v4 do
			k()
		end
	end

	local function update()
		if v.offsetBoundaries ~= nil and v.offsetBoundaries.X <= v2 then
			local y = v.offsetBoundaries.Y

			if
				v3 + v2 <= y
				and v.windowSize == windowSize
				and v.dataSource == dataSource
				and v.lastDimensions == lastDimensions
			then
				return
			end
		end

		local indexRangeInView = getIndexRangeInView()
		local cachedLastResult = DataSourceMethods.getByRange(dataSource, indexRangeInView)

		if #cachedLastResult == 0 then
			debugLogger("View changed, but no items in list")

			v = {
				range = indexRangeInView,
				canvasSize = UDim2.new(),
				windowSize = windowSize,
				lastDimensions = lastDimensions,
				cachedLastResult = {},
				offsetBoundaries = Vector3.new(v2, v3 + v2),
				dataSource = dataSource
			}
			callUpdateCallbacks() -- inferred equivalent call
		else
			local udimRect = DimensionsMethods.getUDimRect(
				lastDimensions,
				cachedLastResult[1],
				indexRangeInView.X,
				windowSize,
				p
			)

			local udimRect2 = DimensionsMethods.getUDimRect(
				lastDimensions,
				cachedLastResult[#cachedLastResult],
				indexRangeInView.Y,
				windowSize,
				p
			)

			debugLogger(
				"View changed: %d..%d (scroll axis: %d, window axis: %d, offset boundaries: %* - %*)",
				indexRangeInView.X,
				indexRangeInView.Y,
				v2,
				v3,
				v.offsetBoundaries and v.offsetBoundaries.X,
				v.offsetBoundaries and v.offsetBoundaries.Y
			)

			local v5 = {
				range = indexRangeInView,
				canvasSize = DimensionsMethods.getCanvasSize(lastDimensions, dataSource, windowSize, p),
				windowSize = windowSize,
				lastDimensions = lastDimensions,
				cachedLastResult = cachedLastResult,
				offsetBoundaries = 0,
				dataSource = 0
			}
			local v6

			if p == "x" then
				v6 = udimRect.position.X.Offset
			elseif p == "y" then
				v6 = udimRect.position.Y.Offset
			else
				v6 = exhaustiveMatch(p)
			end

			local v7

			if p == "x" then
				v7 = udimRect2.position.X.Offset + udimRect2.size.X.Offset
			elseif p == "y" then
				v7 = udimRect2.position.Y.Offset + udimRect2.size.Y.Offset
			else
				v7 = exhaustiveMatch(p)
			end

			v5.offsetBoundaries = Vector3.new(v6, v7)

			v5.dataSource = dataSource
			v = v5
			callUpdateCallbacks() -- inferred equivalent call
		end
	end

	local function setScrollAxis(p2: number)
		v2 = p2
		update()
	end

	local function setDataSource(p2)
		assert(dataSource.type == p2.type, "Data source type changed, you must keep it the same")

		if DataSourceMethods.equals(dataSource, p2) then
			return
		end

		dataSource = p2
		update()
	end

	local function setDimensions(p2)
		if DimensionsMethods.equals(lastDimensions, p2) then
			return
		end

		lastDimensions = p2
		update()
	end

	local function setWindowSize(vector2: Vector2)
		if windowSize == vector2 then
			return
		end

		windowSize = vector2
		v3 = DimensionsMethods.getDominantAxis(vector2, p)

		update()
	end

	local function getWindowSize()
		return windowSize
	end

	local function get()
		return v.cachedLastResult
	end

	local function getCanvasSize()
		return v.canvasSize
	end

	local function getRange()
		return v.range
	end

	local v5

	if dataSource.type == "mutableSource" then
		v5 = dataSource.methods.bindToChanged(update)
	else
		v5 = nil
	end

	return {
		setScrollAxis = setScrollAxis,
		setDataSource = setDataSource,
		setDimensions = setDimensions,
		setWindowSize = setWindowSize,
		getWindowSize = getWindowSize,
		get = get,
		getCanvasSize = getCanvasSize,
		getRange = getRange,
		bindToUpdate = function(callback)
			v4[callback] = true
			return function()
				v4[callback] = nil
			end
		end,
		destroy = function()
			if v5 ~= nil then
				v5()
			end
		end
	}
end

return createVirtualizedListController