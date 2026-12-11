return function()
	local findWhere = require(script.Parent.findWhere)

	it("should return the first element in the array that matches the given predicate", function()
		local where = findWhere({ 1, 2, 3 }, function(p): boolean
			return p == 2
		end)

		expect(where).to.equal(2)
	end)

	it("should return nil if no element matches the given predicate", function()
		local where = findWhere({ 1, 2, 3 }, function(p): boolean
			return p == 4
		end)

		expect(where).never.to.be.ok()
	end)

	it(
		"should return the first element in the array that matches the given predicate, given a starting index",
		function()
			local where = findWhere({ 1, 2, 3 }, function(p): boolean
				return p == 3
			end, 2)

			expect(where).to.equal(3)
		end
	)

	it("should return nil if no element matches the given predicate, given a starting index", function()
		local where = findWhere({ 1, 2, 3 }, function(p): boolean
			return p == 1
		end, 2)

		expect(where).never.to.be.ok()
	end)
end