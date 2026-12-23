--[[
UI by pandora.lol
]]--

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Library = {}

local DefaultTheme = {
	Background  = Color3.fromRGB(15, 20, 25),
	Primary     = Color3.fromRGB(1, 33, 77),
	Secondary   = Color3.fromRGB(8, 52, 110),
	Accent      = Color3.fromRGB(0, 150, 255),
	Text        = Color3.fromRGB(255, 255, 255),
	SubText     = Color3.fromRGB(170, 190, 215),
	Font        = Enum.Font.Cartoon,
}

local function new(class, props, children)
	local inst = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else inst[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = inst end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or 3) })
end

local function tween(inst, props, time)
	local t = TweenService:Create(inst, TweenInfo.new(time or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

function Library:CreateWindow(cfg)
	cfg = cfg or {}
	local theme = {}
	for k, v in pairs(DefaultTheme) do theme[k] = v end
	for k, v in pairs(cfg.Theme or {}) do theme[k] = v end

	local name      = cfg.Name or "Pendora Hub"
	local size      = cfg.Size or UDim2.fromOffset(460, 300)
	local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightControl

	local connections = {}
	local function connect(signal, fn)
		local c = signal:Connect(fn)
		table.insert(connections, c)
		return c
	end

	local gui = new("ScreenGui", {
		Name = "PendoraLib",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 100,
	})
	local ok = pcall(function()
		gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if not ok or not gui.Parent then
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end

	local main = new("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = size,
		BackgroundColor3 = theme.Background,
		BorderSizePixel = 0,
		Active = true,
		ClipsDescendants = true,
		Parent = gui,
	}, { corner(5) })

	local topbar = new("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, 27),
		BackgroundColor3 = theme.Primary,
		BorderSizePixel = 0,
		Parent = main,
	}, { corner(3) })

	new("TextLabel", {
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -70, 1, 0),
		BackgroundTransparency = 1,
		Font = theme.Font,
		Text = name,
		TextColor3 = theme.Text,
		TextSize = 19,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = topbar,
	})

	local minimizeBtn = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -28, 0, 0),
		Size = UDim2.fromOffset(25, 27),
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		Text = "-",
		TextColor3 = theme.Accent,
		TextSize = 24,
		Parent = topbar,
	})
	local closeBtn = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -3, 0, 0),
		Size = UDim2.fromOffset(25, 27),
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		Text = "X",
		TextColor3 = theme.Accent,
		TextSize = 17,
		Parent = topbar,
	})

	local body = new("Frame", {
		Name = "Body",
		Position = UDim2.new(0, 0, 0, 27),
		Size = UDim2.new(1, 0, 1, -27),
		BackgroundTransparency = 1,
		Parent = main,
	})

	local sidebar = new("Frame", {
		Position = UDim2.new(0, 6, 0, 6),
		Size = UDim2.new(0, 96, 1, -12),
		BackgroundColor3 = theme.Primary,
		BorderSizePixel = 0,
		Parent = body,
	}, { corner(3) })

	local tabList = new("ScrollingFrame", {
		Position = UDim2.new(0, 0, 0, 4),
		Size = UDim2.new(1, 0, 1, -8),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = sidebar,
	}, {
		new("UIListLayout", { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center }),
	})

	local content = new("Frame", {
		Position = UDim2.new(0, 108, 0, 6),
		Size = UDim2.new(1, -114, 1, -12),
		BackgroundColor3 = theme.Primary,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = body,
	}, { corner(5) })

	do
		local dragging, dragStart, startPos
		connect(topbar.InputBegan, function(input)
			if isPress(input) then
				dragging, dragStart, startPos = true, input.Position, main.Position
			end
		end)
		connect(UserInputService.InputChanged, function(input)
			if dragging and isMove(input) then
				local d = input.Position - dragStart
				main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if isPress(input) then dragging = false end
		end)
	end

	local minimized = false
	connect(minimizeBtn.MouseButton1Click, function()
		minimized = not minimized
		if minimized then
			body.Visible = false
			tween(main, { Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 27) }, 0.2)
		else
			tween(main, { Size = size }, 0.2)
			task.delay(0.1, function() if not minimized then body.Visible = true end end)
		end
	end)

	local Window = {}

	function Window:Destroy()
		for _, c in ipairs(connections) do c:Disconnect() end
		gui:Destroy()
	end
	connect(closeBtn.MouseButton1Click, function() Window:Destroy() end)

	connect(UserInputService.InputBegan, function(input, processed)
		if not processed and input.KeyCode == toggleKey then
			gui.Enabled = not gui.Enabled
		end
	end)

	local notifHolder = new("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -12, 1, -12),
		Size = UDim2.fromOffset(240, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gui,
	}, {
		new("UIListLayout", {
			Padding = UDim.new(0, 6),
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	function Window:Notify(opts)
		opts = opts or {}
		local n = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = theme.Primary,
			BorderSizePixel = 0,
			Parent = notifHolder,
		}, {
			corner(4),
			new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
			new("UIListLayout", { Padding = UDim.new(0, 2) }),
			new("UIStroke", { Color = theme.Accent, Thickness = 1, Transparency = 0.4 }),
		})
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Font = theme.Font,
			Text = opts.Title or "Notification",
			TextColor3 = theme.Accent,
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 1,
			Parent = n,
		})
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = theme.Font,
			Text = opts.Content or "",
			TextColor3 = theme.Text,
			TextSize = 16,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
			Parent = n,
		})
		task.delay(opts.Duration or 4, function()
			if n and n.Parent then n:Destroy() end
		end)
	end

	local tabs, firstTab = {}, true

	function Window:CreateTab(tabName)
		local button = new("TextButton", {
			Size = UDim2.new(1, -12, 0, 25),
			BackgroundColor3 = theme.Secondary,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = theme.Font,
			Text = tabName or "Tab",
			TextColor3 = theme.Text,
			TextSize = 19,
			Parent = tabList,
		}, { corner(3) })

		local page = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = theme.Accent,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
			Parent = content,
		}, {
			new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }),
			new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 9) }),
		})

		local entry = { Button = button, Page = page }
		table.insert(tabs, entry)

		local function select()
			for _, t in ipairs(tabs) do
				t.Page.Visible = false
				tween(t.Button, { BackgroundColor3 = theme.Secondary }, 0.15)
			end
			page.Visible = true
			tween(button, { BackgroundColor3 = theme.Accent }, 0.15)
		end
		connect(button.MouseButton1Click, select)
		if firstTab then firstTab = false; select() end

		local Tab = {}

		local function element(height)
			return new("Frame", {
				Size = UDim2.new(1, 0, 0, height),
				BackgroundColor3 = theme.Background,
				BorderSizePixel = 0,
				Parent = page,
			}, { corner(3) })
		end

		local function nameLabel(parent, text, width)
			return new("TextLabel", {
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(width or 1, -20, 0, 32),
				BackgroundTransparency = 1,
				Font = theme.Font,
				Text = text or "",
				TextColor3 = theme.Text,
				TextSize = 18,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = parent,
			})
		end

		function Tab:CreateLabel(text)
			local f = element(28)
			local l = nameLabel(f, text)
			l.Size = UDim2.new(1, -20, 1, 0)
			l.TextColor3 = theme.SubText
			return { Set = function(_, t) l.Text = t end }
		end

		function Tab:CreateParagraph(opts)
			opts = opts or {}
			local f = new("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = theme.Background,
				BorderSizePixel = 0,
				Parent = page,
			}, {
				corner(3),
				new("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
				new("UIListLayout", { Padding = UDim.new(0, 2) }),
			})
			local title = new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				Font = theme.Font,
				Text = opts.Title or "",
				TextColor3 = theme.Accent,
				TextSize = 19,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 1,
				Parent = f,
			})
			local contentLbl = new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Font = theme.Font,
				Text = opts.Content or "",
				TextColor3 = theme.Text,
				TextSize = 16,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 2,
				Parent = f,
			})
			return {
				Set = function(_, o)
					if o.Title then title.Text = o.Title end
					if o.Content then contentLbl.Text = o.Content end
				end,
			}
		end

		function Tab:CreateButton(opts)
			opts = opts or {}
			local f = element(32)
			local b = new("TextButton", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Font = theme.Font,
				Text = opts.Name or "Button",
				TextColor3 = theme.Text,
				TextSize = 18,
				Parent = f,
			})
			connect(b.MouseEnter, function() tween(f, { BackgroundColor3 = theme.Primary }) end)
			connect(b.MouseLeave, function() tween(f, { BackgroundColor3 = theme.Background }) end)
			connect(b.MouseButton1Click, function()
				tween(f, { BackgroundColor3 = theme.Accent }, 0.08)
				task.delay(0.1, function() tween(f, { BackgroundColor3 = theme.Primary }) end)
				if opts.Callback then task.spawn(opts.Callback) end
			end)
			return { Set = function(_, t) b.Text = t end }
		end

		function Tab:CreateToggle(opts)
			opts = opts or {}
			local state = opts.CurrentValue == true
			local f = element(32)
			nameLabel(f, opts.Name or "Toggle", 1)

			local track = new("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(36, 18),
				BackgroundColor3 = state and theme.Accent or theme.Primary,
				BorderSizePixel = 0,
				Parent = f,
			}, { corner(9) })
			local knob = new("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				BackgroundColor3 = theme.Text,
				BorderSizePixel = 0,
				Parent = track,
			}, { corner(7) })

			local function render()
				tween(track, { BackgroundColor3 = state and theme.Accent or theme.Primary })
				tween(knob, { Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
			end
			local function set(v, silent)
				state = v
				render()
				if not silent and opts.Callback then task.spawn(opts.Callback, state) end
			end

			local click = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = f })
			connect(click.MouseButton1Click, function() set(not state) end)

			if state and opts.Callback then task.spawn(opts.Callback, state) end
			return { Set = function(_, v) set(v) end, Get = function() return state end }
		end

		function Tab:CreateSlider(opts)
			opts = opts or {}
			local min = opts.Range and opts.Range[1] or 0
			local max = opts.Range and opts.Range[2] or 100
			local inc = opts.Increment or 1
			local suffix = opts.Suffix and (" " .. opts.Suffix) or ""
			local value = math.clamp(opts.CurrentValue or min, min, max)

			local f = element(46)
			nameLabel(f, opts.Name or "Slider", 0.6).Size = UDim2.new(0.6, -10, 0, 28)
			local valLbl = new("TextLabel", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0, 0),
				Size = UDim2.new(0.4, -10, 0, 28),
				BackgroundTransparency = 1,
				Font = theme.Font,
				Text = "",
				TextColor3 = theme.SubText,
				TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = f,
			})
			local bar = new("Frame", {
				Position = UDim2.new(0, 10, 0, 31),
				Size = UDim2.new(1, -20, 0, 6),
				BackgroundColor3 = theme.Primary,
				BorderSizePixel = 0,
				Parent = f,
			}, { corner(3) })
			local fill = new("Frame", {
				Size = UDim2.fromScale(0, 1),
				BackgroundColor3 = theme.Accent,
				BorderSizePixel = 0,
				Parent = bar,
			}, { corner(3) })

			local function render()
				local alpha = (max == min) and 0 or (value - min) / (max - min)
				fill.Size = UDim2.fromScale(alpha, 1)
				valLbl.Text = tostring(value) .. suffix
			end
			local function set(v, silent)
				v = math.clamp(math.floor(v / inc + 0.5) * inc, min, max)
				v = tonumber(string.format("%.10g", v))
				if v == value and not silent then return end
				value = v
				render()
				if not silent and opts.Callback then task.spawn(opts.Callback, value) end
			end
			local function fromX(x)
				local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
				set(min + (max - min) * rel)
			end

			local dragging = false
			local hit = new("TextButton", {
				Position = UDim2.new(0, 0, 0, 24),
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				Text = "",
				Parent = f,
			})
			connect(hit.InputBegan, function(input)
				if isPress(input) then dragging = true; fromX(input.Position.X) end
			end)
			connect(UserInputService.InputChanged, function(input)
				if dragging and isMove(input) then fromX(input.Position.X) end
			end)
			connect(UserInputService.InputEnded, function(input)
				if isPress(input) then dragging = false end
			end)

			render()
			return { Set = function(_, v) set(v) end, Get = function() return value end }
		end

		function Tab:CreateInput(opts)
			opts = opts or {}
			local f = element(32)
			nameLabel(f, opts.Name or "Input", 0.5).Size = UDim2.new(0.5, -10, 1, 0)
			local box = new("TextBox", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.new(0.5, -12, 0, 22),
				BackgroundColor3 = theme.Primary,
				BorderSizePixel = 0,
				ClearTextOnFocus = opts.ClearOnFocus == true,
				Font = theme.Font,
				PlaceholderText = opts.PlaceholderText or "Type here...",
				PlaceholderColor3 = theme.SubText,
				Text = "",
				TextColor3 = theme.Text,
				TextSize = 16,
				Parent = f,
			}, { corner(3) })
			connect(box.FocusLost, function(enter)
				if opts.Callback then task.spawn(opts.Callback, box.Text, enter) end
			end)
			return { Set = function(_, t) box.Text = t end, Get = function() return box.Text end }
		end

		function Tab:CreateDropdown(opts)
			opts = opts or {}
			local options = opts.Options or {}
			local current = opts.CurrentOption
			local open = false
			local listHeight = math.min(#options * 26 + 4, 134)

			local f = element(32)
			f.ClipsDescendants = true
			nameLabel(f, opts.Name or "Dropdown", 0.5).Size = UDim2.new(0.5, -10, 0, 32)

			local header = new("TextButton", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 5),
				Size = UDim2.new(0.5, -12, 0, 22),
				BackgroundColor3 = theme.Primary,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = theme.Font,
				Text = tostring(current or "Select..."),
				TextColor3 = theme.Text,
				TextSize = 16,
				Parent = f,
			}, { corner(3) })

			local list = new("ScrollingFrame", {
				Position = UDim2.new(0, 8, 0, 34),
				Size = UDim2.new(1, -16, 0, listHeight),
				BackgroundColor3 = theme.Primary,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = theme.Accent,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				Parent = f,
			}, {
				corner(3),
				new("UIListLayout", { Padding = UDim.new(0, 2) }),
				new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }),
			})

			local function choose(opt)
				current = opt
				header.Text = tostring(opt)
				open = false
				tween(f, { Size = UDim2.new(1, 0, 0, 32) })
				if opts.Callback then task.spawn(opts.Callback, opt) end
			end

			local function build(newOptions)
				for _, c in ipairs(list:GetChildren()) do
					if c:IsA("TextButton") then c:Destroy() end
				end
				options = newOptions
				listHeight = math.min(#options * 26 + 4, 134)
				list.Size = UDim2.new(1, -16, 0, listHeight)
				for _, opt in ipairs(options) do
					local b = new("TextButton", {
						Size = UDim2.new(1, -4, 0, 24),
						BackgroundColor3 = theme.Secondary,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						AutoButtonColor = false,
						Font = theme.Font,
						Text = tostring(opt),
						TextColor3 = theme.Text,
						TextSize = 16,
						Parent = list,
					}, { corner(3) })
					connect(b.MouseEnter, function() tween(b, { BackgroundTransparency = 0 }, 0.1) end)
					connect(b.MouseLeave, function() tween(b, { BackgroundTransparency = 1 }, 0.1) end)
					connect(b.MouseButton1Click, function() choose(opt) end)
				end
			end
			build(options)

			connect(header.MouseButton1Click, function()
				open = not open
				tween(f, { Size = UDim2.new(1, 0, 0, open and (32 + listHeight + 8) or 32) })
			end)

			return {
				Set = function(_, opt) choose(opt) end,
				Get = function() return current end,
				Refresh = function(_, newOptions) build(newOptions) end,
			}
		end

		return Tab
	end

	return Window
end

-- ============================================================
-- PENDORA HUB
-- ============================================================
local Window = Library:CreateWindow({ Name = "Pendora Hub" })

local Main    = Window:CreateTab("Main")
local Scripts = Window:CreateTab("Scripts")
local FE      = Window:CreateTab("FE")
local NSFW    = Window:CreateTab("NSFW")   

-- ============================================================
-- MAIN / DISCLAIMER
-- ============================================================
Main:CreateLabel("Disclaimer")
Main:CreateLabel("By using any of these u can get banned!")
Main:CreateLabel("Credits to @voiderthedestroyer")
Main:CreateLabel("Credits to @pandora.lol")
Main:CreateLabel("Neko scripts by pandora.lol")

-- ============================================================
-- SCRIPTS TAB
-- ============================================================
Scripts:CreateButton({
    Name = "John Doe",
    Callback = function()
        loadstring("https://pastefy.app/VWrARdaV/raw")()
    end
})

Scripts:CreateButton({
    Name = "R6",
    Callback = function()
        loadstring(game:HttpGet("https://pastefy.app/2rQexL60/raw"))()
    end
})

Scripts:CreateButton({
    Name = "Devoyance V4",
    Callback = function()
        loadstring(game:HttpGet("https://pastefy.app/GQfadoGF/raw"))()
    end
})

Scripts:CreateButton({
    Name = "iPhone morph",
    Callback = function()
        local player = game.Players.LocalPlayer.Name
        local pchar = game.Workspace[player]
        local phone = Instance.new("SpecialMesh", pchar.Torso)
        phone.MeshType = "FileMesh"
        phone.MeshId = "http://www.roblox.com/asset/?id=430345282"
        phone.TextureId = "http://www.roblox.com/asset/?id=430345284"
        phone.Scale = Vector3.new(1, 1, 1)
        pchar.Head.Transparency = 1
        pchar["Left Arm"].Transparency = 1
        pchar["Right Arm"].Transparency = 1
        pchar["Left Leg"].Transparency = 1
        pchar["Right Leg"].Transparency = 1
        pchar.Head.face:Destroy()
        for i, v in pairs(game.Workspace[player]:GetChildren()) do
            if v:IsA("Accessory") then
                v:Destroy()
            end
        end
    end
})

Scripts:CreateButton({
    Name = "View Knife (CS:GO)",
    Callback = function()
        --[[
        WARNING: Heads up! This script has not been verified by ScriptBlox. Use at your own risk!
        ]]
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local UserInputService = game:GetService("UserInputService")

        local LocalPlayer = Players.LocalPlayer

        local CAMERA_OFFSET = CFrame.new(0, 0, -0.5)
        local DAMAGE = 25
        local SLASH_DECAL_ID = "rbxassetid://83381804618917"
        local MARK_LIFETIME = 10

        local SOUND_IDS = {
            Equip = "rbxassetid://9118829454",
            Swing = "rbxassetid://5789211405",
            Inspect = "rbxassetid://9116542403",
            SurfaceHit = "rbxassetid://103868854357784",
            Hit1 = "rbxassetid://136898766169823",
            Hit2 = "rbxassetid://86286142544433",
            Hit3 = "rbxassetid://133951524018082",
            Hit4 = "rbxassetid://111670668616468",
            Hit5 = "rbxassetid://135119591308242",
            Hit6 = "rbxassetid://120369547849136",
            Hit7 = "rbxassetid://114947970703916",
            Hit8 = "rbxassetid://94957229024343",
            Hit9 = "rbxassetid://102058939670226",
            Hit10 = "rbxassetid://120453648257978",
        }

        local ANIM_TO_SOUND = {
            Equip = "Equip",
            Fire = "Swing",
            Fire2 = "Swing",
            Inspect = "Equip",
        }

        local PART_DEFS = {
            {
                name = "HumanoidRootPart",
                size = Vector3.new(2, 1, 1),
                color = Color3.new(1, 0.8, 0.6),
                material = Enum.Material.Plastic,
                transparency = 0.6,
                cframe = { -99.63922, 3.63746, -48.40910, -0.000000, 0.000003, 0.999997, -0.000002, 0.999998, 0.000003, -1.000000, 0.000002, 0.000000 },
                mesh = { meshType = Enum.MeshType.Head, scale = Vector3.new(1.25, 1.25, 1.25) },
                decal = { texture = "rbxassetid://357548395", face = Enum.NormalId.Front },
                perspective = true,
            },
            {
                name = "Right Arm",
                size = Vector3.new(1, 4.6243, 1),
                color = Color3.new(1, 0.8, 0.6),
                material = Enum.Material.Plastic,
                transparency = 0,
                cframe = { -101.44187, 1.77798, -49.58276, 0.615672, 0.786653, -0.046030, 0.755932, -0.606098, -0.247405, -0.222518, 0.117523, -0.967819 },
                mesh = { meshType = Enum.MeshType.FileMesh, meshId = "rbxasset://fonts/rightarm.mesh", scale = Vector3.new(1, 1.2331, 1) },
            },
            {
                name = "Left Arm",
                size = Vector3.new(1, 4.6585, 1),
                color = Color3.new(1, 0.8, 0.6),
                material = Enum.Material.Plastic,
                transparency = 0,
                cframe = { -101.22319, 1.93172, -46.73466, -0.374233, 0.836392, -0.400490, -0.919956, -0.389215, 0.046783, -0.116752, 0.385942, 0.915105 },
                mesh = { meshType = Enum.MeshType.FileMesh, meshId = "rbxasset://fonts/rightarm.mesh", scale = Vector3.new(1, 1.1646, 1) },
            },
            {
                name = "Handle",
                size = Vector3.new(0.2260, 0.4536, 1.5399),
                color = Color3.new(0.6392, 0.6353, 0.6471),
                material = Enum.Material.Fabric,
                transparency = 0,
                cframe = { -102.48743, 2.34526, -49.81697, -0.418391, 0.863388, -0.281966, -0.884291, -0.316357, 0.343429, 0.207308, 0.393029, 0.895852 },
                mesh = { meshType = Enum.MeshType.FileMesh, meshId = "rbxassetid://436609310", textureId = "rbxassetid://540165364", scale = Vector3.new(0.0026, 0.0029, 0.0026) },
            },
            {
                name = "Blade",
                size = Vector3.new(0.2260, 0.4536, 1.5399),
                color = Color3.new(0.6392, 0.6353, 0.6471),
                material = Enum.Material.Metal,
                transparency = 0,
                cframe = { -102.95852, 2.86399, -48.51882, -0.418385, 0.863394, -0.281957, -0.884292, -0.316352, 0.343432, 0.207316, 0.393020, 0.895854 },
                mesh = { meshType = Enum.MeshType.FileMesh, meshId = "rbxassetid://436609362", textureId = "rbxassetid://540165364", scale = Vector3.new(0.0026, 0.0029, 0.0026) },
            },
            {
                name = "Bite",
                size = Vector3.new(0.2260, 0.4203, 1.4270),
                color = Color3.new(0.6392, 0.6353, 0.6471),
                material = Enum.Material.Fabric,
                transparency = 0,
                cframe = { -102.63551, 2.41523, -49.80142, -0.418379, 0.863400, -0.281948, -0.884293, -0.316347, 0.343434, 0.207325, 0.393012, 0.895856 },
                mesh = { meshType = Enum.MeshType.FileMesh, meshId = "rbxassetid://436609237", textureId = "rbxassetid://540165364", scale = Vector3.new(0.0024, 0.0027, 0.0024) },
            },
        }

        local MOTOR_DEFS = {
            {
                part0 = "HumanoidRootPart", part1 = "Right Arm",
                c0 = { 1.146528, -1.999355, -1.621095, 0.222520, -0.117524, 0.967819, 0.755932, -0.606101, -0.247403, 0.615672, 0.786657, -0.046029 },
                c1 = { 0.000000, 0.437140, 0.000004, 1.000000, 0.000000, -0.000000, -0.000000, 1.000000, 0.000000, 0.000000, -0.000000, 1.000000 },
            },
            {
                part0 = "HumanoidRootPart", part1 = "Left Arm",
                c0 = { -1.801514, -1.833888, -1.308591, 0.116754, -0.385944, -0.915104, -0.919955, -0.389222, 0.046781, -0.374234, 0.836393, -0.400494 },
                c1 = { 0.000000, 0.329239, -0.000004, 1.000000, 0.000004, 0.000002, -0.000004, 1.000000, -0.000002, -0.000002, 0.000002, 1.000000 },
            },
            {
                part0 = "Right Arm", part1 = "Handle",
                c0 = { -0.162774, -1.193855, 0.134455, -0.972186, 0.204962, -0.113336, 0.231205, 0.917130, -0.324681, 0.037397, -0.341854, -0.939009 },
                c1 = { 0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 1.000000 },
            },
            {
                part0 = "Handle", part1 = "Blade",
                c0 = { 0.007524, 0.107367, 0.816670, 1.000000, 0.000003, 0.000002, -0.000003, 1.000000, -0.000003, -0.000002, 0.000003, 1.000000 },
                c1 = { 0.000006, 0.168007, -0.657263, 1.000000, 0.000012, 0.000007, -0.000012, 1.000000, -0.000010, -0.000007, 0.000010, 1.000000 },
            },
            {
                part0 = "Blade", part1 = "Bite",
                c0 = { -0.004219, 0.010192, -0.640473, 1.000000, 0.000003, 0.000002, -0.000003, 1.000000, -0.000003, -0.000002, 0.000003, 1.000000 },
                c1 = { -0.000001, 0.093412, 0.753747, 1.000000, 0.000012, 0.000007, -0.000012, 1.000000, -0.000010, -0.000007, 0.000010, 1.000000 },
            },
        }

        local ANIM_DATA = {
            ["Equip"] = { loop = false, priority = 1, tracks = {
                ["Bite"] = {
                    { 0.000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -1.0000, -0.0020, 0.0000, 0.0020, -1.0000 },
                    { 0.150, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -1.0000, -0.0020, 0.0000, 0.0020, -1.0000 },
                    { 0.200, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -0.7425, 0.6698, 0.0000, -0.6698, -0.7425 },
                    { 0.250, 0.0000, -0.0000, 0.0000, 1.0000, 0.0000, -0.0000, 0.0000, -0.1946, 0.9809, 0.0000, -0.9809, -0.1946 },
                    { 0.300, 0.0000, -0.0000, 0.0000, 1.0000, 0.0000, -0.0000, 0.0000, -0.1946, 0.9809, 0.0000, -0.9809, -0.1946 },
                    { 0.400, 0.0000, -0.0000, 0.0000, 1.0000, 0.0000, -0.0000, 0.0000, 0.3455, 0.9384, 0.0000, -0.9384, 0.3455 },
                    { 0.450, 0.0000, -0.0000, 0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9996, 0.0269, 0.0000, -0.0269, 0.9996 },
                    { 0.650, 0.0000, -0.0000, 0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9996, 0.0269, 0.0000, -0.0269, 0.9996 },
                    { 0.750, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Right Arm"] = {
                    { 0.000, -0.3274, 0.2457, 1.2359, -0.1629, -0.0173, -0.9865, -0.8671, 0.4795, 0.1348, 0.4707, 0.8774, -0.0931 },
                    { 0.050, -0.3211, 0.2407, 1.2338, -0.1706, -0.0117, -0.9853, -0.8645, 0.4816, 0.1440, 0.4728, 0.8763, -0.0923 },
                    { 0.100, -0.2772, 0.1451, 1.2121, -0.2078, 0.0158, -0.9780, -0.8506, 0.4908, 0.1886, 0.4830, 0.8711, -0.0885 },
                    { 0.150, -0.0776, -0.2386, 1.1197, -0.3421, 0.1238, -0.9315, -0.7811, 0.5136, 0.3551, 0.5223, 0.8491, -0.0790 },
                    { 0.200, -0.1553, -1.0196, 1.0427, -0.5143, 0.2886, -0.8076, -0.6317, 0.5094, 0.5843, 0.5800, 0.8107, -0.0797 },
                    { 0.250, -0.1434, -1.1477, 1.0244, -0.6002, 0.3905, -0.6981, -0.5123, 0.4826, 0.7104, 0.6143, 0.7840, -0.0895 },
                    { 0.300, -0.1187, -0.9615, 0.6437, -0.2824, 0.5332, -0.7974, -0.3576, 0.7129, 0.6033, 0.8901, 0.4556, -0.0107 },
                    { 0.400, -0.1483, -0.9034, 0.4109, 0.4595, 0.5470, -0.6997, -0.3688, 0.8342, 0.4100, 0.8080, 0.0697, 0.5851 },
                    { 0.450, -0.1421, -0.8083, 0.4210, 0.6372, 0.4859, -0.5982, -0.4397, 0.8667, 0.2357, 0.6330, 0.1128, 0.7659 },
                    { 0.550, -0.0379, -0.2156, 0.1123, 0.9726, 0.1415, -0.1845, -0.1380, 0.9899, 0.0317, 0.1872, -0.0054, 0.9823 },
                    { 0.600, -0.0189, -0.1078, 0.0561, 0.9931, 0.0708, -0.0932, -0.0699, 0.9975, 0.0126, 0.0939, -0.0060, 0.9956 },
                    { 0.650, -0.0047, -0.0269, 0.0140, 0.9996, 0.0177, -0.0234, -0.0176, 0.9998, 0.0025, 0.0235, -0.0021, 0.9997 },
                    { 0.750, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Left Arm"] = {
                    { 0.000, 1.3554, 0.7172, -0.1295, 0.5684, -0.6256, 0.5344, 0.8210, 0.4730, -0.3197, -0.0528, 0.6204, 0.7825 },
                    { 0.150, 1.3554, 0.7172, -0.1295, 0.5684, -0.6256, 0.5344, 0.8210, 0.4730, -0.3197, -0.0528, 0.6204, 0.7825 },
                    { 0.200, 1.3554, 0.7172, -0.1295, 0.5684, -0.6256, 0.5344, 0.8210, 0.4730, -0.3197, -0.0528, 0.6204, 0.7825 },
                    { 0.300, 0.5572, 0.3242, -0.0656, 0.7824, -0.5966, 0.1784, 0.6194, 0.7160, -0.3221, 0.0644, 0.3626, 0.9297 },
                    { 0.400, 0.0925, 0.0874, 0.0129, 0.9278, -0.3542, -0.1171, 0.3239, 0.9206, -0.2180, 0.1850, 0.1644, 0.9689 },
                    { 0.550, 0.0103, 0.0097, 0.0014, 0.9991, -0.0390, -0.0169, 0.0387, 0.9990, -0.0222, 0.0177, 0.0216, 0.9996 },
                    { 0.700, 0.0023, 0.0022, 0.0003, 1.0000, -0.0086, -0.0038, 0.0086, 1.0000, -0.0049, 0.0039, 0.0049, 1.0000 },
                    { 0.800, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Handle"] = {
                    { 0.000, 0.2287, -0.1140, 0.2385, 0.1405, 0.9360, -0.3227, -0.9786, 0.1807, 0.0980, 0.1500, 0.3020, 0.9414 },
                    { 0.150, 0.2287, -0.1140, 0.2385, 0.1405, 0.9360, -0.3227, -0.9786, 0.1807, 0.0980, 0.1500, 0.3020, 0.9414 },
                    { 0.200, 0.2287, -0.1583, 0.2396, 0.3611, 0.8749, -0.3227, -0.9067, 0.4103, 0.0980, 0.2181, 0.2572, 0.9414 },
                    { 0.250, 0.2287, -0.1583, 0.2396, 0.3611, 0.8603, -0.3599, -0.9067, 0.4141, 0.0803, 0.2181, 0.2973, 0.9295 },
                    { 0.300, 0.2540, -0.1800, 0.2394, 0.7537, 0.5984, -0.2718, -0.6463, 0.7500, -0.1409, 0.1196, 0.2819, 0.9520 },
                    { 0.400, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.450, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.650, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.750, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Blade"] = {
                    { 0.000, 0.0000, -0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -0.9961, 0.0885, 0.0000, -0.0885, -0.9961 },
                    { 0.150, 0.0000, -0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -0.9961, 0.0885, 0.0000, -0.0885, -0.9961 },
                    { 0.200, 0.0000, -0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -0.9961, 0.0885, 0.0000, -0.0885, -0.9961 },
                    { 0.250, 0.0000, -0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -0.9961, 0.0885, 0.0000, -0.0885, -0.9961 },
                    { 0.300, 0.0000, -0.0000, -0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -0.7695, 0.6386, 0.0000, -0.6386, -0.7695 },
                    { 0.400, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, -0.0000, 0.0000, 0.2452, 0.9695, 0.0000, -0.9695, 0.2452 },
                    { 0.450, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9246, 0.3809, 0.0000, -0.3809, 0.9246 },
                    { 0.650, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.750, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
            } },
            ["Idle"] = { loop = true, priority = 0, tracks = {
                ["Handle"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 2.050, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Right Arm"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 1.000, 0.0030, -0.0024, -0.0010, 1.0000, -0.0005, -0.0099, 0.0006, 1.0000, 0.0078, 0.0099, -0.0078, 0.9999 },
                    { 2.050, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Left Arm"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 1.000, 0.0059, 0.0025, -0.0003, 0.9997, 0.0105, 0.0223, -0.0108, 0.9999, 0.0098, -0.0222, -0.0101, 0.9997 },
                    { 2.050, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
            } },
            ["Inspect"] = { loop = false, priority = 1, tracks = {
                ["Bite"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.150, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.200, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, -0.0000, 0.0000, 0.3903, 0.9207, 0.0000, -0.9207, 0.3903 },
                    { 0.250, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, -0.0000, 0.0000, -0.0894, 0.9960, 0.0000, -0.9960, -0.0894 },
                    { 0.300, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 0.350, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 0.400, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 0.450, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 0.500, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 0.600, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 0.700, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 0.750, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 0.850, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 0.900, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 1.000, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 1.100, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, 0.0000, 0.0000, -0.5367, 0.8438, 0.0000, -0.8438, -0.5367 },
                    { 1.200, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, -0.0000, -0.0000, 0.6898, 0.7240, 0.0000, -0.7240, 0.6898 },
                    { 1.250, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, -0.0000, -0.0000, 0.6898, 0.7240, 0.0000, -0.7240, 0.6898 },
                    { 1.300, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, -0.0000, -0.0000, 0.6898, 0.7240, 0.0000, -0.7240, 0.6898 },
                    { 1.350, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, -0.0000, -0.0000, 0.6898, 0.7240, 0.0000, -0.7240, 0.6898 },
                    { 1.400, -0.0000, 0.0000, 0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9090, 0.4169, 0.0000, -0.4169, 0.9090 },
                    { 1.450, -0.0000, -0.0000, -0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9019, 0.4319, 0.0000, -0.4319, 0.9019 },
                    { 1.500, -0.0000, 0.0002, 0.0010, 1.0000, 0.0000, -0.0000, -0.0000, 0.8612, 0.5083, 0.0000, -0.5083, 0.8612 },
                    { 1.600, -0.0000, 0.0059, 0.0076, 1.0000, -0.0000, -0.0000, 0.0000, 0.8611, 0.5085, 0.0000, -0.5085, 0.8611 },
                    { 1.750, -0.0000, 0.0152, 0.0243, 1.0000, 0.0000, -0.0000, -0.0000, 0.9450, 0.3270, 0.0000, -0.3270, 0.9450 },
                    { 1.850, -0.0000, 0.0044, 0.0078, 1.0000, 0.0000, -0.0000, -0.0000, 0.9772, 0.2124, 0.0000, -0.2124, 0.9772 },
                    { 1.900, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9848, 0.1734, 0.0000, -0.1734, 0.9848 },
                    { 1.950, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9848, 0.1734, 0.0000, -0.1734, 0.9848 },
                    { 2.000, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9848, 0.1734, 0.0000, -0.1734, 0.9848 },
                    { 2.200, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9557, 0.2944, 0.0000, -0.2944, 0.9557 },
                    { 2.250, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9321, 0.3623, 0.0000, -0.3623, 0.9321 },
                    { 2.400, -0.0000, 0.0479, 0.0394, 1.0000, 0.0000, -0.0000, -0.0000, 0.8158, 0.5784, 0.0000, -0.5784, 0.8158 },
                    { 2.450, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, -0.0000, 0.0000, 0.2740, 0.9617, 0.0000, -0.9617, 0.2740 },
                    { 2.500, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -0.9601, 0.2798, 0.0000, -0.2798, -0.9601 },
                    { 2.550, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, -0.9923, 0.1240, 0.0000, -0.1240, -0.9923 },
                    { 2.700, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, -0.0000, 0.0000, 0.2296, 0.9733, 0.0000, -0.9733, 0.2296 },
                    { 2.750, 0.0000, 0.0000, -0.0000, 1.0000, 0.0000, -0.0000, -0.0000, 0.9968, 0.0794, 0.0000, -0.0794, 0.9968 },
                    { 3.100, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 3.200, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Right Arm"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.050, 0.0335, -0.0102, -0.0089, 0.9998, 0.0100, 0.0148, -0.0099, 0.9999, -0.0085, -0.0149, 0.0083, 0.9999 },
                    { 0.100, 0.2364, -0.0043, -0.0549, 0.9969, 0.0753, 0.0226, -0.0754, 0.9971, 0.0053, -0.0222, -0.0070, 0.9997 },
                    { 0.150, 0.2653, -0.0275, -0.0643, 0.9313, 0.1484, -0.3328, -0.1452, 0.9888, 0.0346, 0.3342, 0.0161, 0.9424 },
                    { 0.200, 0.3178, -0.0668, -0.0346, 0.8602, 0.1635, -0.4830, -0.1434, 0.9865, 0.0787, 0.4894, 0.0015, 0.8721 },
                    { 0.250, -0.4510, -0.5966, 0.0261, 0.1883, -0.2683, -0.9448, -0.1064, 0.9507, -0.2912, 0.9763, 0.1554, 0.1504 },
                    { 0.300, -0.6610, -0.7296, 0.0583, -0.1404, -0.4102, -0.9011, -0.3371, 0.8756, -0.3460, 0.9309, 0.2552, -0.2612 },
                    { 0.350, -0.7119, -0.6888, 0.0749, -0.5434, -0.4755, -0.6919, -0.5531, 0.8227, -0.1310, 0.6315, 0.3115, -0.7100 },
                    { 0.400, -0.7119, -0.6888, 0.0749, -0.5434, -0.4755, -0.6919, -0.5531, 0.8227, -0.1310, 0.6315, 0.3115, -0.7100 },
                    { 0.450, -0.8015, -0.6203, 0.0470, -0.5557, -0.4482, -0.7002, -0.6339, 0.7733, 0.0081, 0.5379, 0.4484, -0.7139 },
                    { 0.500, -0.9907, -0.7247, 0.0778, 0.0858, -0.3798, -0.9211, -0.4957, 0.7856, -0.3702, 0.8642, 0.4884, -0.1208 },
                    { 0.600, -1.1139, -0.8820, 0.0870, -0.3474, -0.5018, -0.7921, -0.6209, 0.7562, -0.2067, 0.7027, 0.4200, -0.5743 },
                    { 0.700, -1.1454, -0.8567, 0.0973, -0.3917, -0.5301, -0.7521, -0.5858, 0.7740, -0.2404, 0.7095, 0.3464, -0.6137 },
                    { 0.750, -1.1335, -0.8630, 0.1488, -0.3271, -0.4871, -0.8098, -0.6371, 0.7466, -0.1917, 0.6980, 0.4532, -0.5545 },
                    { 0.850, -1.0787, -0.8271, 0.2284, -0.1881, -0.4192, -0.8882, -0.6192, 0.7526, -0.2241, 0.7623, 0.5078, -0.4012 },
                    { 0.900, -1.0337, -0.8509, 0.4243, 0.4557, -0.3549, -0.8163, -0.3353, 0.7811, -0.5268, 0.8246, 0.5138, 0.2369 },
                    { 1.000, -0.9998, -0.8746, 0.4729, 0.5441, -0.3219, -0.7748, -0.2920, 0.7931, -0.5345, 0.7866, 0.5171, 0.3375 },
                    { 1.100, -1.3192, -0.8691, 0.2295, -0.3773, -0.5897, -0.7141, -0.5127, 0.7752, -0.3692, 0.7712, 0.2268, -0.5948 },
                    { 1.200, -1.4461, -0.7674, 0.2710, -0.2875, -0.5477, -0.7858, -0.5837, 0.7506, -0.3097, 0.7594, 0.3696, -0.5354 },
                    { 1.250, -1.5690, -0.6689, 0.3112, -0.1826, -0.4743, -0.8612, -0.6680, 0.7026, -0.2453, 0.7214, 0.5305, -0.4451 },
                    { 1.300, -1.5987, -0.6451, 0.3209, -0.1691, -0.4627, -0.8703, -0.6790, 0.6947, -0.2374, 0.7144, 0.5507, -0.4316 },
                    { 1.350, -1.5987, -0.6451, 0.3209, -0.1658, -0.4598, -0.8724, -0.6816, 0.6927, -0.2356, 0.7127, 0.5556, -0.4283 },
                    { 1.400, -1.6086, -0.6399, 0.2779, -0.1990, -0.4694, -0.8603, -0.7085, 0.6754, -0.2046, 0.6771, 0.5688, -0.4669 },
                    { 1.450, -1.6155, -0.6693, 0.3288, -0.2396, -0.4751, -0.8467, -0.7614, 0.6331, -0.1398, 0.6024, 0.6112, -0.5134 },
                    { 1.500, -1.6237, -0.6650, 0.2934, -0.2831, -0.4877, -0.8258, -0.7993, 0.5958, -0.0778, 0.5300, 0.6381, -0.5586 },
                    { 1.600, -1.5777, -0.6947, 0.2895, -0.3105, -0.4601, -0.8318, -0.7885, 0.6134, -0.0450, 0.5309, 0.6419, -0.5533 },
                    { 1.750, -1.1298, -0.9752, 0.2652, -0.5733, -0.1213, -0.8103, -0.6046, 0.7301, 0.3185, 0.5530, 0.6725, -0.4919 },
                    { 1.850, -1.0063, -1.0528, 0.2582, -0.6289, -0.0227, -0.7771, -0.5367, 0.7359, 0.4128, 0.5625, 0.6767, -0.4750 },
                    { 1.900, -0.9652, -1.0787, 0.2558, -0.6456, 0.0102, -0.7636, -0.5127, 0.7353, 0.4433, 0.5660, 0.6777, -0.4695 },
                    { 1.950, -0.9652, -1.0787, 0.2558, -0.6456, 0.0102, -0.7636, -0.5127, 0.7353, 0.4433, 0.5660, 0.6777, -0.4695 },
                    { 2.000, -0.9652, -1.0787, 0.2558, -0.6456, 0.0102, -0.7636, -0.5127, 0.7353, 0.4433, 0.5660, 0.6777, -0.4695 },
                    { 2.050, -0.9522, -1.0822, 0.2602, -0.6346, 0.0282, -0.7723, -0.5227, 0.7204, 0.4558, 0.5692, 0.6930, -0.4425 },
                    { 2.100, -0.9016, -1.1023, 0.2697, -0.6013, 0.0836, -0.7946, -0.5536, 0.6736, 0.4898, 0.5762, 0.7344, -0.3587 },
                    { 2.150, -0.8453, -1.1163, 0.2906, -0.5509, 0.1714, -0.8168, -0.6014, 0.5970, 0.5310, 0.5786, 0.7837, -0.2258 },
                    { 2.200, -0.6904, -1.1550, 0.3483, -0.4204, 0.4229, -0.8027, -0.7329, 0.3633, 0.5752, 0.5349, 0.8302, 0.1572 },
                    { 2.250, -0.6631, -1.1618, 0.3585, -0.3997, 0.4667, -0.7889, -0.7550, 0.3205, 0.5721, 0.5198, 0.8243, 0.2242 },
                    { 2.300, -0.6540, -1.1641, 0.3619, -0.3931, 0.4811, -0.7836, -0.7622, 0.3062, 0.5703, 0.5144, 0.8214, 0.2463 },
                    { 2.350, -0.6720, -1.1496, 0.3677, -0.4081, 0.4543, -0.7919, -0.7500, 0.3276, 0.5745, 0.5204, 0.8284, 0.2070 },
                    { 2.400, -0.7101, -1.0989, 0.3466, -0.4141, 0.4024, -0.8164, -0.7138, 0.4130, 0.5656, 0.5648, 0.8170, 0.1163 },
                    { 2.450, -0.9198, -0.8199, 0.2302, -0.5011, 0.1048, -0.8590, -0.4639, 0.8055, 0.3688, 0.7306, 0.5833, -0.3550 },
                    { 2.500, -0.9720, -0.7781, 0.2472, -0.5788, 0.0376, -0.8146, -0.4044, 0.8542, 0.3268, 0.7081, 0.5185, -0.4792 },
                    { 2.550, -1.0614, -0.7113, 0.1928, -0.5978, 0.0220, -0.8014, -0.3900, 0.8654, 0.3147, 0.7004, 0.5006, -0.5087 },
                    { 2.600, -0.8617, -0.5423, 0.0025, 0.4147, 0.3613, -0.8351, -0.4095, 0.8937, 0.1834, 0.8126, 0.2659, 0.5186 },
                    { 2.700, -0.8617, -0.5423, 0.0025, 0.8920, 0.4515, -0.0210, -0.4481, 0.8773, -0.1720, -0.0592, 0.1629, 0.9849 },
                    { 2.750, -0.8977, -0.5063, 0.1365, 0.8811, 0.4695, 0.0568, -0.4454, 0.8643, -0.2338, -0.1589, 0.1807, 0.9706 },
                    { 2.800, -0.9185, -0.4896, 0.1434, 0.8723, 0.4794, 0.0967, -0.4415, 0.8570, -0.2657, -0.2102, 0.1891, 0.9592 },
                    { 2.850, -0.8479, -0.4519, 0.1323, 0.8907, 0.4446, 0.0943, -0.4123, 0.8777, -0.2444, -0.1914, 0.1788, 0.9651 },
                    { 2.900, -0.6297, -0.3439, 0.0972, 0.9379, 0.3371, 0.0817, -0.3187, 0.9305, -0.1805, -0.1369, 0.1433, 0.9802 },
                    { 2.950, -0.2826, -0.1506, 0.0441, 0.9876, 0.1506, 0.0441, -0.1469, 0.9861, -0.0772, -0.0551, 0.0697, 0.9960 },
                    { 3.000, -0.0707, -0.0377, 0.0110, 0.9992, 0.0375, 0.0121, -0.0373, 0.9991, -0.0187, -0.0128, 0.0182, 0.9998 },
                    { 3.100, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 3.200, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Left Arm"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.100, 0.0354, 0.1380, -0.0537, 0.9982, 0.0045, 0.0603, -0.0055, 0.9999, 0.0157, -0.0602, -0.0160, 0.9981 },
                    { 0.150, 0.4156, 0.3603, -0.0989, 0.9374, 0.1014, 0.3332, -0.1435, 0.9842, 0.1041, -0.3173, -0.1454, 0.9371 },
                    { 0.200, 0.7513, 0.5639, -0.1419, 0.8433, 0.1439, 0.5179, -0.2493, 0.9583, 0.1397, -0.4762, -0.2469, 0.8440 },
                    { 0.250, 1.6980, 1.0259, -0.2160, 0.5291, 0.1678, 0.8318, -0.4835, 0.8652, 0.1331, -0.6973, -0.4726, 0.5389 },
                    { 0.300, 0.3402, 2.6534, -1.7610, 0.5350, -0.4920, 0.6868, -0.1924, 0.7205, 0.6662, -0.8226, -0.4886, 0.2908 },
                    { 1.900, 0.6725, 2.6213, -1.0197, 0.4139, -0.0794, 0.9069, -0.2278, 0.9555, 0.1876, -0.8814, -0.2842, 0.3773 },
                    { 1.950, 0.6725, 2.6213, -1.0197, 0.4139, -0.0794, 0.9069, -0.2278, 0.9555, 0.1876, -0.8814, -0.2842, 0.3773 },
                    { 2.000, 0.6725, 2.6213, -1.0197, 0.4139, -0.0794, 0.9069, -0.2278, 0.9555, 0.1876, -0.8814, -0.2842, 0.3773 },
                    { 2.500, 0.6725, 2.6213, -1.0197, 0.4139, -0.0794, 0.9069, -0.2278, 0.9555, 0.1876, -0.8814, -0.2842, 0.3773 },
                    { 2.850, 1.7717, 1.4796, -0.3980, 0.9309, 0.3562, -0.0807, -0.3443, 0.9296, 0.1316, 0.1219, -0.0947, 0.9880 },
                    { 2.900, 1.2288, 1.1472, -0.3270, 0.9530, 0.3031, -0.0051, -0.3031, 0.9530, -0.0038, 0.0037, 0.0052, 1.0000 },
                    { 2.950, 0.8078, 0.6922, -0.1889, 0.9699, 0.2427, 0.0213, -0.2428, 0.9701, 0.0047, -0.0196, -0.0097, 0.9998 },
                    { 3.000, 0.4051, 0.3396, -0.0916, 0.9850, 0.1636, 0.0543, -0.1647, 0.9862, 0.0180, -0.0506, -0.0266, 0.9984 },
                    { 3.050, 0.0973, 0.0964, -0.0282, 0.9940, 0.0452, 0.1001, -0.0496, 0.9979, 0.0420, -0.0980, -0.0467, 0.9941 },
                    { 3.100, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 3.200, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Handle"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.050, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.100, 0.0803, -0.0863, 0.0269, 0.8949, -0.4462, -0.0079, 0.4461, 0.8949, -0.0072, 0.0103, 0.0029, 0.9999 },
                    { 0.150, 0.0803, -0.0863, 0.0269, 0.8949, -0.4462, -0.0079, 0.4461, 0.8949, -0.0072, 0.0103, 0.0029, 0.9999 },
                    { 0.200, 0.0526, 0.0038, 0.2076, -0.2293, 0.9246, -0.3041, -0.9442, -0.2872, -0.1613, -0.2365, 0.2501, 0.9389 },
                    { 0.250, 0.3148, -0.3546, 0.2283, -0.5188, 0.7888, -0.3296, -0.7744, -0.2703, 0.5721, 0.3622, 0.5520, 0.7511 },
                    { 0.300, 0.3230, -0.1142, 0.4791, -0.3103, 0.5250, -0.7925, -0.8762, 0.1656, 0.4527, 0.3689, 0.8348, 0.4086 },
                    { 0.350, 0.3230, -0.1142, 0.4791, -0.3103, 0.5250, -0.7925, -0.8762, 0.1656, 0.4527, 0.3689, 0.8348, 0.4086 },
                    { 0.400, 0.3230, -0.1142, 0.4791, -0.3103, 0.5250, -0.7925, -0.8762, 0.1656, 0.4527, 0.3689, 0.8348, 0.4086 },
                    { 0.450, 0.5778, -0.3503, 0.4551, 0.0788, 0.5085, -0.8575, -0.8180, 0.5246, 0.2359, 0.5698, 0.6829, 0.4573 },
                    { 0.500, 0.1562, 0.1423, 1.0337, 0.3875, -0.9183, -0.0813, -0.6448, -0.2070, -0.7358, 0.6588, 0.3375, -0.6723 },
                    { 0.600, -0.4530, -0.0371, 0.7435, -0.0758, -0.2987, 0.9513, -0.6887, -0.6742, -0.2666, 0.7210, -0.6754, -0.1546 },
                    { 0.700, -0.0335, -0.6945, 0.1459, -0.1586, 0.9772, 0.1409, -0.7142, -0.2121, 0.6670, 0.6817, 0.0051, 0.7316 },
                    { 0.750, 0.6755, -0.3261, 0.5644, -0.0418, 0.2843, -0.9578, -0.8606, 0.4767, 0.1791, 0.5076, 0.8318, 0.2248 },
                    { 0.850, 0.3860, 0.1777, 1.0875, 0.0537, -0.8999, -0.4328, -0.7303, 0.2602, -0.6317, 0.6811, 0.3499, -0.6432 },
                    { 0.900, -0.5615, 0.0285, 0.6816, -0.1839, -0.1287, 0.9745, -0.5881, -0.7800, -0.2140, 0.7876, -0.6124, 0.0677 },
                    { 1.000, 0.1535, -0.6019, 0.3850, -0.2616, 0.9074, -0.3290, -0.7029, 0.0545, 0.7092, 0.6614, 0.4168, 0.6236 },
                    { 1.100, 0.1535, -0.6019, 0.3850, -0.2616, 0.9074, -0.3290, -0.7029, 0.0545, 0.7092, 0.6614, 0.4168, 0.6236 },
                    { 1.200, 0.5995, -0.2392, 0.2670, 0.2869, 0.4844, -0.8265, -0.9150, 0.3940, -0.0867, 0.2836, 0.7811, 0.5563 },
                    { 1.250, 0.5417, -0.1822, 0.2991, 0.2795, 0.6980, -0.6593, -0.9560, 0.1382, -0.2589, -0.0896, 0.7027, 0.7059 },
                    { 1.300, 0.5550, -0.1959, 0.2920, 0.2555, 0.7404, -0.6217, -0.9541, 0.0891, -0.2859, -0.1563, 0.6662, 0.7292 },
                    { 1.350, 0.5550, -0.1959, 0.2920, 0.2555, 0.7404, -0.6217, -0.9541, 0.0891, -0.2859, -0.1563, 0.6662, 0.7292 },
                    { 1.400, 0.5040, -0.1384, 0.3239, 0.5486, 0.5394, -0.6388, -0.8354, 0.3235, -0.4443, -0.0330, 0.7774, 0.6281 },
                    { 1.450, 0.3897, -0.0366, 0.3281, 0.8405, -0.0657, -0.5379, -0.3918, 0.6119, -0.6871, 0.3743, 0.7882, 0.4885 },
                    { 1.500, 0.3897, -0.0366, 0.3281, 0.8209, -0.2600, -0.5085, -0.2322, 0.6615, -0.7131, 0.5218, 0.7034, 0.4826 },
                    { 1.600, 0.3908, -0.0395, 0.3213, 0.8307, -0.2345, -0.5049, -0.2256, 0.6872, -0.6905, 0.5089, 0.6875, 0.5180 },
                    { 1.750, 0.4027, -0.0720, 0.2465, 0.9196, 0.0300, -0.3917, -0.1915, 0.9048, -0.3804, 0.3430, 0.4249, 0.8378 },
                    { 1.850, 0.4060, -0.0808, 0.2260, 0.9360, 0.0923, -0.3397, -0.1949, 0.9395, -0.2818, 0.2931, 0.3300, 0.8973 },
                    { 1.900, 0.4071, -0.0838, 0.2192, 0.9406, 0.1117, -0.3206, -0.1972, 0.9484, -0.2482, 0.2764, 0.2967, 0.9141 },
                    { 1.950, 0.4071, -0.0838, 0.2192, 0.9406, 0.1117, -0.3206, -0.1972, 0.9484, -0.2482, 0.2764, 0.2967, 0.9141 },
                    { 2.000, 0.4071, -0.0838, 0.2192, 0.9406, 0.1117, -0.3206, -0.1972, 0.9484, -0.2482, 0.2764, 0.2967, 0.9141 },
                    { 2.150, 0.4071, -0.0838, 0.2192, 0.9406, 0.1117, -0.3206, -0.1972, 0.9484, -0.2482, 0.2764, 0.2967, 0.9141 },
                    { 2.200, 0.4071, -0.0838, 0.2192, 0.9406, 0.0874, -0.3281, -0.1972, 0.9272, -0.3184, 0.2764, 0.3642, 0.8894 },
                    { 2.250, 0.4071, -0.0838, 0.2192, 0.9406, 0.0746, -0.3312, -0.1972, 0.9141, -0.3542, 0.2764, 0.3985, 0.8745 },
                    { 2.400, 0.4067, -0.0933, 0.1874, 0.9552, -0.0603, -0.2897, -0.0504, 0.9316, -0.3600, 0.2916, 0.3585, 0.8868 },
                    { 2.450, 0.4055, -0.1193, 0.0997, 0.8876, -0.4252, -0.1771, 0.3494, 0.8721, -0.3426, 0.3002, 0.2422, 0.9226 },
                    { 2.500, 0.4778, -0.0295, 0.0081, 0.8094, -0.5580, -0.1831, 0.4592, 0.7956, -0.3951, 0.3662, 0.2357, 0.9002 },
                    { 2.550, 0.4778, -0.0295, 0.0081, 0.8094, -0.5580, -0.1831, 0.4592, 0.7956, -0.3951, 0.3662, 0.2357, 0.9002 },
                    { 2.600, 0.3791, -0.2280, 0.0572, 0.3335, -0.9427, 0.0021, 0.9233, 0.3271, 0.2013, -0.1905, -0.0652, 0.9795 },
                    { 2.700, 0.3791, -0.2280, 0.0572, 0.3335, -0.9427, 0.0021, 0.9233, 0.3271, 0.2013, -0.1905, -0.0652, 0.9795 },
                    { 2.750, 0.1135, -0.1757, 0.0027, 0.9891, 0.1114, 0.0966, -0.1220, 0.9862, 0.1116, -0.0828, -0.1222, 0.9890 },
                    { 3.100, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 3.200, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Blade"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.150, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.200, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.250, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.300, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.350, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.400, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 0.450, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.7964, -0.6048, -0.0000, 0.6048, 0.7964 },
                    { 0.500, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.7964, -0.6048, -0.0000, 0.6048, 0.7964 },
                    { 0.600, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.7964, -0.6048, -0.0000, 0.6048, 0.7964 },
                    { 0.700, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.7964, -0.6048, -0.0000, 0.6048, 0.7964 },
                    { 0.750, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.7964, -0.6048, -0.0000, 0.6048, 0.7964 },
                    { 0.850, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.7964, -0.6048, -0.0000, 0.6048, 0.7964 },
                    { 0.900, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.7964, -0.6048, -0.0000, 0.6048, 0.7964 },
                    { 1.000, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.7964, -0.6048, -0.0000, 0.6048, 0.7964 },
                    { 1.100, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.7964, -0.6048, -0.0000, 0.6048, 0.7964 },
                    { 1.200, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.9765, -0.2155, -0.0000, 0.2155, 0.9765 },
                    { 1.250, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.9765, -0.2155, -0.0000, 0.2155, 0.9765 },
                    { 1.300, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.9765, -0.2155, -0.0000, 0.2155, 0.9765 },
                    { 1.350, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.9765, -0.2155, -0.0000, 0.2155, 0.9765 },
                    { 1.400, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 1.450, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 1.500, -0.0000, 0.0007, 0.0040, 1.0000, -0.0000, 0.0000, 0.0000, 0.9998, -0.0211, -0.0000, 0.0211, 0.9998 },
                    { 1.600, -0.0000, 0.0021, 0.0016, 1.0000, -0.0000, 0.0000, 0.0000, 0.9991, -0.0431, -0.0000, 0.0431, 0.9991 },
                    { 1.750, -0.0000, 0.0034, 0.0138, 1.0000, 0.0000, -0.0000, -0.0000, 0.9892, 0.1468, 0.0000, -0.1468, 0.9892 },
                    { 1.850, -0.0000, 0.0014, 0.0300, 1.0000, 0.0000, -0.0000, -0.0000, 0.9717, 0.2363, 0.0000, -0.2363, 0.9717 },
                    { 1.900, -0.0000, 0.0006, 0.0366, 1.0000, 0.0000, -0.0000, -0.0000, 0.9641, 0.2657, 0.0000, -0.2657, 0.9641 },
                    { 1.950, -0.0000, 0.0006, 0.0366, 1.0000, 0.0000, -0.0000, -0.0000, 0.9641, 0.2657, 0.0000, -0.2657, 0.9641 },
                    { 2.000, -0.0000, 0.0006, 0.0366, 1.0000, 0.0000, -0.0000, -0.0000, 0.9641, 0.2657, 0.0000, -0.2657, 0.9641 },
                    { 2.200, -0.0000, 0.0006, 0.0366, 1.0000, 0.0000, -0.0000, -0.0000, 0.9895, 0.1444, 0.0000, -0.1444, 0.9895 },
                    { 2.250, -0.0000, 0.0006, 0.0366, 1.0000, 0.0000, -0.0000, -0.0000, 0.9958, 0.0914, 0.0000, -0.0914, 0.9958 },
                    { 2.400, -0.0000, 0.0002, 0.0231, 1.0000, 0.0000, -0.0000, -0.0000, 0.9775, 0.2108, 0.0000, -0.2108, 0.9775 },
                    { 2.450, -0.0000, 0.0006, 0.0366, 1.0000, 0.0000, -0.0000, -0.0000, 0.8552, 0.5183, 0.0000, -0.5183, 0.8552 },
                    { 2.500, -0.0000, 0.0006, 0.0366, 1.0000, 0.0000, -0.0000, 0.0000, 0.3486, 0.9373, 0.0000, -0.9373, 0.3486 },
                    { 2.550, -0.0000, 0.0006, 0.0366, 1.0000, 0.0000, -0.0000, 0.0000, -0.2407, 0.9706, 0.0000, -0.9706, -0.2407 },
                    { 2.700, -0.0000, 0.0006, 0.0366, 1.0000, 0.0000, -0.0000, -0.0000, 0.8258, 0.5639, 0.0000, -0.5639, 0.8258 },
                    { 2.750, -0.0000, 0.0006, 0.0366, 1.0000, -0.0000, 0.0000, 0.0000, 0.9999, -0.0116, -0.0000, 0.0116, 0.9999 },
                    { 3.100, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                    { 3.200, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
            } },
            ["Fire2"] = { loop = false, priority = 2, cooldown = 0.30, tracks = {
                ["Handle"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Right Arm"] = {
                    { 0.000, -0.3050, -0.8708, 0.6180, -0.7306, 0.5492, -0.4058, 0.1655, 0.7189, 0.6751, 0.6625, 0.4261, -0.6161 },
                    { 0.050, -0.6097, -0.2970, -1.2978, -0.9322, 0.3598, -0.0383, 0.0805, 0.3094, 0.9475, 0.3528, 0.8802, -0.3174 },
                    { 0.100, -0.1527, 0.6511, -1.6246, -0.9371, 0.2955, 0.1860, 0.1391, -0.1726, 0.9751, 0.3203, 0.9396, 0.1206 },
                    { 0.150, 0.1592, 1.7398, -1.7861, -0.9735, 0.0885, 0.2109, 0.1562, -0.4165, 0.8956, 0.1671, 0.9048, 0.3916 },
                    { 0.200, 0.7085, 2.6167, -2.2559, -0.9998, 0.0020, 0.0213, 0.0149, -0.6478, 0.7617, 0.0153, 0.7618, 0.6476 },
                    { 0.250, 0.7708, 2.7532, -2.2536, -0.9989, -0.0457, 0.0041, 0.0345, -0.6909, 0.7222, -0.0302, 0.7215, 0.6917 },
                    { 0.300, 0.7400, 2.7848, -2.2427, -0.9987, -0.0378, -0.0351, 0.0024, -0.7146, 0.6995, -0.0515, 0.6985, 0.7138 },
                    { 0.400, 0.5000, 2.1500, -2.1200, -0.9451, 0.0796, -0.1092, 0.0350, -0.4279, 0.6946, 0.0913, 0.6440, 0.4478 },
                    { 0.520, 0.2000, 1.4500, -1.9500, -0.8915, 0.1970, -0.1834, 0.0676, -0.1412, 0.6897, 0.2341, 0.5895, 0.1818 },
                    { 0.660, -0.1500, 0.6500, -1.5500, -0.8379, 0.3144, -0.2575, 0.1002, 0.1455, 0.6848, 0.3770, 0.5350, -0.0842 },
                    { 0.800, -0.4500, -0.1000, -1.0500, -0.7843, 0.4318, -0.3317, 0.1329, 0.4322, 0.6799, 0.5198, 0.4804, -0.3501 },
                    { 0.950, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Left Arm"] = {
                    { 0.000, 1.5431, 0.6529, -0.0785, 0.9258, -0.3771, 0.0270, 0.3718, 0.8950, -0.2464, 0.0687, 0.2381, 0.9688 },
                    { 0.400, 1.3055, 0.5524, -0.0664, 0.9258, -0.3771, 0.0270, 0.3718, 0.8950, -0.2464, 0.0687, 0.2381, 0.9688 },
                    { 0.520, 1.0215, 0.4322, -0.0520, 0.9258, -0.3771, 0.0270, 0.3718, 0.8950, -0.2464, 0.0687, 0.2381, 0.9688 },
                    { 0.660, 0.6882, 0.2912, -0.0350, 0.9258, -0.3771, 0.0270, 0.3718, 0.8950, -0.2464, 0.0687, 0.2381, 0.9688 },
                    { 0.800, 0.3565, 0.1508, -0.0181, 0.9258, -0.3771, 0.0270, 0.3718, 0.8950, -0.2464, 0.0687, 0.2381, 0.9688 },
                    { 0.950, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
            } },
            ["Fire"] = { loop = false, priority = 2, cooldown = 0.45, tracks = {
                ["Handle"] = {
                    { 0.000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Right Arm"] = {
                    { 0.000, -0.3613, 0.1624, -2.0571, 0.9463, 0.1699, -0.2750, -0.2215, 0.9605, -0.1686, 0.2355, 0.2205, 0.9465 },
                    { 0.050, -0.2265, -0.5594, -0.9084, 0.9793, 0.2024, 0.0050, -0.2024, 0.9787, 0.0351, 0.0022, -0.0354, 0.9994 },
                    { 0.100, 0.3024, -0.5747, 0.5925, 0.9361, 0.2364, 0.2606, -0.3223, 0.8732, 0.3656, -0.1411, -0.4262, 0.8936 },
                    { 0.150, 0.2465, 0.1327, 1.7497, 0.8911, -0.2400, 0.3851, -0.1920, 0.5695, 0.7992, -0.4112, -0.7861, 0.4614 },
                    { 0.200, 1.2025, 1.3543, 1.6782, 0.8647, -0.3623, 0.3479, -0.4131, -0.1191, 0.9029, -0.2857, -0.9244, -0.2526 },
                    { 0.250, 2.0583, 1.7715, 1.5322, 0.8841, -0.3673, 0.2888, -0.4541, -0.5295, 0.7165, -0.1103, -0.7646, -0.6350 },
                    { 0.300, 2.4486, 2.1734, 1.4912, 0.8958, -0.4017, 0.1902, -0.4306, -0.6783, 0.5954, -0.1101, -0.6153, -0.7806 },
                    { 0.350, 2.5703, 2.3289, 1.4821, 0.8997, -0.4244, 0.1018, -0.4128, -0.7519, 0.5141, -0.1417, -0.5045, -0.8517 },
                    { 0.450, 2.5880, 2.3715, 1.4315, 0.9004, -0.4308, 0.0605, -0.4058, -0.7816, 0.4737, -0.1567, -0.4511, -0.8786 },
                    { 0.560, 2.0000, 1.8500, 1.4000, 0.9096, -0.3107, -0.0280, -0.3690, -0.8332, 0.3452, -0.0783, -0.3168, -0.8336 },
                    { 0.690, 1.2000, 1.0000, 1.1500, 0.9187, -0.1905, -0.1164, -0.3321, -0.0847, 0.2168, 0.0002, -0.1825, -0.1486 },
                    { 0.830, 0.3000, -0.1000, 0.4000, 0.9279, -0.0704, -0.2049, -0.2953, 0.2637, 0.0883, 0.0786, -0.0481, 0.2165 },
                    { 0.970, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
                ["Left Arm"] = {
                    { 0.000, 0.6294, 1.4678, -0.4621, 0.7055, -0.4806, -0.5208, 0.5370, 0.8421, -0.0496, 0.4625, -0.2447, 0.8522 },
                    { 0.560, 0.4960, 1.1566, -0.3641, 0.7055, -0.4806, -0.5208, 0.5370, 0.8421, -0.0496, 0.4625, -0.2447, 0.8522 },
                    { 0.690, 0.3386, 0.7897, -0.2486, 0.7055, -0.4806, -0.5208, 0.5370, 0.8421, -0.0496, 0.4625, -0.2447, 0.8522 },
                    { 0.830, 0.1693, 0.3948, -0.1243, 0.7055, -0.4806, -0.5208, 0.5370, 0.8421, -0.0496, 0.4625, -0.2447, 0.8522 },
                    { 0.970, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 1.0000 },
                },
            } },
        }

        local function sampleTrack(track, t)
            local n = #track
            if t <= track[1].t then return track[1].cf end
            if t >= track[n].t then return track[n].cf end
            for i = 1, n - 1 do
                local a, b = track[i], track[i + 1]
                if t >= a.t and t <= b.t then
                    local alpha = (t - a.t) / (b.t - a.t)
                    return a.cf:Lerp(b.cf, alpha)
                end
            end
            return track[n].cf
        end

        local anims = {}
        for animName, def in pairs(ANIM_DATA) do
            local anim = { name = animName, loop = def.loop, priority = def.priority, duration = 0, tracks = {} }
            for joint, keys in pairs(def.tracks) do
                local track = {}
                for _, k in ipairs(keys) do
                    table.insert(track, {
                        t = k[1],
                        cf = CFrame.new(k[2], k[3], k[4], k[5], k[6], k[7], k[8], k[9], k[10], k[11], k[12], k[13]),
                    })
                    if k[1] > anim.duration then anim.duration = k[1] end
                end
                table.sort(track, function(a, b) return a.t < b.t end)
                anim.tracks[joint] = track
            end
            anim.cooldown = def.cooldown or anim.duration
            anims[animName] = anim
        end

        local state = {
            model = nil,
            root = nil,
            motors = {},
            spawnTime = 0,
            overlay = nil,
            cooldownUntil = 0,
            sounds = {},
            bobCycle = 0,
            smoothVelY = 0,
            currentBob = Vector3.zero,
        }

        local BLEND_TIME = 0.8
        local INSPECT_DIP = -0.4
        local WALK_BOB_AMPLITUDE = 0.06
        local WALK_BOB_FREQUENCY = 0.55
        local JUMP_OFFSET = 0.22
        local JUMP_SMOOTHNESS = 8
        local SWAY_SMOOTHNESS = 12

        local function isAlive(inst)
            return inst ~= nil and inst.Parent ~= nil
        end

        local function playAnim(animName, ignoreCooldown)
            local anim = anims[animName]
            if not anim then return end
            local now = os.clock()
            if not ignoreCooldown and now < state.cooldownUntil then
                return
            end
            state.cooldownUntil = now + (anim.cooldown or anim.duration)
            local current = state.overlay
            if current and anim.priority < current.anim.priority and (now - current.startTime) < current.anim.duration then
                return
            end
            state.overlay = { anim = anim, startTime = now }
            state.pendingHit = (animName == "Fire" or animName == "Fire2")

            local soundName = ANIM_TO_SOUND[animName]
            local sound = soundName and state.sounds[soundName]
            if sound then
                sound:Stop()
                sound.PlaybackSpeed = 0.95 + math.random() * 0.1
                sound:Play()
            end
        end

        local function applyAnimations(now)
            local idle = anims["Idle"]
            if not idle then return end

            local overlay = state.overlay
            local blendAlpha = 1
            if overlay then
                local overlayT = now - overlay.startTime
                if overlayT > overlay.anim.duration and not overlay.anim.loop then
                    if overlay.anim.blendToIdle == false then
                        state.overlay = nil
                        overlay = nil
                    else
                        local blendT = math.clamp((overlayT - overlay.anim.duration) / BLEND_TIME, 0, 1)
                        blendAlpha = 1 - (blendT * blendT * (3 - 2 * blendT))
                        if blendAlpha <= 0 then
                            state.overlay = nil
                            overlay = nil
                        end
                    end
                end
            end

            local idleT = (now - state.spawnTime) % math.max(idle.duration, 0.001)

            for joint, motor in pairs(state.motors) do
                local idleCf = idle.tracks[joint] and sampleTrack(idle.tracks[joint], idleT)
                local targetCf = idleCf
                if overlay and overlay.anim.tracks[joint] then
                    local overlayCf = sampleTrack(overlay.anim.tracks[joint], math.min(now - overlay.startTime, overlay.anim.duration))
                    if blendAlpha >= 1 then
                        targetCf = overlayCf
                    elseif idleCf then
                        targetCf = idleCf:Lerp(overlayCf, blendAlpha)
                    else
                        targetCf = overlayCf
                    end
                end
                if overlay and overlay.anim.name == "Inspect" and joint == "Handle" and targetCf then
                    local t = now - overlay.startTime
                    local dip
                    if t <= 0.15 then
                        dip = 0
                    elseif t <= 0.35 then
                        dip = (t - 0.15) / 0.2
                    elseif t <= 2.55 then
                        dip = 1
                    elseif t <= 2.80 then
                        dip = 1 - (t - 2.55) / 0.25
                    else
                        dip = 0
                    end
                    targetCf = targetCf * CFrame.new(INSPECT_DIP * dip, 0, 0)
                end
                motor.Transform = targetCf or CFrame.identity
            end
        end

        local buildViewmodel
        buildViewmodel = function()
            if state.model then
                pcall(function() state.model:Destroy() end)
            end
            state.model = nil
            state.root = nil
            state.motors = {}
            state.sounds = {}

            local model = Instance.new("Model")
            model.Name = "v_ButterflyKnifeViewmodel"

            local parts = {}
            for _, def in ipairs(PART_DEFS) do
                local part = Instance.new("Part")
                part.Name = def.name
                part.Size = def.size
                part.Color = def.color
                part.Material = def.material
                part.Transparency = def.transparency
                part.CanCollide = false
                part.CanQuery = false
                part.CanTouch = false
                part.Massless = true
                part.Anchored = false
                part.CFrame = CFrame.new(
                    def.cframe[1], def.cframe[2], def.cframe[3],
                    def.cframe[4], def.cframe[5], def.cframe[6],
                    def.cframe[7], def.cframe[8], def.cframe[9],
                    def.cframe[10], def.cframe[11], def.cframe[12]
                )

                if def.mesh then
                    local mesh = Instance.new("SpecialMesh")
                    mesh.MeshType = def.mesh.meshType
                    if def.mesh.meshId then mesh.MeshId = def.mesh.meshId end
                    if def.mesh.textureId then mesh.TextureId = def.mesh.textureId end
                    mesh.Scale = def.mesh.scale
                    mesh.Parent = part
                end

                if def.decal then
                    local decal = Instance.new("Decal")
                    decal.Texture = def.decal.texture
                    decal.Face = def.decal.face
                    decal.Parent = part
                end

                if def.perspective then
                    local bv = Instance.new("BoolValue")
                    bv.Name = "Perspective"
                    bv.Parent = part
                end

                part.Parent = model
                parts[def.name] = part
            end

            local animController = Instance.new("AnimationController")
            animController.Name = "Animation"
            local animator = Instance.new("Animator")
            animator.Parent = animController
            animController.Parent = model

            local aimSteady = Instance.new("NumberValue")
            aimSteady.Name = "aimSteady"
            aimSteady.Value = 0
            local noAim = Instance.new("NumberValue")
            noAim.Name = "noAim"
            noAim.Value = 0
            noAim.Parent = aimSteady
            local aim = Instance.new("NumberValue")
            aim.Name = "aim"
            aim.Value = 1
            aim.Parent = aimSteady
            aimSteady.Parent = model

            local hideWhenAim = Instance.new("BoolValue")
            hideWhenAim.Name = "hideWhenAim"
            hideWhenAim.Value = false
            hideWhenAim.Parent = model

            local isAiming = Instance.new("BoolValue")
            isAiming.Name = "isAiming"
            isAiming.Value = false
            isAiming.Parent = model

            for _, mdef in ipairs(MOTOR_DEFS) do
                local motor = Instance.new("Motor6D")
                motor.Name = "Welded"
                motor.Part0 = parts[mdef.part0]
                motor.Part1 = parts[mdef.part1]
                motor.C0 = CFrame.new(
                    mdef.c0[1], mdef.c0[2], mdef.c0[3],
                    mdef.c0[4], mdef.c0[5], mdef.c0[6],
                    mdef.c0[7], mdef.c0[8], mdef.c0[9],
                    mdef.c0[10], mdef.c0[11], mdef.c0[12]
                )
                motor.C1 = CFrame.new(
                    mdef.c1[1], mdef.c1[2], mdef.c1[3],
                    mdef.c1[4], mdef.c1[5], mdef.c1[6],
                    mdef.c1[7], mdef.c1[8], mdef.c1[9],
                    mdef.c1[10], mdef.c1[11], mdef.c1[12]
                )
                motor.Parent = parts[mdef.part1]
                state.motors[mdef.part1] = motor
            end

            model.PrimaryPart = parts.HumanoidRootPart
            state.model = model
            state.root = parts.HumanoidRootPart

            for animName, id in pairs(SOUND_IDS) do
                local sound = Instance.new("Sound")
                sound.Name = "SFX_" .. animName
                sound.SoundId = id
                sound.Volume = 0.6
                sound.Parent = parts.HumanoidRootPart
                state.sounds[animName] = sound
            end

            local camera = workspace.CurrentCamera
            if camera then
                model.Parent = camera
            end

            state.spawnTime = os.clock()
            state.overlay = nil
            state.cooldownUntil = 0
            playAnim("Equip", true)
        end

        local nextAttack = "Fire"
        local attackHeld = false

        local function tryAttack()
            if os.clock() < state.cooldownUntil then return end
            playAnim(nextAttack)
            nextAttack = (nextAttack == "Fire") and "Fire2" or "Fire"
        end

        RunService.RenderStepped:Connect(function(dt)
            local camera = workspace.CurrentCamera
            if not camera then return end

            if not isAlive(state.model)
                or not isAlive(state.root)
                or state.model.Parent ~= camera then
                buildViewmodel()
                return
            end

            local bobOffset = Vector3.zero
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local vel = hrp.AssemblyLinearVelocity
                local horizSpeed = Vector2.new(vel.X, vel.Z).Magnitude

                state.bobCycle += dt * horizSpeed * WALK_BOB_FREQUENCY
                local bobAmp = math.min(horizSpeed / 16, 1) * WALK_BOB_AMPLITUDE
                bobOffset = Vector3.new(
                    math.cos(state.bobCycle) * bobAmp * 0.5,
                    math.abs(math.sin(state.bobCycle)) * bobAmp,
                    0
                )

                local targetVelY = math.clamp(vel.Y, -50, 50)
                state.smoothVelY += (targetVelY - state.smoothVelY) * math.min(dt * JUMP_SMOOTHNESS, 1)
                bobOffset -= Vector3.new(0, (state.smoothVelY / 50) * JUMP_OFFSET, 0)
            end

            state.currentBob += (bobOffset - state.currentBob) * math.min(dt * SWAY_SMOOTHNESS, 1)

            state.root.CFrame = camera.CFrame * CAMERA_OFFSET * CFrame.new(state.currentBob)

            if state.pendingHit and state.overlay then
                local t = os.clock() - state.overlay.startTime
                if t >= 0.05 and t <= 0.30 then
                    local params = RaycastParams.new()
                    local exclude = { state.model }
                    if LocalPlayer.Character then
                        table.insert(exclude, LocalPlayer.Character)
                    end
                    params.FilterType = Enum.RaycastFilterType.Exclude
                    params.FilterDescendantsInstances = exclude
                    local result = workspace:Raycast(camera.CFrame.Position, camera.CFrame.LookVector * 6, params)
                    if result then
                        local hitModel = result.Instance:FindFirstAncestorOfClass("Model")
                        local humanoid = hitModel and hitModel:FindFirstChildOfClass("Humanoid")
                        if humanoid then
                            state.pendingHit = false
                            if humanoid.Health > 0 then
                                humanoid:TakeDamage(DAMAGE)
                            end
                            local hitSounds = {
                                state.sounds.Hit1,
                                state.sounds.Hit2,
                                state.sounds.Hit3,
                                state.sounds.Hit4,
                                state.sounds.Hit5,
                                state.sounds.Hit6,
                                state.sounds.Hit7,
                                state.sounds.Hit8,
                                state.sounds.Hit9,
                                state.sounds.Hit10,
                            }
                            local sound = hitSounds[math.random(#hitSounds)]
                            if sound then
                                sound:Stop()
                                sound:Play()
                            end
                        else
                            state.pendingHit = false
                            local surfaceSound = state.sounds.SurfaceHit
                            if surfaceSound then
                                surfaceSound:Stop()
                                surfaceSound:Play()
                            end
                            local marker = Instance.new("Part")
                            marker.Name = "SlashMark"
                            marker.Size = Vector3.new(0.8, 0.8, 0.05)
                            marker.Transparency = 1
                            marker.Anchored = true
                            marker.CanCollide = false
                            marker.CanQuery = false
                            marker.CanTouch = false
                            marker.CastShadow = false
                            marker.CFrame = CFrame.lookAt(result.Position + result.Normal * 0.03, result.Position + result.Normal)
                            local decal = Instance.new("Decal")
                            decal.Texture = SLASH_DECAL_ID
                            decal.Face = Enum.NormalId.Front
                            decal.Parent = marker
                            marker.Parent = workspace
                            task.delay(MARK_LIFETIME, function()
                                marker:Destroy()
                            end)
                        end
                    end
                elseif t > 0.30 then
                    state.pendingHit = false
                end
            end
            if attackHeld then
                tryAttack()
            end
            applyAnimations(os.clock())
        end)

        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                attackHeld = true
                tryAttack()
            elseif input.KeyCode == Enum.KeyCode.F then
                playAnim("Inspect")
            end
        end)

        UserInputService.InputEnded:Connect(function(input, gameProcessed)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                attackHeld = false
            end
        end)

        LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson

        LocalPlayer.CharacterAdded:Connect(function()
            LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
            buildViewmodel()
        end)

        buildViewmodel()
    end
})

-- ============================================================
-- FE TAB
-- ============================================================
FE:CreateButton({
    Name = "FE Grab NPC",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/GUI-Offical/FileTest/refs/heads/main/Grab%20R6.txt", true))()
    end
})

FE:CreateButton({
    Name = "FE Dropkick",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/platinww/CrustyMain/refs/heads/main/universal/DropKick.lua"))()
    end
})

FE:CreateButton({
    Name = "Desync",
    Callback = function()
        loadstring(game:HttpGet("https://pastefy.app/MKQhZyAn/raw"))()
    end
})

FE:CreateButton({
    Name = "Super rings V6",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/chesslovers69/Super-ring-parts-v6/refs/heads/main/Bylukaslol"))()
    end
})

NSFW:CreateButton({
    Name = "Neko V6(R6)",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/melanie198686-tech/PendulumHubV5/refs/heads/main/Nekov6.lua"))()
    end
})

NSFW:CreateButton({
    Name = "Neko V6(R15)",
    Callback = function()
        loadstring(game:HttpGet('https://raw.githubusercontent.com/melanie198686-tech/PendulumHubV5/refs/heads/main/R15%20Emo%20neko.lua'))()
    end
})

NSFW:CreateButton({
    Name = "Grab Knife V4(R6)",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Icalock/Server/refs/heads/main/Grab%20V4.txt", true))()
    end
})

Scripts:CreateButton({
		Name = "RG-X",
		Callback = function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/voiderthedestroyerz/RG-X/refs/heads/main/RG-X-Launcher.lua"))()
		end
	})

Scripts:CreateButton({
		Name = "Roblox Scripts(client-sided)",
		Callback = function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/voiderthedestroyerz/Scripts-archive/refs/heads/main/robloxscripts.lua"))()
		end
	})

Scripts:CreateButton({
		Name = "Phantom Eye(gives game data)",
		Callback = function()
			loadstring(game:HttpGet("https://pastefy.app/PtTvvcrx/raw"))()
		end
	})

Scripts:CreateButton({
		Name = "RBLX-Console",
		Callback = function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/voiderthedestroyerz/Scripts-archive/refs/heads/main/rblx-console.lua"))()
		end
	})
