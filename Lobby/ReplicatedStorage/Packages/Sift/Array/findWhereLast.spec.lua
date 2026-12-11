return function()
	local findWhereLast = require(script.Parent.findWhereLast)

	it("should return the last element that matches the predicate", function()
		expect(findWhereLast({ 1, 2, 3, 4, 5 }, function(p): boolean
			return p % 2 == 0
		end)).to.equal(4)
	end)

	it("should return nil if no element matches the predicate", function()
		expect(findWhereLast({ 1, 2, 3, 4, 5 }, function(p): boolean
			return p == 6
		end)).never.to.be.ok()
	end)

	it("should return the last element that matches the predicate, given a starting index", function()
		expect(findWhereLast({ 1, 2, 3, 4, 5 }, function(p): boolean
			return p % 2 == 0
		end, 2)).to.equal(2)
	end)

	it("should return nil if no element matches the predicate, given a starting index", function()
		expect(findWhereLast({ 1, 2, 3, 4, 5 }, function(p): boolean
			return p == 4
		end, 3)).never.to.be.ok()
	end)
end