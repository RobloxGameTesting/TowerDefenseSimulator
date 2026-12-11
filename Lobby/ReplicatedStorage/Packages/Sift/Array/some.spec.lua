return function()
	local some = require(script.Parent.some)

	it("should return true if the given predicate returns true for any element", function()
		local v = some({ 1, 2, 3 }, function(p): boolean
			return p == 2
		end)

		expect(v).to.equal(true)
	end)

	it("should return false if the given predicate returns false for all elements", function()
		local v = some({ 1, 2, 3 }, function(p): boolean
			return p == 4
		end)

		expect(v).to.equal(false)
	end)
end