return {
	new = function()
		local v = {}
		v.listener = nil

		function v.SetListener(_, listener)
			v.listener = listener
		end

		return v
	end
}