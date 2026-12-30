--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
local UILabs = require("@game/ReplicatedStorage/DevPackages/UILabs")
-- Modules
-- Types
type Points = { [string]: Vector3 }
type Values = { [string]: any }
-- what a story draws with. all of it is gone by the next draw
export type Pen = {
	point: (position: Vector3, color: Color3) -> (),
	line: (a: Vector3, b: Vector3, color: Color3) -> (),
	edges: (edges: { Package.StraightLine }, color: Color3) -> (),
	fill: (fill: Package.FillResult, color: Color3, transparency: number?) -> (),
	-- its up is blue, its right is red + its normal is yellow
	directions: (center: Vector3, normal: Vector3, up: Vector3, right: Vector3) -> (),
}
type View = {
	Target: Vector3,
	Radius: number,
	Distance: number,
	Yaw: number,
	Pitch: number,
}
-- Constants
-- a cloud font, so names can be read on a machine that has no studio to take one from
local FONT = Font.fromId(12187365364)
local BACKGROUND_COLOR = Color3.fromRGB(28, 30, 36)
local HANDLE_COLOR = Color3.fromRGB(255, 255, 255)
local FIELD_OF_VIEW = 50
local TURN_PER_PIXEL = 0.008
local ZOOM_PER_NOTCH = 0.88
local MAX_PITCH = math.rad(88)
local HANDLE_DIAMETER = 14
-- a finger is wider than a dot
local HANDLE_REACH = 18
-- lines + dots are as thick on a small shape as they are on a large one
local LINE_THICKNESS = 0.008
local POINT_DIAMETER = 0.04
local DIRECTION_LENGTH = 0.35
-- Variables
-- References
-- Private Functions
local function getSavedKey(name: string): string
	return `STORY_{string.gsub(name, "[^%w]", "_")}`
end

local function place(part: BasePart, cf: CFrame, color: Color3, transparency: number, parent: Instance)
	part.Anchored = true
	part.CFrame = cf
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Transparency = transparency
	part.Parent = parent
end

local function newPen(world: Instance, radius: number): Pen
	local Pen = {} :: Pen

	function Pen.point(position: Vector3, color: Color3)
		local part = Instance.new("Part")
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.one * radius * POINT_DIAMETER
		place(part, CFrame.new(position), color, 0, world)
	end

	function Pen.line(a: Vector3, b: Vector3, color: Color3)
		local offset = b - a
		if offset.Magnitude < 0.001 then
			return
		end
		local part = Instance.new("Part")
		part.Size = Vector3.new(radius * LINE_THICKNESS, radius * LINE_THICKNESS, offset.Magnitude)
		place(part, CFrame.lookAlong((a + b) / 2, offset.Unit), color, 0, world)
	end

	function Pen.edges(edges: { Package.StraightLine }, color: Color3)
		for _, edge in edges do
			Pen.line(edge.P1.Position, edge.P2.Position, color)
		end
	end

	function Pen.fill(fill: Package.FillResult, color: Color3, transparency: number?)
		for i, part in fill.Parts do
			place(part, fill.CFrames[i], color, transparency or 0, world)
		end
	end

	function Pen.directions(center: Vector3, normal: Vector3, up: Vector3, right: Vector3)
		local length = radius * DIRECTION_LENGTH
		Pen.line(center, center + normal * length, Color3.new(1, 1, 0))
		Pen.line(center, center + up * length, Color3.fromRGB(60, 110, 255))
		Pen.line(center, center + right * length, Color3.new(1, 0.1, 0.1))
	end

	return Pen
end

local function newLabel(text: string): TextLabel
	local label = Instance.new("TextLabel")
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.BackgroundTransparency = 1
	label.FontFace = FONT
	label.Text = text
	label.TextColor3 = HANDLE_COLOR
	label.TextSize = 14
	return label
end

local function newHandle(name: string): Frame
	local dot = Instance.new("Frame")
	dot.Name = name
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.BackgroundColor3 = HANDLE_COLOR
	dot.Size = UDim2.fromOffset(HANDLE_DIAMETER, HANDLE_DIAMETER)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = dot

	local outline = Instance.new("UIStroke")
	outline.Color = BACKGROUND_COLOR
	outline.Thickness = 2
	outline.Parent = dot

	local label = newLabel(name)
	label.Position = UDim2.new(1, 5, 0, -8)
	label.Parent = dot
	return dot
end
-- Class
-- something to look at from all sides, with points that can be dragged around. it's all in a viewport frame: r-interface
-- draws no workspace, + in studio it stays out of the place
local Scene = {}

