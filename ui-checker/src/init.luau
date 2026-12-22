--!strict
-- AlterioProductions. See LICENSE: do not share or sell.
-- UiCheck: lists layout mistakes in a Roblox GUI as plain text.
--   local UiCheck = require(path.to.UiCheck)
--   local issues = UiCheck.run()        -- PlayerGui while playing, StarterGui in edit mode
--   print(UiCheck.format(issues))
local Players = game:GetService("Players")

local Rules = require(script.rules)

export type Issue = Rules.Issue
export type Options = Rules.Options & {
	root: Instance?, -- what to check (a ScreenGui, a frame, or a container of ScreenGuis)
}

local UiCheck = {}

local function defaultRoot(): Instance
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
	return playerGui or game:GetService("StarterGui")
end

local function rectAt(x: number, y: number, w: number, h: number): Rules.Rect
	return { x0 = x, y0 = y, x1 = x + w, y1 = y + h }
end

local function rectOf(g: GuiBase2d): Rules.Rect
	return rectAt(g.AbsolutePosition.X, g.AbsolutePosition.Y, g.AbsoluteSize.X, g.AbsoluteSize.Y)
end

local function isText(g: Instance): boolean
	return g:IsA("TextLabel") or g:IsA("TextButton") or g:IsA("TextBox")
end

local function isDrawn(g: any): boolean
	if g.BackgroundTransparency < 0.85 then
		-- a soft glow (a gradient that fades out at both ends) has no edge
		local gradient = g:FindFirstChildOfClass("UIGradient")
		if gradient then
			local points = gradient.Transparency.Keypoints
			if points[1].Value > 0.9 and points[#points].Value > 0.9 then
				return false
			end
		end
		return true
	end
	if (g:IsA("ImageLabel") or g:IsA("ImageButton")) and g.Image ~= "" and g.ImageTransparency < 0.85 then
		return true
	end
	local stroke = g:FindFirstChildOfClass("UIStroke")
	return stroke ~= nil
		and stroke.Enabled
		and stroke.Transparency < 0.5
		and (not isText(g) or stroke.ApplyStrokeMode == Enum.ApplyStrokeMode.Border)
end

-- every UIScale above a node multiplies its padding offsets
local function scaleOf(g: Instance): number
	local scale = 1
	local current: Instance? = g
	while current do
		local uiScale = current:FindFirstChildOfClass("UIScale")
		if uiScale then
			scale *= uiScale.Scale
		end
		current = current.Parent
	end
	return scale
end

local function addText(node: Rules.Node, g: any)
	if g.Text == "" or g.TextTransparency >= 0.95 then
		return
	end
	local left, right, top, bottom = 0, 0, 0, 0
	local padding = g:FindFirstChildOfClass("UIPadding")
	if padding then
		local scale = scaleOf(g)
		local w, h = g.AbsoluteSize.X, g.AbsoluteSize.Y
		left = padding.PaddingLeft.Offset * scale + padding.PaddingLeft.Scale * w
		right = padding.PaddingRight.Offset * scale + padding.PaddingRight.Scale * w
		top = padding.PaddingTop.Offset * scale + padding.PaddingTop.Scale * h
		bottom = padding.PaddingBottom.Offset * scale + padding.PaddingBottom.Scale * h
	end
	local x, y = g.AbsolutePosition.X + left, g.AbsolutePosition.Y + top
	local w, h = g.AbsoluteSize.X - left - right, g.AbsoluteSize.Y - top - bottom
	local bounds: Vector2 = g.TextBounds
	local tx = x + (w - bounds.X) / 2
	if g.TextXAlignment == Enum.TextXAlignment.Left then
		tx = x
	elseif g.TextXAlignment == Enum.TextXAlignment.Right then
		tx = x + w - bounds.X
	end
	local ty = y + (h - bounds.Y) / 2
	if g.TextYAlignment == Enum.TextYAlignment.Top then
		ty = y
	elseif g.TextYAlignment == Enum.TextYAlignment.Bottom then
		ty = y + h - bounds.Y
	end
	node.text = g.Text
	node.textRect = rectAt(tx, ty, bounds.X, bounds.Y)
	node.textFits = g.TextFits
	node.innerWidth, node.innerHeight = w, h
	node.autoSize = g.AutomaticSize ~= Enum.AutomaticSize.None
end

-- set the attribute UiCheckIgnore to true (all rules) or "spill,overlap" on anything that breaks a rule on purpose
local function ignoreOf(g: Instance, inherited: { [string]: boolean }?): { [string]: boolean }?
	local value = g:GetAttribute("UiCheckIgnore")
	if value == nil or value == false then
		return inherited
	end
	local set = if inherited then table.clone(inherited) else {}
	if value == true then
		set["*"] = true
	else
		for _, name in string.split(tostring(value), ",") do
			set[(string.gsub(name, "%s", ""))] = true
		end
	end
	return set
end

local function collect(root: Instance): { Rules.Node }
	local nodes: { Rules.Node } = {}

	local function visit(
		instance: Instance,
		path: string,
		parent: Rules.Node?,
		screen: Rules.Rect?,
		ignore: { [string]: boolean }?
	)
		local skip = ignoreOf(instance, ignore)
		local node = parent
		local area = screen
		if instance:IsA("LayerCollector") then
			-- BillboardGui and SurfaceGui live in the world, not on the screen
			if not (instance:IsA("ScreenGui") and instance.Enabled) then
				return
			end
			area = rectOf(instance)
			node = {
				path = path,
				rect = area :: Rules.Rect,
				screen = area :: Rules.Rect,
				drawn = false,
				button = false,
				clips = false,
			}
		elseif instance:IsA("GuiObject") then
			if not instance.Visible or instance.AbsoluteSize.X <= 1 or instance.AbsoluteSize.Y <= 1 then
				return
			end
			local own = rectOf(instance)
			area = area or own
			local made: Rules.Node = {
				path = path,
				parent = parent,
				rect = own,
				screen = area :: Rules.Rect,
				drawn = isDrawn(instance),
				button = instance:IsA("GuiButton"),
				clips = instance.ClipsDescendants or instance:IsA("ScrollingFrame"),
				ignore = skip,
			}
			if isText(instance) then
				addText(made, instance)
			end
			table.insert(nodes, made)
			node = made
		end
		for _, child in instance:GetChildren() do
			visit(child, `{path}.{child.Name}`, node, area, skip)
		end
	end

	if root:IsA("GuiBase2d") then
		-- checking one frame: the screen is still its ScreenGui, not the frame itself
		local screenGui = root:FindFirstAncestorWhichIsA("ScreenGui")
		visit(root, root.Name, nil, screenGui and rectOf(screenGui), nil)
	else
		for _, child in root:GetChildren() do
			visit(child, child.Name, nil, nil, nil)
		end
	end
	return nodes
end

function UiCheck.run(options: Options?): { Issue }
	local root = (options and options.root) or defaultRoot()
	return Rules.check(collect(root), options)
end

UiCheck.format = Rules.format
UiCheck.RULES = Rules.NAMES

return UiCheck
