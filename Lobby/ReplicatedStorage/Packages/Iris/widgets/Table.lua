require(script.Parent.Parent.Types)

return function(data, data2)
	local v = {}

	table.insert(data._postCycleCallbacks, function()
		for _, v2 in v do
			v2.RowColumnIndex = 0
		end
	end)

	local function convertToValue(text: string) -- 1 equivalent call inferred from this helper
		if text == "true" then
			return true
		elseif text == "false" then
			return false
		end

		if tonumber(text) then
			return (tonumber(text))
		end

		return if text:gsub("%s", "") ~= "" then text else nil
	end

	local function convertFromValue(p) -- 4 equivalent calls inferred from this helper
		if p == nil then
			return ""
		end

		return (tostring(p))
	end

	local function createTableEntry(state, path: string)
		local textButton = Instance.new("TextButton")
		textButton.Text = ""
		textButton.Name = path
		textButton.Size = UDim2.new(1, 0, 0, 0)
		textButton.AutomaticSize = Enum.AutomaticSize.Y
		textButton.BackgroundTransparency = 1
		textButton.BorderSizePixel = 0
		textButton.BackgroundColor3 = data._config.FrameBgColor
		textButton.BackgroundTransparency = data._config.FrameBgTransparency
		textButton.ZIndex = state.ZIndex + 1
		textButton:SetAttribute("Table", true)

		local arrow = Instance.new("ImageLabel")
		arrow.Name = "Arrow"
		arrow.Size = UDim2.fromOffset(data._config.TextSize, (math.ceil(data._config.TextSize * 0.8)))
		arrow.AutomaticSize = Enum.AutomaticSize.Y
		arrow.BackgroundTransparency = 1
		arrow.BorderSizePixel = 0
		arrow.Position = UDim2.fromScale(0, 0.5)
		arrow.AnchorPoint = Vector2.new(0, 0.5)
		arrow.ImageColor3 = data._config.TextColor
		arrow.ImageTransparency = data._config.TextTransparency
		arrow.ScaleType = Enum.ScaleType.Fit
		arrow.ZIndex = state.ZIndex
		arrow.LayoutOrder = 0
		arrow.Parent = textButton

		local key = Instance.new("TextLabel")
		key.Name = "Key"
		key.Size = UDim2.new(1, -data._config.TextSize, 0, 0)
		key.Position = UDim2.new(0, data._config.TextSize, 0, 0)
		key.AutomaticSize = Enum.AutomaticSize.Y
		key.BackgroundTransparency = 1
		key.BorderSizePixel = 0
		key.ZIndex = state.ZIndex + 2
		key.LayoutOrder = 1
		key.ClipsDescendants = true
		key.Parent = textButton

		local uiPadding = Instance.new("UIPadding")
		uiPadding.Parent = textButton

		data2.UISizeConstraint(arrow, Vector2.new(1, 0))
		data2.UISizeConstraint(key, Vector2.new(1, 0))

		data2.UIStroke(textButton, 1, data._config.TableBorderStrongColor, data._config.TableBorderStrongTransparency)

		data2.applyTextStyle(key)

		data2.applyFrameStyle(key)
		data2.applyFrameStyle(arrow)

		textButton.Parent = state.Instance

		return textButton, key, arrow
	end

	local function createInputEntry(state, path: string)
		local frame = Instance.new("Frame")
		frame.Name = path
		frame.Size = UDim2.new(1, 0, 0, 0)
		frame.AutomaticSize = Enum.AutomaticSize.Y
		frame.BackgroundColor3 = data._config.FrameBgColor
		frame.BackgroundTransparency = data._config.FrameBgTransparency
		frame.BorderSizePixel = 0
		frame.ZIndex = state.ZIndex + 1

		local key = Instance.new("TextLabel")
		key.Name = "Key"
		key.Size = UDim2.new(0.5, 0, 0, 0)
		key.AutomaticSize = Enum.AutomaticSize.Y
		key.BackgroundTransparency = 1
		key.BorderSizePixel = 0
		key.ZIndex = state.ZIndex + 2
		key.LayoutOrder = 2
		key.ClipsDescendants = true
		key.Parent = frame

		local value = Instance.new("TextBox")
		value.Name = "Value"
		value.Size = UDim2.new(0.5, 0, 0, 0)
		value.AutomaticSize = Enum.AutomaticSize.Y
		value.BackgroundColor3 = data._config.FrameBgColor
		value.BackgroundTransparency = 1
		value.BorderSizePixel = 0
		value.ZIndex = state.ZIndex + 2
		value.LayoutOrder = 2
		value.ClipsDescendants = true
		value.Parent = frame

		local seperator = Instance.new("Frame")
		seperator.Name = "Seperator"
		seperator.Size = UDim2.new(0, 1, 2, 0)
		seperator.Position = UDim2.new(1, 1, 0.5, 0)
		seperator.AnchorPoint = Vector2.new(0, 0.5)
		seperator.BackgroundColor3 = data._config.SeparatorColor
		seperator.BackgroundTransparency = data._config.SeparatorTransparency
		seperator.BorderSizePixel = 0
		seperator.ZIndex = state.ZIndex + 2
		seperator.LayoutOrder = 1
		seperator.Parent = key

		local uiPadding = Instance.new("UIPadding")
		uiPadding.Parent = frame

		data2.UIListLayout(frame, Enum.FillDirection.Horizontal, UDim.new(0, 0))
		data2.UIStroke(frame, 1, data._config.TableBorderStrongColor, data._config.TableBorderStrongTransparency)

		data2.applyTextStyle(key)
		data2.applyTextStyle(value)

		data2.applyFrameStyle(key)
		data2.applyFrameStyle(value)

		data2.UISizeConstraint(key, Vector2.new(1, 0))
		data2.UISizeConstraint(value, Vector2.new(1, 0))

		frame.Parent = state.Instance

		return frame, key, value
	end

	local function getTableDescendants(items, parent)
		local v2 = {}
		local tableDescendants = {}

		for k, item in pairs(items) do
			table.insert(v2, { key = k, value = item })
		end

		table.sort(v2, function(a, b): boolean
			return a.key < b.key
		end)

		for _, v3 in v2 do
			local key = v3.key
			local value = v3.value

			local v4 = {
				key = key,
				value = value,
				depth = parent and parent.depth + 1 or 0,
				path = 0,
				rawPath = 0,
				parent = 0
			}
			local path

			if parent then
				path = ("%*\1%*"):format(parent.path, key) or key
			else
				path = key
			end

			v4.path = path
			v4.rawPath = parent and table.clone(parent.rawPath) or {}
			v4.parent = parent

			table.insert(v4.rawPath, key)
			table.insert(tableDescendants, v4)

			if type(value) ~= "table" then
				continue
			end

			for _, v5 in getTableDescendants(value, v4) do
				table.insert(tableDescendants, v5)
			end
		end

		return tableDescendants
	end

	local function refreshTableState(state)
		local v2 = state.state.expanded:get() or {}
		local tableDescendants = getTableDescendants(state.state.table:get() or {})
		local guiObjectsByName = {}

		local v3 = {}

		for _, guiObject in state.Instance:GetChildren() do
			if guiObject:IsA("Frame") or guiObject:IsA("TextButton") then
				guiObjectsByName[guiObject.Name] = guiObject
			end
		end

		for i, tableDescendant in ipairs(tableDescendants) do
			local v4 = nil
			local v5 = nil

			local typeName = typeof(tableDescendant.value)
			local v6 = 4 + tableDescendant.depth * 16
			local v7 = guiObjectsByName[tableDescendant.path]
			local v8 = typeName == "table"
			local visible = not tableDescendant.parent
				or v2[tableDescendant.parent.path]
				and guiObjectsByName[tableDescendant.parent.path]
				and guiObjectsByName[tableDescendant.parent.path].Visible

			if v7 then
				if v8 then
					if v7:GetAttribute("Table") then
						v4 = v7
					else
						v7:Destroy()
						v7 = nil
					end
				else
					v4 = v7
					v5 = v4:FindFirstChild("Value")
				end
			end

			if not v7 then
				local v9

				if v8 then
					local v10
					v10, v9 = createTableEntry(state, tableDescendant.path)
					v4 = v10
					local arrow = v4.Arrow
					local image

					if v2[tableDescendant.path] then
						image = data2.ICONS.DOWN_POINTING_TRIANGLE
					else
						image = data2.ICONS.RIGHT_POINTING_TRIANGLE
					end

					arrow.Image = image

					v4.MouseButton1Click:Connect(function()
						local v11 = state.state.expanded:get() or {}
						local v12 = not v11[tableDescendant.path]

						v11[tableDescendant.path] = v12
						local arrow2 = v4.Arrow
						local image2

						if v12 then
							image2 = data2.ICONS.DOWN_POINTING_TRIANGLE
						else
							image2 = data2.ICONS.RIGHT_POINTING_TRIANGLE
						end

						arrow2.Image = image2

						state.state.expanded:set(v11, true)
					end)
				else
					local v10
					v4, v9, v10 = createInputEntry(state, tableDescendant.path)
					v5 = v10
					v5.FocusLost:Connect(function()
						local v11 = state.state.table:get() or {}
						local v12 = convertToValue(v5.Text) -- inferred equivalent call

						if v12 == nil then
							v5.Text = convertFromValue(tableDescendant.value) -- inferred equivalent call
						else
							local clone = table.clone(tableDescendant.rawPath)

							if #clone > 1 then
								local v13 = v11

								while #clone > 1 do
									v13 = v13[table.remove(clone, 1)]
								end

								v13[clone[1]] = v12
							elseif #clone == 1 then
								v11[clone[1]] = v12
							else
								v5.Text = convertFromValue(tableDescendant.value) -- inferred equivalent call
								return
							end

							state.lastTableChangedTick = data._cycleTick + 1
							state.state.table:set(v11, true)
						end
					end)
				end

				v9.Text = convertFromValue(tableDescendant.key) -- inferred equivalent call
			end

			v3[tableDescendant.path] = v4
			v4.LayoutOrder = i

			if tableDescendant.parent then
				v4.Visible = visible

				if not v4.Visible then
					continue
				end
			end

			if v8 then
				v4.UIPadding.PaddingLeft = UDim.new(0, v6)
			else
				local v9 = v6 + 16
				v4.Key.Size = UDim2.new(0.5, -v9 / 2, 0, 0)
				v4.Value.Size = UDim2.new(0.5, v9 / 2, 0, 0)
				v4.UIPadding.PaddingLeft = UDim.new(0, v9)
			end

			if v5 then
				v5.Text = convertFromValue(tableDescendant.value) -- inferred equivalent call
			end
		end

		for k, v4 in guiObjectsByName do
			if not v3[k] then
				v4:Destroy()
			end
		end
	end

	data.WidgetConstructor("EditableTable", {
		hasState = true,
		hasChildren = false,
		Args = { Table = 1 },
		Events = {
			tableChanged = {
				Init = function(_) end,
				Get = function(p): boolean
					return p.lastTableChangedTick == data._cycleTick
				end
			},
			hovered = data2.EVENTS.hover(function(p)
				return p.Instance
			end)
		},
		Generate = function(p)
			v[p.ID] = p

			local iris_EditableTable = Instance.new("Frame")
			iris_EditableTable.Name = "Iris_EditableTable"
			iris_EditableTable.Size = UDim2.new(data._config.ItemWidth, UDim.new(0, 0))
			iris_EditableTable.AutomaticSize = Enum.AutomaticSize.Y
			iris_EditableTable.BackgroundTransparency = 1
			iris_EditableTable.BorderSizePixel = 0
			iris_EditableTable.ZIndex = p.ZIndex + 1024
			iris_EditableTable.LayoutOrder = p.ZIndex
			iris_EditableTable.ClipsDescendants = true

			data2.UIListLayout(iris_EditableTable, Enum.FillDirection.Vertical, UDim.new(0, 0))
			data2.UIStroke(
				iris_EditableTable,
				1,
				data._config.TableBorderStrongColor,
				data._config.TableBorderStrongTransparency
			)

			return iris_EditableTable
		end,
		Update = function(_) end,
		Discard = function(p)
			v[p.ID] = nil
			p.Instance:Destroy()
		end,
		GenerateState = function(p)
			p.state.expanded = data._widgetState(p, "expanded", {})

			if p.state.table == nil then
				p.state.table = data._widgetState(p, "table", {})
			end
		end,
		UpdateState = function(p)
			refreshTableState(p)
		end
	})

	data.WidgetConstructor("Table", {
		hasState = false,
		hasChildren = true,
		Args = { NumColumns = 1, RowBg = 2, BordersOuter = 3, BordersInner = 4 },
		Events = {
			hovered = data2.EVENTS.hover(function(p)
				return p.Instance
			end)
		},
		Generate = function(state)
			v[state.ID] = state

			state.InitialNumColumns = -1
			state.RowColumnIndex = 0

			state.ColumnInstances = {}
			state.CellInstances = {}

			local iris_Table = Instance.new("Frame")
			iris_Table.Name = "Iris_Table"
			iris_Table.Size = UDim2.new(data._config.ItemWidth, UDim.new(0, 0))
			iris_Table.AutomaticSize = Enum.AutomaticSize.Y
			iris_Table.BackgroundTransparency = 1
			iris_Table.BorderSizePixel = 0
			iris_Table.ZIndex = state.ZIndex + 1024
			iris_Table.LayoutOrder = state.ZIndex
			iris_Table.ClipsDescendants = true

			data2.UIListLayout(iris_Table, Enum.FillDirection.Horizontal, UDim.new(0, 0))
			data2.UIStroke(
				iris_Table,
				1,
				data._config.TableBorderStrongColor,
				data._config.TableBorderStrongTransparency
			)

			return iris_Table
		end,
		Update = function(state)
			local instance = state.Instance

			if state.arguments.BordersOuter == false then
				instance.UIStroke.Thickness = 0
			else
				instance.UIStroke.Thickness = 1
			end

			if state.InitialNumColumns == -1 then
				if state.arguments.NumColumns == nil then
					error("NumColumns argument is required for Iris.Table().", 5)
				end

				state.InitialNumColumns = state.arguments.NumColumns

				for i = 1, state.InitialNumColumns do
					local v2 = state.ZIndex + 1 + i

					local frame = Instance.new("Frame")
					frame.Name = `Column_{i}`
					frame.Size = UDim2.new(1 / state.InitialNumColumns, 0, 0, 0)
					frame.AutomaticSize = Enum.AutomaticSize.Y
					frame.BackgroundTransparency = 1
					frame.BorderSizePixel = 0
					frame.ZIndex = v2
					frame.LayoutOrder = v2
					frame.ClipsDescendants = true

					data2.UIListLayout(frame, Enum.FillDirection.Vertical, UDim.new(0, 0))

					state.ColumnInstances[i] = frame
					frame.Parent = instance
				end
			elseif state.arguments.NumColumns ~= state.InitialNumColumns then
				error("NumColumns Argument must be static for Iris.Table().")
			end

			if state.arguments.RowBg == false then
				for _, cellInstance in state.CellInstances do
					cellInstance.BackgroundTransparency = 1
				end
			else
				for k, cellInstance in state.CellInstances do
					local backgroundTransparency

					if math.ceil(k / state.InitialNumColumns) % 2 == 0 then
						backgroundTransparency = data._config.TableRowBgAltTransparency
					else
						backgroundTransparency = data._config.TableRowBgTransparency
					end

					cellInstance.BackgroundTransparency = backgroundTransparency
				end
			end

			if state.arguments.BordersInner == false then
				for _, cellInstance in state.CellInstances do
					cellInstance.UIStroke.Thickness = 0
				end
			else
				for _, cellInstance in state.CellInstances do
					cellInstance.UIStroke.Thickness = 0.5
				end
			end
		end,
		Discard = function(p)
			v[p.ID] = nil
			p.Instance:Destroy()
		end,
		ChildAdded = function(state, _)
			if state.RowColumnIndex == 0 then
				state.RowColumnIndex = 1
			end

			local cellInstance = state.CellInstances[state.RowColumnIndex]

			if cellInstance then
				return cellInstance
			end

			local columnInstance = state.ColumnInstances[(state.RowColumnIndex - 1) % state.InitialNumColumns + 1]
			local v2 = columnInstance.ZIndex + state.RowColumnIndex

			local frame = Instance.new("Frame")
			frame.Name = `Cell_{state.RowColumnIndex}`
			frame.Size = UDim2.new(1, 0, 0, 0)
			frame.AutomaticSize = Enum.AutomaticSize.Y
			frame.BackgroundTransparency = 1
			frame.BorderSizePixel = 0
			frame.ZIndex = v2
			frame.LayoutOrder = v2
			frame.ClipsDescendants = true

			data2.UIPadding(frame, data._config.CellPadding)
			data2.UIListLayout(frame, Enum.FillDirection.Vertical, UDim.new(0, data._config.ItemSpacing.Y))

			if state.arguments.BordersInner == false then
				data2.UIStroke(frame, 0, data._config.TableBorderLightColor, data._config.TableBorderLightTransparency)
			else
				data2.UIStroke(
					frame,
					0.5,
					data._config.TableBorderLightColor,
					data._config.TableBorderLightTransparency
				)
			end

			if state.arguments.RowBg ~= false then
				local v3 = math.ceil(state.RowColumnIndex / state.InitialNumColumns)
				local backgroundColor

				if v3 % 2 == 0 then
					backgroundColor = data._config.TableRowBgAltColor
				else
					backgroundColor = data._config.TableRowBgColor
				end

				local backgroundTransparency

				if v3 % 2 == 0 then
					backgroundTransparency = data._config.TableRowBgAltTransparency
				else
					backgroundTransparency = data._config.TableRowBgTransparency
				end

				frame.BackgroundColor3 = backgroundColor
				frame.BackgroundTransparency = backgroundTransparency
			end

			state.CellInstances[state.RowColumnIndex] = frame
			frame.Parent = columnInstance
			return frame
		end
	})
end