-- the name keeps the points where they were left when the story reloads, which it does whenever its code changes
function Scene.newStory(info: {
	Name: string,
	Controls: Values,
	Points: Points,
	Draw: (pen: Pen, values: Values, points: Points) -> (),
})
	return UILabs.CreateGenericStory({ controls = info.Controls }, function(props)
		local values: Values = props.controls
		local points: Points = {}
		for name, position in info.Points do
			local saved = workspace:GetAttribute(getSavedKey(`{info.Name}_{name}`))
			points[name] = if typeof(saved) == "Vector3" then saved else position
		end

		local viewport = Instance.new("ViewportFrame")
		viewport.Active = true
		viewport.Ambient = Color3.fromRGB(150, 150, 160)
		viewport.BackgroundColor3 = BACKGROUND_COLOR
		viewport.BorderSizePixel = 0
		viewport.LightColor = Color3.fromRGB(200, 200, 200)
		viewport.LightDirection = Vector3.new(0.6, -1.5, 1)
		viewport.Size = UDim2.fromScale(1, 1)

		local camera = Instance.new("Camera")
		camera.FieldOfView = FIELD_OF_VIEW
		camera.Parent = viewport
		viewport.CurrentCamera = camera

		local hint = newLabel(`drag to turn, scroll to zoom{if next(points) then ", drag a dot to move it" else ""}`)
		hint.AnchorPoint = Vector2.new(0, 1)
		hint.Position = UDim2.new(0, 12, 1, -10)
		hint.TextTransparency = 0.4
		hint.Parent = viewport

		local handles: { [string]: Frame } = {}
		for name in points do
			handles[name] = newHandle(name)
			handles[name].Parent = viewport
		end

		-- in front of what isn't turned, which looks along -z
		local view: View = { Target = Vector3.zero, Radius = 1, Distance = 1, Yaw = math.pi + 0.6, Pitch = 0.5 }
		local world: Model? = nil

		-- pixels for each stud, one stud in front of the camera
		local function getFocalLength(): number
			return viewport.AbsoluteSize.Y / 2 / math.tan(math.rad(FIELD_OF_VIEW / 2))
		end

		local function look()
			local rotation = CFrame.fromEulerAnglesYXZ(-view.Pitch, view.Yaw, 0)
			camera.CFrame = CFrame.new(view.Target) * rotation * CFrame.new(0, 0, view.Distance)
			for name, handle in handles do
				local offset = camera.CFrame:PointToObjectSpace(points[name])
				handle.Visible = offset.Z < -0.1
				if handle.Visible then
					local pixels = Vector2.new(offset.X, -offset.Y) * getFocalLength() / -offset.Z
					handle.Position = UDim2.new(0.5, pixels.X, 0.5, pixels.Y)
				end
			end
		end

		local function draw()
			if world then
				world:Destroy()
			end
			Package.InstanceCache.clearAll(true)
			local newWorld = Instance.new("Model")
			info.Draw(newPen(newWorld, view.Radius), values, points)
			newWorld.Parent = viewport
			world = newWorld
		end

		-- far enough away to have all of it in view, whichever side is the shorter one
		local function fit()
			assert(world, `nothing was drawn`)
			local corners: { Vector3 } = {}
			local min: Vector3, max: Vector3 = Vector3.one * math.huge, Vector3.one * -math.huge
			for _, part in world:GetChildren() do
				if part:IsA("BasePart") then
					for x = -1, 1, 2 do
						for y = -1, 1, 2 do
							for z = -1, 1, 2 do
								local corner = part.CFrame:PointToWorldSpace(part.Size / 2 * Vector3.new(x, y, z))
								table.insert(corners, corner)
								min = min:Min(corner)
								max = max:Max(corner)
							end
						end
					end
				end
			end
			view.Target = (min + max) / 2
			view.Radius = 0
			for _, corner in corners do
				view.Radius = math.max(view.Radius, (corner - view.Target).Magnitude)
			end
			local size = viewport.AbsoluteSize
			local aspect = if size.Y > 0 then math.min(1, size.X / size.Y) else 1
			view.Distance = view.Radius / math.sin(math.atan(math.tan(math.rad(FIELD_OF_VIEW / 2)) * aspect))
		end

		-- the drag that's under way: a point's name, or true for the camera
		local dragged: (string | true)? = nil
		local previous = Vector2.zero

		local function getHandleAt(position: Vector2): string?
			local best: string?, bestDistance = nil, HANDLE_REACH
			for name, handle in handles do
				local distance = (handle.AbsolutePosition + handle.AbsoluteSize / 2 - position).Magnitude
				if handle.Visible and distance <= bestDistance then
					best, bestDistance = name, distance
				end
			end
			return best
		end

		viewport.InputBegan:Connect(function(input: InputObject)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				previous = Vector2.new(input.Position.X, input.Position.Y)
				dragged = getHandleAt(previous) or true
			end
		end)

		viewport.InputEnded:Connect(function(input: InputObject)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				if type(dragged) == "string" then
					workspace:SetAttribute(getSavedKey(`{info.Name}_{dragged}`), points[dragged])
				end
				dragged = nil
			end
		end)

		-- the wheel comes in through these two alone, once for each notch
		viewport.MouseWheelForward:Connect(function()
			view.Distance *= ZOOM_PER_NOTCH
			look()
		end)

		viewport.MouseWheelBackward:Connect(function()
			view.Distance /= ZOOM_PER_NOTCH
			look()
		end)

		viewport.InputChanged:Connect(function(input: InputObject)
			if
				not dragged
				or (
					input.UserInputType ~= Enum.UserInputType.MouseMovement
					and input.UserInputType ~= Enum.UserInputType.Touch
				)
			then
				return
			end
			local position = Vector2.new(input.Position.X, input.Position.Y)
			local delta = position - previous
			previous = position
			if type(dragged) == "string" then
				-- as far from the camera as it was
				local depth = -camera.CFrame:PointToObjectSpace(points[dragged]).Z
				local offset = Vector3.new(delta.X, -delta.Y, 0) * depth / getFocalLength()
				points[dragged] += camera.CFrame:VectorToWorldSpace(offset)
				draw()
			else
				view.Yaw -= delta.X * TURN_PER_PIXEL
				view.Pitch = math.clamp(view.Pitch + delta.Y * TURN_PER_PIXEL, -MAX_PITCH, MAX_PITCH)
			end
			look()
		end)

		-- the second time around it's known how thick a line has to be
		viewport.Parent = props.target
		draw()
		fit()
		draw()
		look()
		viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			fit()
			look()
		end)

		local unsubscribe = props.subscribe(function(newValues: Values)
			values = newValues
			draw()
			look()
		end)

		return function()
			unsubscribe()
			viewport:Destroy()
			Package.InstanceCache.clearAll(true)
		end
	end)
end

return Scene
