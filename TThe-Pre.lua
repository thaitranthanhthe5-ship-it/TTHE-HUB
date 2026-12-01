--============================================================
--  TThe PRE  -  UI library cho executor
--  sidebar tab / toggle / slider / dropdown / keybind /
--  textbox / button / search / notify / keo tha / thu nho
--
--  Dung:
--    local UI = ZakaUI()                 -- ten menu mac dinh: TThe PRE
--    local t  = UI:Tab("Main")
--    UI:Toggle(t, "Example", false, function(v) end)
--============================================================

local Players     = game:GetService("Players")
local UIS         = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LP          = Players.LocalPlayer

local T = {
	bg     = Color3.fromRGB(21, 21, 25),
	side   = Color3.fromRGB(13, 13, 16),
	card   = Color3.fromRGB(32, 32, 38),
	card2  = Color3.fromRGB(43, 43, 51),
	text   = Color3.fromRGB(238, 238, 244),
	sub    = Color3.fromRGB(138, 138, 150),
	accent = Color3.fromRGB(255, 205, 60),
	dark   = Color3.fromRGB(10, 10, 12),
	stroke = Color3.fromRGB(46, 46, 56),
	font   = Enum.Font.GothamMedium,
	fontB  = Enum.Font.GothamBold,
}

local function new(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if parent then o.Parent = parent end
	return o
end

local function corner(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
	return o
end

local function stroke(o)
	new("UIStroke", { Color = T.stroke, Thickness = 1 }, o)
	return o
end

local function tw(o, t, p)
	local a = TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p)
	a:Play()
	return a
end

local function txt(props, parent)
	return new("TextLabel", props, parent)
end

function ZakaUI(opts)
	opts = opts or {}
	for k, v in pairs(opts.Theme or {}) do
		T[k] = v
	end

	local api = {}
	local tabs, tabButtons = {}, {}
	local currentTab = nil
	local minimized = false

	-- tự co theo màn hình (mobile Delta hay bị tràn mép)
	local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
	local W = math.clamp(vp.X - 24, 300, 600)
	local H = math.clamp(vp.Y - 56, 240, 430)
	local BAR = 44
	local SIDE = math.clamp(math.floor(W * 0.26), 104, 140)

	local gui = new("ScreenGui", {
		Name = "TThePRE",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, LP:WaitForChild("PlayerGui"))

	--==================== WINDOW ====================
	local win = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H),
		BackgroundColor3 = T.bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	corner(win, 12) stroke(win)

	--==================== TITLE BAR ====================
	local bar = new("Frame", {
		Size = UDim2.new(1, 0, 0, BAR),
		BackgroundColor3 = T.side,
		BorderSizePixel = 0,
	}, win)

	local dot = new("Frame", {
		Position = UDim2.new(0, 14, 0.5, -9),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = T.accent,
		BorderSizePixel = 0,
	}, bar)
	corner(dot, 6)
	txt({
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = T.fontB,
		TextSize = 11,
		TextColor3 = T.dark,
		Text = "T",
	}, dot)

	txt({
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 40, 0, 7),
		Size = UDim2.new(0.55, 0, 0, 18),
		Font = T.fontB,
		TextSize = 14,
		TextColor3 = T.text,
		Text = opts.Title or "TThe PRE",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, bar)

	if opts.Subtitle then
		txt({
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 40, 0, 24),
			Size = UDim2.new(0.55, 0, 0, 14),
			Font = T.font,
			TextSize = 11,
			TextColor3 = T.sub,
			Text = opts.Subtitle,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, bar)
	end

	local function barBtn(x, label, size)
		local b = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, x, 0.5, 0),
			Size = UDim2.fromOffset(size or 26, 26),
			BackgroundColor3 = T.card,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = T.fontB,
			TextSize = 14,
			TextColor3 = T.sub,
			Text = label,
		}, bar)
		corner(b, 7)
		b.MouseEnter:Connect(function() tw(b, 0.12, { BackgroundColor3 = T.card2, TextColor3 = T.text }) end)
		b.MouseLeave:Connect(function() tw(b, 0.12, { BackgroundColor3 = T.card, TextColor3 = T.sub }) end)
		return b
	end

	local minBtn = barBtn(-46, "-")
	local closeBtn = barBtn(-14, "x")

	--==================== SIDEBAR ====================
	local side = new("Frame", {
		Position = UDim2.new(0, 0, 0, BAR),
		Size = UDim2.new(0, SIDE, 1, -BAR),
		BackgroundColor3 = T.side,
		BorderSizePixel = 0,
	}, win)

	new("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, side)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	}, side)

	--==================== SEARCH ====================
	local searchWrap = new("Frame", {
		Position = UDim2.new(0, SIDE + 12, 0, BAR + 9),
		Size = UDim2.new(1, -(SIDE + 24), 0, 32),
		BackgroundColor3 = T.card,
		BorderSizePixel = 0,
	}, win)
	corner(searchWrap, 8) stroke(searchWrap)

	local searchBox = new("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -24, 1, 0),
		Font = T.font,
		TextSize = 12,
		TextColor3 = T.text,
		PlaceholderText = "Tim kiem chuc nang...",
		PlaceholderColor3 = T.sub,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
	}, searchWrap)

	--==================== PAGES ====================
	local pageHolder = new("Frame", {
		Position = UDim2.new(0, SIDE, 0, BAR + 50),
		Size = UDim2.new(1, -SIDE, 1, -(BAR + 50)),
		BackgroundTransparency = 1,
	}, win)

	local function selectTab(name)
		currentTab = name
		for n, page in pairs(tabs) do
			page.Visible = (n == name)
		end
		for n, btn in pairs(tabButtons) do
			local on = (n == name)
			btn.accent.Visible = on
			btn.label.TextColor3 = on and T.text or T.sub
			btn.BackgroundColor3 = on and T.card or T.side
		end
	end

	function api:Tab(name)
		local page = new("ScrollingFrame", {
			Name = name,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.stroke,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
		}, pageHolder)
		new("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 8),
		}, page)
		new("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, page)

		page.__items = {}

		local btn = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundColor3 = T.side,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
		}, side)
		corner(btn, 7)

		local acc = new("Frame", {
			Position = UDim2.new(0, 0, 0, 7),
			Size = UDim2.fromOffset(3, 18),
			BackgroundColor3 = T.accent,
			BorderSizePixel = 0,
			Visible = false,
		}, btn)
		corner(acc, 2)

		local label = txt({
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -18, 1, 0),
			Font = T.font,
			TextSize = 12,
			TextColor3 = T.sub,
			Text = name,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, btn)

		btn.accent = acc
		btn.label = label

		btn.MouseButton1Click:Connect(function()
			selectTab(name)
		end)
		btn.MouseEnter:Connect(function()
			if currentTab ~= name then tw(btn, 0.12, { BackgroundColor3 = T.card }) end
		end)
		btn.MouseLeave:Connect(function()
			if currentTab ~= name then tw(btn, 0.12, { BackgroundColor3 = T.side }) end
		end)

		tabs[name] = page
		tabButtons[name] = btn
		if currentTab == nil then selectTab(name) end

		return page
	end

	--==================== WIDGET HELPERS ====================
	local function row(parent, height, name)
		local f = new("Frame", {
			Size = UDim2.new(1, 0, 0, height),
			BackgroundColor3 = T.card,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, parent)
		corner(f, 8) stroke(f)
		if name and parent.__items then
			table.insert(parent.__items, { frame = f, key = string.lower(name) })
		end
		return f
	end

	local function rowLabel(parent, text)
		return txt({
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -70, 1, 0),
			Font = T.font,
			TextSize = 12,
			TextColor3 = T.text,
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, parent)
	end

	--==================== SECTION ====================
	function api:Section(parent, text)
		local f = txt({
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Font = T.fontB,
			TextSize = 11,
			TextColor3 = T.sub,
			Text = string.upper(text),
			TextXAlignment = Enum.TextXAlignment.Left,
		}, parent)
		new("UIPadding", { PaddingLeft = UDim.new(0, 4) }, f)
		return f
	end

	function api:Label(parent, text)
		local f = txt({
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Font = T.font,
			TextSize = 11,
			TextColor3 = T.sub,
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
		}, parent)
		return f
	end

	--==================== TOGGLE ====================
	function api:Toggle(parent, label, default, cb)
		local f = row(parent, 34, label)
		rowLabel(f, label)

		local track = new("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(34, 18),
			BackgroundColor3 = T.card2,
			BorderSizePixel = 0,
		}, f)
		corner(track, 9)

		local knob = new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = T.sub,
			BorderSizePixel = 0,
		}, track)
		corner(knob, 6)

		local state = default and true or false

		local function paint(anim)
			local pos = state and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
			local col = state and T.accent or T.card2
			local kcol = state and T.dark or T.sub
			if anim then
				tw(knob, 0.15, { Position = pos, BackgroundColor3 = kcol })
				tw(track, 0.15, { BackgroundColor3 = col })
			else
				knob.Position = pos
				knob.BackgroundColor3 = kcol
				track.BackgroundColor3 = col
			end
		end
		paint(false)

		local hit = new("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
		}, f)

		hit.MouseButton1Click:Connect(function()
			state = not state
			paint(true)
			if cb then
				task.spawn(cb, state)
			end
		end)

		return {
			Set = function(v)
				state = v and true or false
				paint(true)
			end,
			Get = function()
				return state
			end,
		}
	end

	--==================== SLIDER ====================
	function api:Slider(parent, label, min, max, default, cb, step)
		step = step or 1
		min, max = min or 0, max or 100
		local value = default or min

		local f = row(parent, 50, label)
		rowLabel(f, label)

		local valLbl = txt({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 9),
			Size = UDim2.fromOffset(70, 16),
			BackgroundTransparency = 1,
			Font = T.fontB,
			TextSize = 11,
			TextColor3 = T.accent,
			Text = tostring(value),
			TextXAlignment = Enum.TextXAlignment.Right,
		}, f)

		local track = new("Frame", {
			Position = UDim2.new(0, 12, 0, 36),
			Size = UDim2.new(1, -24, 0, 5),
			BackgroundColor3 = T.card2,
			BorderSizePixel = 0,
		}, f)
		corner(track, 3)

		local fill = new("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = T.accent,
			BorderSizePixel = 0,
		}, track)
		corner(fill, 3)

		local dotS = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(11, 11),
			BackgroundColor3 = T.text,
			BorderSizePixel = 0,
		}, track)
		corner(dotS, 6)
		stroke(dotS)

		local function paint()
			local a = (max > min) and ((value - min) / (max - min)) or 0
			fill.Size = UDim2.fromScale(a, 1)
			dotS.Position = UDim2.new(a, 0, 0.5, 0)
			valLbl.Text = tostring(value)
		end

		local function set(v, fire)
			v = math.clamp(tonumber(v) or min, min, max)
			if step > 0 then
				v = math.floor((v - min) / step + 0.5) * step + min
				v = math.clamp(v, min, max)
			end
			value = v
			paint()
			if fire and cb then
				task.spawn(cb, value)
			end
		end

		local dragging = false
		local hit = new("TextButton", {
			Position = UDim2.new(0, -8, 0, -12),
			Size = UDim2.new(1, 16, 0, 26),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
		}, track)

		local function updateFromMouse()
			local m = UIS:GetMouseLocation()
			local a = (m.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
			a = math.clamp(a, 0, 1)
			set(min + (max - min) * a, true)
		end

		hit.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				updateFromMouse()
			end
		end)
		UIS.InputChanged:Connect(function(i)
			if not dragging then return end
			if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
				updateFromMouse()
			end
		end)
		UIS.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)

		set(value, false)

		return {
			Set = function(v)
				set(v, false)
			end,
			Get = function()
				return value
			end,
		}
	end

	--==================== DROPDOWN ====================
	function api:Dropdown(parent, label, options, default, cb)
		options = options or {}
		local ITEM = 26
		local BASE = 34
		local open = false
		local value = default or options[1]

		local f = row(parent, BASE, label)
		rowLabel(f, label)

		local valLbl = txt({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -30, 0, 0),
			Size = UDim2.new(0, 120, 0, BASE),
			BackgroundTransparency = 1,
			Font = T.font,
			TextSize = 11,
			TextColor3 = T.sub,
			Text = tostring(value or ""),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)

		local arrow = txt({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0, BASE / 2),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Font = T.fontB,
			TextSize = 12,
			TextColor3 = T.sub,
			Text = "v",
		}, f)

		local holder = new("Frame", {
			Position = UDim2.new(0, 0, 0, BASE),
			Size = UDim2.new(1, 0, 0, #options * ITEM),
			BackgroundTransparency = 1,
		}, f)
		new("UIListLayout", { Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
		new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, holder)

		local buttons = {}
		for i, opt in ipairs(options) do
			local b = new("TextButton", {
				Size = UDim2.new(1, 0, 0, ITEM),
				BackgroundColor3 = T.card,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = T.font,
				TextSize = 11,
				TextColor3 = T.sub,
				Text = tostring(opt),
				TextXAlignment = Enum.TextXAlignment.Left,
			}, holder)
			new("UIPadding", { PaddingLeft = UDim.new(0, 6) }, b)
			corner(b, 5)
			b.MouseEnter:Connect(function() tw(b, 0.1, { BackgroundColor3 = T.card2, TextColor3 = T.text }) end)
			b.MouseLeave:Connect(function() tw(b, 0.1, { BackgroundColor3 = T.card, TextColor3 = T.sub }) end)
			b.MouseButton1Click:Connect(function()
				value = opt
				valLbl.Text = tostring(opt)
				open = false
				tw(f, 0.18, { Size = UDim2.new(1, 0, 0, BASE) })
				arrow.Text = "v"
				if cb then
					task.spawn(cb, opt)
				end
			end)
			buttons[i] = b
		end

		local hit = new("TextButton", {
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, BASE),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
		}, f)

		hit.MouseButton1Click:Connect(function()
			open = not open
			tw(f, 0.18, { Size = UDim2.new(1, 0, 0, BASE + (open and (#options * ITEM + 6) or 0)) })
			arrow.Text = open and "^" or "v"
		end)

		return {
			Set = function(v)
				value = v
				valLbl.Text = tostring(v)
			end,
			Get = function()
				return value
			end,
		}
	end

	--==================== KEYBIND ====================
	function api:Keybind(parent, label, default, cb)
		local f = row(parent, 34, label)
		rowLabel(f, label)

		local waiting = false
		local key = default or Enum.KeyCode.Unknown

		local btn = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(64, 22),
			BackgroundColor3 = T.card2,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = T.fontB,
			TextSize = 11,
			TextColor3 = T.text,
			Text = tostring(key):gsub("Enum.KeyCode.", ""),
		}, f)
		corner(btn, 6) stroke(btn)

		btn.MouseButton1Click:Connect(function()
			waiting = true
			btn.Text = "..."
			btn.TextColor3 = T.accent
		end)

		UIS.InputBegan:Connect(function(i, gp)
			if not waiting then return end
			if gp then return end
			if i.UserInputType == Enum.UserInputType.Keyboard then
				waiting = false
				key = i.KeyCode
				btn.Text = tostring(key):gsub("Enum.KeyCode.", "")
				btn.TextColor3 = T.text
				if cb then
					task.spawn(cb, key)
				end
			end
		end)

		return {
			Set = function(k)
				key = k
				btn.Text = tostring(k):gsub("Enum.KeyCode.", "")
			end,
			Get = function()
				return key
			end,
		}
	end

	--==================== TEXTBOX ====================
	function api:Textbox(parent, label, placeholder, default, cb)
		local f = row(parent, 58, label)

		txt({
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 6),
			Size = UDim2.new(1, -24, 0, 16),
			Font = T.font,
			TextSize = 11,
			TextColor3 = T.text,
			Text = label,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, f)

		local boxWrap = new("Frame", {
			Position = UDim2.new(0, 12, 0, 26),
			Size = UDim2.new(1, -24, 0, 24),
			BackgroundColor3 = T.card2,
			BorderSizePixel = 0,
		}, f)
		corner(boxWrap, 6)

		local box = new("TextBox", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 8, 0, 0),
			Size = UDim2.new(1, -16, 1, 0),
			Font = T.font,
			TextSize = 11,
			TextColor3 = T.text,
			Text = default or "",
			PlaceholderText = placeholder or "",
			PlaceholderColor3 = T.sub,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
		}, boxWrap)

		box.FocusLost:Connect(function()
			if cb then
				task.spawn(cb, box.Text)
			end
		end)

		return {
			Set = function(v)
				box.Text = tostring(v)
			end,
			Get = function()
				return box.Text
			end,
		}
	end

	--==================== BUTTON ====================
	function api:Button(parent, label, cb)
		local f = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundColor3 = T.card,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = T.fontB,
			TextSize = 12,
			TextColor3 = T.text,
			Text = label,
		}, parent)
		corner(f, 8) stroke(f)
		if parent.__items then
			table.insert(parent.__items, { frame = f, key = string.lower(label) })
		end

		f.MouseEnter:Connect(function() tw(f, 0.12, { BackgroundColor3 = T.card2 }) end)
		f.MouseLeave:Connect(function() tw(f, 0.12, { BackgroundColor3 = T.card }) end)
		f.MouseButton1Click:Connect(function()
			if cb then
				task.spawn(cb)
			end
		end)

		return f
	end

	--==================== NOTIFY ====================
	local notifHolder = new("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -14, 1, -14),
		Size = UDim2.fromOffset(270, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, gui)
	new("UIListLayout", {
		Padding = UDim.new(0, 6),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, notifHolder)

	function api:Notify(title, text, dur)
		local card = new("Frame", {
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundColor3 = T.card,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
		}, notifHolder)
		corner(card, 8) stroke(card)

		local acc = new("Frame", {
			Position = UDim2.new(0, 0, 0, 8),
			Size = UDim2.fromOffset(3, 30),
			BackgroundColor3 = T.accent,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
		}, card)
		corner(acc, 2)

		local t1 = txt({
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 7),
			Size = UDim2.new(1, -20, 0, 16),
			Font = T.fontB,
			TextSize = 12,
			TextColor3 = T.text,
			Text = title,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = 1,
		}, card)

		local t2 = txt({
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 23),
			Size = UDim2.new(1, -20, 0, 16),
			Font = T.font,
			TextSize = 11,
			TextColor3 = T.sub,
			Text = text or "",
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextTransparency = 1,
		}, card)

		tw(card, 0.2, { BackgroundTransparency = 0 })
		tw(acc, 0.2, { BackgroundTransparency = 0 })
		tw(t1, 0.2, { TextTransparency = 0 })
		tw(t2, 0.2, { TextTransparency = 0 })

		task.delay(dur or 3, function()
			if not card.Parent then return end
			tw(card, 0.2, { BackgroundTransparency = 1 })
			tw(acc, 0.2, { BackgroundTransparency = 1 })
			tw(t1, 0.2, { TextTransparency = 1 })
			tw(t2, 0.2, { TextTransparency = 1 })
			task.wait(0.22)
			card:Destroy()
		end)
	end

	--==================== DRAG ====================
	local dragging, dragStart, startPos = false, nil, nil
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = i.Position
			startPos = win.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not dragging then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - dragStart
			win.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	--==================== MINIMIZE / CLOSE ====================
	local function setBodyVisible(v)
		side.Visible = v
		searchWrap.Visible = v
		pageHolder.Visible = v
	end

	minBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		if minimized then
			setBodyVisible(false)
			tw(win, 0.2, { Size = UDim2.fromOffset(W, BAR) })
			minBtn.Text = "+"
		else
			tw(win, 0.2, { Size = UDim2.fromOffset(W, H) })
			task.delay(0.06, function()
				setBodyVisible(true)
			end)
			minBtn.Text = "-"
		end
	end)

	closeBtn.MouseButton1Click:Connect(function()
		gui:Destroy()
	end)

	--==================== SEARCH BIND ====================
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		if not currentTab then return end
		local page = tabs[currentTab]
		if not page then return end
		local q = string.lower(searchBox.Text)
		for _, item in ipairs(page.__items) do
			if q == "" then
				item.frame.Visible = true
			else
				item.frame.Visible = string.find(item.key, q, 1, true) ~= nil
			end
		end
	end)

	--==================== TOGGLE KEY ====================
	UIS.InputBegan:Connect(function(i, gp)
		if gp then return end
		if UIS:GetFocusedTextBox() then return end
		if i.KeyCode == (opts.ToggleKey or Enum.KeyCode.RightControl) then
			win.Visible = not win.Visible
		end
	end)

	--==================== API MISC ====================
	function api:Select(name)
		if tabs[name] then selectTab(name) end
	end

	function api:Toggle(v)
		if v == nil then v = not win.Visible end
		win.Visible = v
		return v
	end

	function api:Destroy()
		gui:Destroy()
	end

	api.Gui = gui
	api.Window = win

	return api
end

if getgenv then
	getgenv().ZakaUI = ZakaUI
else
	_G.ZakaUI = ZakaUI
end

return ZakaUI