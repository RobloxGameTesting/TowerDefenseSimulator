local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(script.Parent.ImageCaption)
local NewsFeedWindow = require(script.Parent.NewsFeedWindow)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useMemo = React.useMemo

local function createNewsFeed(p: number)
	local function timestamp(p2: string)
		return `<t:{p}:{p2}>`
	end
	return {
		{
			Version = "v0.0.0",
			Title = "Timestamps",
			ImageId = 82925409209152,
			Sections = {
				{
					Name = "Styles",
					Content = {
						{
							Type = "Log",
							Props = {
								HeaderName = "Timestamp Styles",
								HeaderSubject = `Default: <t:{p}>`,
								Points = {
									`The event starts <b>{`<t:{p}:R>`}</b>, on {`<t:{p}:F>`}.`,
									function(layoutOrder, p2)
										return ImageCaption({
											Transparency = p2.Transparency,
											LayoutOrder = layoutOrder,
											Image = 98701733737641,
											Text = `Caption: {`<t:{p}:f>`}`
										})
									end
								}
							}
						},
						{
							Type = "Log",
							Props = {
								SubjectName = `Every style for {`<t:{p}:d>`}`,
								Points = {
									`t: {`<t:{p}:t>`}`,
									`T: {`<t:{p}:T>`}`,
									`d: {`<t:{p}:d>`}`,
									`D: {`<t:{p}:D>`}`,
									`f: {`<t:{p}:f>`}`,
									`F: {`<t:{p}:F>`}`,
									`s: {`<t:{p}:s>`}`,
									`S: {`<t:{p}:S>`}`,
									`R: {`<t:{p}:R>`}`
								}
							}
						},
						{
							Type = "Items",
							Props = {
								Items = {
									{
										Type = "tower",
										Name = "Militant",
										Skin = "Default",
										Details = `Until {`<t:{p}:d>`}`
									}
								}
							}
						},
						{
							Type = "ItemChange",
							Props = {
								Item = { Type = "tower", Name = "Militant" },
								Changes = {
									{
										Title = "Schedule",
										DefaultExpanded = true,
										Lines = { `<b>Starts:</b> {`<t:{p}:f>`}`, `<b>Countdown:</b> {`<t:{p}:R>`}` }
									}
								}
							}
						}
					}
				}
			}
		}
	}
end

local function Story(p)
	local hoursFromNow = p.controls.hoursFromNow

	return createElement(NewsFeedWindow, {
		visible = true,
		commerceEnabled = false,
		newsFeed = useMemo(function()
			return createNewsFeed(math.floor(workspace:GetServerTimeNow() + hoursFromNow * 3600))
		end, { hoursFromNow }),
		selectedVersion = "v0.0.0",
		useLatest = true
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { hoursFromNow = 3 },
	story = Story
}