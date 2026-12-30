--!strict
-- Services
-- Packages
local UILabs = require("@game/ReplicatedStorage/DevPackages/UILabs")
-- Modules
-- Types
type Result = {
	Name: string,
	Problem: string?,
}
-- Constants
-- a cloud font, so the results can be read on a machine that has no studio to take one from
local FONT = Font.fromId(12187365364)
local ROW_HEIGHT = 24
local PASS_COLOR = Color3.fromRGB(120, 210, 140)
local FAIL_COLOR = Color3.fromRGB(255, 110, 100)
local BACKGROUND_COLOR = Color3.fromRGB(28, 30, 36)
local DEFAULT_TOLERANCE = 0.001
-- Variables
-- References
-- Private Functions
local function run(tests: { [string]: () -> () }): { Result }
	local names: { string } = {}
	for name in tests do
		table.insert(names, name)
	end
	table.sort(names)

	local results: { Result } = {}
	for _, name in names do
		local problem: string? = nil
		xpcall(tests[name], function(message: unknown)
			problem = `{message}\n{debug.traceback("", 2)}`
		end)
		table.insert(results, { Name = name, Problem = problem })
	end
	return results
end

local function newRow(text: string, color: Color3, order: number): TextLabel
	local label = Instance.new("TextLabel")
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.FontFace = FONT
	label.LayoutOrder = order
	label.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	label.Text = text
	label.TextColor3 = color
	label.TextSize = 16
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end
-- Class
-- a unit test is a story: opening it runs it + lists how each case went. a case passes unless it throws
local Test = {}

function Test.newStory(tests: { [string]: () -> () })
	return UILabs.CreateGenericStory({}, function(props)
		local results = run(tests)

		local list = Instance.new("ScrollingFrame")
		list.AutomaticCanvasSize = Enum.AutomaticSize.Y
		list.BackgroundColor3 = BACKGROUND_COLOR
		list.BorderSizePixel = 0
		list.CanvasSize = UDim2.new()
		list.Size = UDim2.fromScale(1, 1)

		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = list

		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 16)
		padding.PaddingRight = UDim.new(0, 16)
		padding.PaddingTop = UDim.new(0, 12)
		padding.Parent = list

		local failCount = 0
		for i, result in results do
			if result.Problem then
				failCount += 1
				newRow(`FAIL  {result.Name}\n{result.Problem}`, FAIL_COLOR, i).Parent = list
				-- the story still opens to show the rest, but whatever is watching the output gets told
				task.spawn(error, `[test] {result.Name}: {result.Problem}`, 0)
			else
				newRow(`pass  {result.Name}`, PASS_COLOR, i).Parent = list
			end
		end
		local summary = `[test] {#results - failCount} passed, {failCount} failed`
		newRow(summary, if failCount > 0 then FAIL_COLOR else PASS_COLOR, 0).Parent = list
		-- what scripts/ci/stories.mjs counts
		print(summary)

		list.Parent = props.target
		return function()
			list:Destroy()
		end
	end)
end

function Test.near(value: number, expected: number, tolerance: number?)
	-- written so that a nan fails
	if not (math.abs(value - expected) <= (tolerance or DEFAULT_TOLERANCE)) then
		error(`expected {expected}, got {value}`, 2)
	end
end

function Test.nearV3(value: Vector3, expected: Vector3, tolerance: number?)
	if not ((value - expected).Magnitude <= (tolerance or DEFAULT_TOLERANCE)) then
		error(`expected ({expected}), got ({value})`, 2)
	end
end

function Test.equal(value: unknown, expected: unknown)
	if value ~= expected then
		error(`expected {expected}, got {value}`, 2)
	end
end

return Test
