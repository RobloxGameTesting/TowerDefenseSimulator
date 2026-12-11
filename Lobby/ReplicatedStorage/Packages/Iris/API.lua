require(script.Parent.Types)

return function(state)
	local function wrapper(p: string) -- 52 equivalent calls inferred from this helper
		return function(p2, p3)
			return state.Internal._Insert(p, p2, p3)
		end
	end

	state.Window = wrapper("Window") -- inferred equivalent call

	state.SetFocusedWindow = state.Internal.SetFocusedWindow

	state.Tooltip = wrapper("Tooltip") -- inferred equivalent call

	state.MenuBar = wrapper("MenuBar") -- inferred equivalent call

	state.Menu = wrapper("Menu") -- inferred equivalent call

	state.MenuItem = wrapper("MenuItem") -- inferred equivalent call

	state.MenuToggle = wrapper("MenuToggle") -- inferred equivalent call

	state.Separator = wrapper("Separator") -- inferred equivalent call

	state.Indent = wrapper("Indent") -- inferred equivalent call

	state.SameLine = wrapper("SameLine") -- inferred equivalent call

	state.Group = wrapper("Group") -- inferred equivalent call

	state.Text = wrapper("Text") -- inferred equivalent call

	function state:TextWrapped()
		self[2] = true
		return (state.Internal._Insert("Text", self))
	end

	function state:TextColored()
		self[3] = self[2]
		self[2] = nil
		return (state.Internal._Insert("Text", self))
	end

	state.SeparatorText = wrapper("SeparatorText") -- inferred equivalent call

	state.InputText = wrapper("InputText") -- inferred equivalent call

	state.Button = wrapper("Button") -- inferred equivalent call

	state.SmallButton = wrapper("SmallButton") -- inferred equivalent call

	state.Checkbox = wrapper("Checkbox") -- inferred equivalent call

	state.RadioButton = wrapper("RadioButton") -- inferred equivalent call

	state.Image = wrapper("Image") -- inferred equivalent call

	state.ImageButton = wrapper("ImageButton") -- inferred equivalent call

	state.Tree = wrapper("Tree") -- inferred equivalent call

	state.CollapsingHeader = wrapper("CollapsingHeader") -- inferred equivalent call

	state.TabBar = wrapper("TabBar") -- inferred equivalent call

	state.Tab = wrapper("Tab") -- inferred equivalent call

	state.InputNum = wrapper("InputNum") -- inferred equivalent call

	state.InputVector2 = wrapper("InputVector2") -- inferred equivalent call

	state.InputVector3 = wrapper("InputVector3") -- inferred equivalent call

	state.InputUDim = wrapper("InputUDim") -- inferred equivalent call

	state.InputUDim2 = wrapper("InputUDim2") -- inferred equivalent call

	state.InputRect = wrapper("InputRect") -- inferred equivalent call

	state.DragNum = wrapper("DragNum") -- inferred equivalent call

	state.DragVector2 = wrapper("DragVector2") -- inferred equivalent call

	state.DragVector3 = wrapper("DragVector3") -- inferred equivalent call

	state.DragUDim = wrapper("DragUDim") -- inferred equivalent call

	state.DragUDim2 = wrapper("DragUDim2") -- inferred equivalent call

	state.DragRect = wrapper("DragRect") -- inferred equivalent call

	state.InputColor3 = wrapper("InputColor3") -- inferred equivalent call

	state.InputColor4 = wrapper("InputColor4") -- inferred equivalent call

	state.SliderNum = wrapper("SliderNum") -- inferred equivalent call

	state.SliderVector2 = wrapper("SliderVector2") -- inferred equivalent call

	state.SliderVector3 = wrapper("SliderVector3") -- inferred equivalent call

	state.SliderUDim = wrapper("SliderUDim") -- inferred equivalent call

	state.SliderUDim2 = wrapper("SliderUDim2") -- inferred equivalent call

	state.SliderRect = wrapper("SliderRect") -- inferred equivalent call

	state.Selectable = wrapper("Selectable") -- inferred equivalent call

	state.Combo = wrapper("Combo") -- inferred equivalent call

	function state.ComboArray(p, p2, list)
		if p2 == nil then
			p2 = state.State(list[1])
		end

		local v = state.Internal._Insert("Combo", p, p2)
		local index = v.state.index

		for _, item in list do
			state.Internal._Insert("Selectable", { item, item }, { index = index })
		end

		state.End()

		return v
	end

	function state.ComboEnum(p, p2, object)
		if p2 == nil then
			p2 = state.State(object:GetEnumItems()[1])
		end

		local v = state.Internal._Insert("Combo", p, p2)
		local index = v.state.index

		for _, v2 in object:GetEnumItems() do
			state.Internal._Insert("Selectable", { v2.Name, v2 }, { index = index })
		end

		state.End()

		return v
	end

	state.InputEnum = state.ComboEnum

	state.ProgressBar = wrapper("ProgressBar") -- inferred equivalent call

	state.PlotLines = wrapper("PlotLines") -- inferred equivalent call

	state.PlotHistogram = wrapper("PlotHistogram") -- inferred equivalent call

	state.PlotTimeGraph = wrapper("PlotTimeGraph") -- inferred equivalent call

	state.Table = wrapper("Table") -- inferred equivalent call

	state.EditableTable = wrapper("EditableTable") -- inferred equivalent call

	state.EditableTable = wrapper("EditableTable") -- inferred equivalent call

	function state.NextColumn()
		local parentWidget = state.Internal._GetParentWidget()
		assert(parentWidget.type == "Table", "Iris.NextColumn() can only be called within a table.")
		parentWidget.RowColumnIndex += 1
	end

	function state.SetColumnIndex(p: number)
		local parentWidget = state.Internal._GetParentWidget()
		assert(parentWidget.type == "Table", "Iris.SetColumnIndex() can only be called within a table.")
		assert(parentWidget.InitialNumColumns <= p, "Iris.SetColumnIndex() argument must be in column range.")
		parentWidget.RowColumnIndex = math.floor(parentWidget.RowColumnIndex / parentWidget.InitialNumColumns) + (p - 1)
	end

	function state.NextRow()
		local parentWidget = state.Internal._GetParentWidget()
		assert(parentWidget.type == "Table", "Iris.NextColumn() can only be called within a table.")
		local initialNumColumns = parentWidget.InitialNumColumns
		parentWidget.RowColumnIndex = math.floor((parentWidget.RowColumnIndex + 1) / initialNumColumns) * initialNumColumns
	end
end