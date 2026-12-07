-- =====================================================
-- FOX NEVERLOSE UI LIBRARY (loadstring repository module)
-- =====================================================
local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local TextService      = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer

local Icons = {
	crosshairs = "rbxassetid://96677288280405",
	ghost      = "rbxassetid://95400397758754",
	mouse      = "rbxassetid://74350468513068",
	user       = "rbxassetid://97066657594742",
	pallet     = "rbxassetid://83365140694071",
	hammer     = "rbxassetid://118512898552101",
	code       = "rbxassetid://100793810819046",
	save       = "rbxassetid://136566823798983",
	feather    = "rbxassetid://130188814728078",
	crown      = "rbxassetid://73317911385704",
	dagger     = "rbxassetid://133081986539088",
	baby       = "rbxassetid://127135446273067",
	ad         = "rbxassetid://134916447199398",
	axe_battle = "rbxassetid://91285868461583",
	avatar     = "rbxassetid://0",
}

local FontURLs = {
	FontAwesome = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/FontAwesome.ttf",
	Museo500    = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/Museo500.ttf",
	Museo900    = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/Museo900.ttf",
}

local function LoadFont(name)
	local ok, result = pcall(function()
		local folder = "NeverloseUI"
		if isfolder and not isfolder(folder) then makefolder(folder) end
		local ttf = folder .. "/" .. name .. ".ttf"
		if not (isfile and isfile(ttf)) then
			writefile(ttf, game:HttpGet(FontURLs[name]))
		end
		local json = folder .. "/" .. name .. ".json"
		writefile(json, game:GetService("HttpService"):JSONEncode({
			name = name,
			faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(ttf) } },
		}))
		return Font.new(getcustomasset(json), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	end)
	if ok then return result end
	return nil
end

local Fonts = {
	Museo500    = LoadFont("Museo500"),
	Museo900    = LoadFont("Museo900"),
	FontAwesome = LoadFont("FontAwesome"),
}

local function rgbf(r, g, b) return Color3.new(r, g, b) end
local Theme = {
	Accent        = rgbf(0.30, 0.49, 1.00),
	Text          = rgbf(1, 1, 1),
	TextDisabled  = rgbf(0.51, 0.52, 0.56),
	Border        = rgbf(1, 1, 1), BorderTransparency = 0.97,
	FrameInactive = rgbf(0.023, 0.039, 0.070),
	FrameActive   = rgbf(0.043, 0.070, 0.137),
	Button        = rgbf(0.031, 0.035, 0.058),
	ButtonHovered = rgbf(0.050, 0.054, 0.078),
	ButtonActive  = rgbf(0.070, 0.074, 0.098),
	GroupBoxBg    = rgbf(0.019, 0.035, 0.062),
	WindowBg      = Color3.fromRGB(2, 2, 2),
	Font          = Fonts.Museo500 or Enum.Font.GothamMedium,
	FontBold      = Fonts.Museo900 or Enum.Font.GothamBlack,
	TextSize      = 13,
}

local function New(class, props, children)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k == "Font" and typeof(v) == "Font" then
			o.FontFace = v
		elseif k ~= "Parent" then
			o[k] = v
		end
	end
	for _, c in ipairs(children or {}) do c.Parent = o end
	if props and props.Parent then o.Parent = props.Parent end
	return o
end

local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function Stroke(color, trans)
	return New("UIStroke", {
		Color = color or Theme.Border,
		Transparency = trans or Theme.BorderTransparency,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = 1,
	})
end

local function Tween(obj, t, props, style)
	local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function Label(props)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Theme.Font
	props.TextSize = props.TextSize or Theme.TextSize
	props.TextColor3 = props.TextColor3 or Theme.Text
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return New("TextLabel", props)
end

local function Icon(id, size, color, props)
	props = props or {}
	props.BackgroundTransparency = 1
	props.Image = id or ""
	props.ImageColor3 = color or Theme.Accent
	props.Size = UDim2.fromOffset(size, size)
	props.ScaleType = Enum.ScaleType.Fit
	return New("ImageLabel", props)
end

local function GetParentGui()
	local ok, hui = pcall(function() return gethui and gethui() end)
	if ok and hui then return hui end
	local ok2, core = pcall(function() return game:GetService("CoreGui") end)
	if ok2 and core then
		local test = pcall(function() local f = Instance.new("Folder"); f.Parent = core; f:Destroy() end)
		if test then return core end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function medicaoTexto(texto, largura, tamanhoTexto, fontObj)
	local ok, bounds = pcall(function()
		local params = Instance.new("GetTextBoundsParams")
		params.Text = tostring(texto or "")
		params.Size = tamanhoTexto or Theme.TextSize
		params.Width = math.max(largura or 200, 20)
		params.Font = (typeof(fontObj) == "Font") and fontObj or Font.fromEnum(Enum.Font.GothamMedium)
		return TextService:GetTextBoundsAsync(params)
	end)
	if ok and bounds then
		return math.max(16, math.ceil(bounds.Y) + 4)
	end
	local linhas = 1
	for _ in tostring(texto or ""):gmatch("\n") do linhas = linhas + 1 end
	local extra = math.floor(#tostring(texto or "") / 32)
	return math.max(16, (linhas + extra) * 16)
end

local Library = { Flags = {}, Icons = Icons, Theme = Theme, ToggleKey = Enum.KeyCode.Insert }
Library.__index = Library

function Library:CreateWindow(cfg)
	cfg = cfg or {}
	local Window = { Tabs = {}, CurrentTab = nil, Scale = 1, Closers = {} }

	local gui = New("ScreenGui", {
		Name = "NeverloseUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		IgnoreGuiInset = true,
		Parent = GetParentGui(),
	})
	Window.Gui = gui

	local useBlur = (cfg.BlurEnabled == true)
	local targetBlur = cfg.Blur or 12
	local blur = useBlur and New("BlurEffect", { Size = targetBlur, Name = "NeverloseBlur", Parent = Lighting }) or nil

	local main = New("Frame", {
		Name = "Main",
		Size = UDim2.fromOffset(690, 500),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	Window.Main = main

	local uiScale = New("UIScale", { Scale = 1, Parent = main })

	local function calcularEscalaAuto()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local escalaX = (vp.X * 0.92) / 690
		local escalaY = (vp.Y * 0.88) / 500
		return math.clamp(math.min(escalaX, escalaY, 1), 0.42, 1)
	end

	function Window:SetScale(escala)
		local s = math.clamp(escala or calcularEscalaAuto(), 0.4, 1.5)
		Window.Scale = s
		uiScale.Scale = s
	end

	Window:SetScale(cfg.Scale)

	if not cfg.Scale and workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			Window:SetScale(nil)
		end)
	end

	local function posicaoInicialMini()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		return UDim2.fromOffset(8, math.floor(vp.Y * 0.4))
	end

	local miniSquare = New("TextButton", {
		Name = "FoxHubMiniSquare",
		Size = UDim2.fromOffset(44, 44),
		Position = posicaoInicialMini(),
		BackgroundColor3 = Theme.FrameActive,
		AutoButtonColor = false,
		Visible = false,
		Text = cfg.MiniText or "FOX",
		Font = Theme.FontBold,
		TextSize = 12,
		TextColor3 = Theme.Accent,
		ZIndex = 100,
		Parent = gui,
	}, { Corner(8), Stroke(Theme.Accent, 0.35) })

	local function setVisivel(vis)
		if not vis then
			for _, fechar in ipairs(Window.Closers) do pcall(fechar) end
		end
		main.Visible = vis
		miniSquare.Visible = not vis
		if blur then
			Tween(blur, 0.25, { Size = (vis and useBlur) and targetBlur or 0 })
		end
	end

	do
		local sqDragging, sqMoved, sqStart, sqStartPos = false, false, nil, nil
		miniSquare.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sqDragging = true
				sqMoved = false
				sqStart = input.Position
				sqStartPos = miniSquare.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						sqDragging = false
					end
				end)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if sqDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local d = input.Position - sqStart
				if d.Magnitude > 6 then sqMoved = true end

				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
				local nx = math.clamp(sqStartPos.X.Offset + d.X, 0, vp.X - 44)
				local ny = math.clamp(sqStartPos.Y.Offset + d.Y, 0, vp.Y - 44)
				miniSquare.Position = UDim2.fromOffset(nx, ny)
			end
		end)
		miniSquare.MouseButton1Click:Connect(function()
			if not sqMoved then
				setVisivel(true)
			end
		end)
	end

	local function Panel(x, y, w, h, ox, oy, ew, eh, alpha)
		local clip = New("Frame", {
			Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
			BackgroundTransparency = 1, ClipsDescendants = true, BorderSizePixel = 0, Parent = main,
		})
		New("Frame", {
			Size = UDim2.fromOffset(w + ew, h + eh), Position = UDim2.fromOffset(ox, oy),
			BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = alpha, BorderSizePixel = 0, Parent = clip,
		}, { Corner(8) })
		return clip
	end

	Panel(0, 0, 170, 500, 0, 0, 10, 0, 0.1)
	local topbar = Panel(170, 0, 520, 60, -10, 0, 10, 10, 0.05)
	New("Frame", { Size = UDim2.fromOffset(520, 1), Position = UDim2.fromOffset(170, 60), BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = main })
	Panel(170, 61, 520, 439, -10, -10, 10, 10, 0)

	local title = cfg.Title or "FOX HUB"
	Label({ Text = title, Font = Theme.FontBold, TextSize = 26, TextColor3 = Theme.Accent,
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(170, 30), Position = UDim2.fromOffset(15, 17), Parent = main })
	Label({ Text = title, Font = Theme.FontBold, TextSize = 26, TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(170, 30), Position = UDim2.fromOffset(14, 17), Parent = main })

	local minBtn = New("TextButton", {
		Size = UDim2.fromOffset(26, 25), Position = UDim2.fromOffset(620, 20),
		BackgroundColor3 = Theme.Button, AutoButtonColor = false,
		Text = "_", Font = Theme.FontBold, TextSize = 13, TextColor3 = Theme.TextDisabled,
		ZIndex = 20, Parent = main,
	}, { Corner(4), Stroke() })
	minBtn.MouseButton1Click:Connect(function()
		setVisivel(false)
	end)

	local closeBtn = New("TextButton", {
		Size = UDim2.fromOffset(26, 25), Position = UDim2.fromOffset(651, 20),
		BackgroundColor3 = Color3.fromRGB(95, 22, 28), AutoButtonColor = false,
		Text = "X", Font = Theme.FontBold, TextSize = 12, TextColor3 = Theme.Text,
		ZIndex = 20, Parent = main,
	}, { Corner(4), Stroke() })
	closeBtn.MouseButton1Click:Connect(function()
		if cfg.OnClose then pcall(cfg.OnClose) end
		Window:Destroy()
	end)

	New("Frame", { Size = UDim2.fromOffset(170, 1), Position = UDim2.fromOffset(0, 450),
		BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.5, BorderSizePixel = 0, Parent = main })
	local av = New("ImageLabel", {
		Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(15, 460),
		BackgroundColor3 = Theme.FrameActive, Image = cfg.Avatar or Icons.avatar, Parent = main,
	}, { Corner(100) })
	if (cfg.Avatar or Icons.avatar) == "rbxassetid://0" then
		pcall(function()
			av.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
	end
	Label({ Text = cfg.User or LocalPlayer.Name, Size = UDim2.fromOffset(115, 14), Position = UDim2.fromOffset(50, 460), Parent = main })
	local till = Label({ Text = "Ver:", TextColor3 = Theme.TextDisabled, Size = UDim2.fromOffset(25, 14), Position = UDim2.fromOffset(50, 475), Parent = main })
	till.Size = UDim2.fromOffset(till.TextBounds.X + 4, 14)
	Label({ Text = cfg.Till or "Lifetime", TextColor3 = Theme.Accent, Size = UDim2.fromOffset(90, 14),
		Position = UDim2.fromOffset(50 + 26, 475), Parent = main })

	local tabList = New("Frame", {
		Size = UDim2.fromOffset(150, 380), Position = UDim2.fromOffset(10, 70),
		BackgroundTransparency = 1, Parent = main,
	}, { New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local order = 0
	local function nextOrder() order = order + 1 return order end

	local saveBtn = New("TextButton", {
		Size = UDim2.fromOffset(100, 25), Position = UDim2.fromOffset(190, 20),
		BackgroundColor3 = Theme.Button, AutoButtonColor = false, Text = "", Parent = main,
	}, { Corner(4), Stroke() })
	local saveIcon = Icon(Icons.save, 12, Theme.TextDisabled, { Position = UDim2.fromOffset(24, 6), Parent = saveBtn })
	local saveTxt = Label({ Text = "Save", TextColor3 = Theme.TextDisabled, Size = UDim2.fromOffset(50, 25), Position = UDim2.fromOffset(42, 0), Parent = saveBtn })
	saveBtn.MouseEnter:Connect(function() Tween(saveBtn, .15, { BackgroundColor3 = Theme.ButtonHovered }); saveTxt.TextColor3 = Theme.Text; saveIcon.ImageColor3 = Theme.Text end)
	saveBtn.MouseLeave:Connect(function() Tween(saveBtn, .15, { BackgroundColor3 = Theme.Button }); saveTxt.TextColor3 = Theme.TextDisabled; saveIcon.ImageColor3 = Theme.TextDisabled end)
	saveBtn.MouseButton1Down:Connect(function() Tween(saveBtn, .1, { BackgroundColor3 = Theme.ButtonActive }) end)
	saveBtn.MouseButton1Up:Connect(function() Tween(saveBtn, .1, { BackgroundColor3 = Theme.ButtonHovered }) end)
	saveBtn.MouseButton1Click:Connect(function() if cfg.OnSave then cfg.OnSave(Library.Flags) end end)

	local subHolder = New("Frame", { Size = UDim2.fromOffset(240, 25), Position = UDim2.fromOffset(300, 20), BackgroundTransparency = 1, Parent = main })

	local pageHolder = New("Frame", {
		Size = UDim2.fromOffset(490, 404), Position = UDim2.fromOffset(185, 76),
		BackgroundTransparency = 1, ClipsDescendants = true, Parent = main,
	})
	local fade = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = pageHolder })

	local function animatePage()
		pageHolder.Position = UDim2.fromOffset(185, 81)
		Tween(pageHolder, 0.25, { Position = UDim2.fromOffset(185, 76) })
	end
	Window.Animate = animatePage

	do
		local dragging, dragStart, startPos
		local dragArea = New("Frame", { Size = UDim2.fromOffset(170, 60), BackgroundTransparency = 1, Parent = main })
		local function begin(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging, dragStart, startPos = true, input.Position, main.Position
				input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
			end
		end
		dragArea.InputBegan:Connect(begin)
		topbar.InputBegan:Connect(begin)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local d = input.Position - dragStart
				main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)
	end

	UserInputService.InputBegan:Connect(function(input, gp)
		if not gp and input.KeyCode == Library.ToggleKey then
			setVisivel(not main.Visible)
		end
	end)

	function Window:AddCategory(name)
		if order > 0 then
			New("Frame", { Size = UDim2.fromOffset(150, 8), BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = tabList })
		end
		local t = Label({ Text = name, TextTransparency = 0.5, Size = UDim2.fromOffset(150, 16),
			LayoutOrder = nextOrder(), Parent = tabList })
		New("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = t })
	end

	function Window:AddTab(name, icon)
		local Tab = { Subtabs = {}, Current = nil }

		local btn = New("TextButton", {
			Size = UDim2.fromOffset(150, 30), BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 1,
			AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(), Parent = tabList,
		}, { Corner(5) })
		Icon(icon or "", 14, Theme.Accent, { Position = UDim2.fromOffset(10, 8), Parent = btn })
		Label({ Text = name, Size = UDim2.fromOffset(110, 30), Position = UDim2.fromOffset(35, 0), Parent = btn })

		local subBar = New("Frame", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Button, Visible = false, Parent = subHolder,
		}, { Corner(4), Stroke(), New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }) })

		Tab.Button, Tab.SubBar = btn, subBar

		local function layoutSubs()
			local n = #Tab.Subtabs
			subBar.Visible = n > 0 and Window.CurrentTab == Tab
			for _, s in ipairs(Tab.Subtabs) do s.Button.Size = UDim2.new(1 / math.max(n, 1), 0, 1, 0) end
		end

		function Tab:Select()
			if Window.CurrentTab == Tab then return end
			for _, fechar in ipairs(Window.Closers) do pcall(fechar) end
			for _, t in ipairs(Window.Tabs) do
				Tween(t.Button, .3, { BackgroundTransparency = 1 })
				t.SubBar.Visible = false
				for _, s in ipairs(t.Subtabs) do s.Page.Visible = false end
			end
			Window.CurrentTab = Tab
			Tween(btn, .3, { BackgroundTransparency = 0.5 })
			layoutSubs()
			if Tab.Current then Tab.Current.Page.Visible = true elseif Tab.Subtabs[1] then Tab.Subtabs[1]:Select() end
			animatePage()
		end
		btn.MouseButton1Click:Connect(function() Tab:Select() end)

		function Tab:AddSubtab(sname)
			local Sub = {}
			local sb = New("TextButton", {
				BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 1, AutoButtonColor = false,
				Text = sname, Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.TextDisabled,
				LayoutOrder = #Tab.Subtabs + 1, Parent = subBar,
			}, { Corner(4) })

			local page = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = fade })
			local function column(x)
				return New("ScrollingFrame", {
					Size = UDim2.fromOffset(241, 404), Position = UDim2.fromOffset(x, 0),
					BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
					CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = page,
				}, { New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
			end
			Sub.Left, Sub.Right = column(0), column(249)
			Sub.Button, Sub.Page = sb, page

			function Sub:Select()
				for _, fechar in ipairs(Window.Closers) do pcall(fechar) end
				for _, s in ipairs(Tab.Subtabs) do
					s.Page.Visible = false
					Tween(s.Button, .3, { BackgroundTransparency = 1 })
					s.Button.TextColor3 = Theme.TextDisabled
				end
				Tab.Current = Sub
				page.Visible = true
				Tween(sb, .3, { BackgroundTransparency = 0.2 })
				sb.TextColor3 = Theme.Text
				animatePage()
			end
			sb.MouseButton1Click:Connect(function() Sub:Select() end)

			function Sub:AddGroup(gname, gicon, side, height)
				local col = (side == "Right") and Sub.Right or Sub.Left
				local G = {}
				local holder = New("Frame", {
					Size = UDim2.fromOffset(241, height or 404), BackgroundTransparency = 1,
					LayoutOrder = #col:GetChildren(), Parent = col,
				})
				local tx = 12
				if gicon then
					Icon(gicon, 12, Theme.Text, { Position = UDim2.fromOffset(12, 2), ImageTransparency = 0.5, Parent = holder })
					tx = 28
				end
				Label({ Text = gname, TextTransparency = 0.5, Size = UDim2.fromOffset(200, 16), Position = UDim2.fromOffset(tx, 0), Parent = holder })
				local box = New("Frame", {
					Size = UDim2.new(1, 0, 1, -20), Position = UDim2.fromOffset(0, 20),
					BackgroundColor3 = Theme.GroupBoxBg, BorderSizePixel = 0, Parent = holder,
				}, { Corner(6), Stroke() })
				local list = New("ScrollingFrame", {
					Size = UDim2.new(1, -24, 1, -1), Position = UDim2.fromOffset(12, 1),
					BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
					ScrollBarImageColor3 = Theme.Accent,
					CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = box,
				}, {
					New("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
					New("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
				})
				local n = 0
				local function row(h)
					n = n + 1
					return New("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = n, Parent = list })
				end
				local function flag(f, v) if f then Library.Flags[f] = v end end

				function G:AddCheckbox(o)
					o = type(o) == "string" and { Name = o } or o
					local state = o.Default or false
					local r = row(17)
					local lbl = Label({ Text = o.Name, Size = UDim2.new(1, -40, 1, 0), TextColor3 = state and Theme.Text or Theme.TextDisabled, Parent = r })
					local sw = New("TextButton", {
						Size = UDim2.fromOffset(30, 17), Position = UDim2.new(1, -30, 0, 0),
						BackgroundColor3 = Theme.FrameInactive, AutoButtonColor = false, Text = "", Parent = r,
					}, { Corner(10), Stroke() })
					local knob = New("Frame", {
						Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0, 8, 0.5, 0), BackgroundColor3 = Theme.TextDisabled, Parent = sw,
					}, { Corner(7) })
					local obj = {}
					function obj:Set(v)
						state = v
						Tween(sw, .25, { BackgroundColor3 = v and Theme.FrameActive or Theme.FrameInactive })
						Tween(knob, .25, { Position = UDim2.new(0, v and 22 or 8, 0.5, 0), BackgroundColor3 = v and Theme.Accent or Theme.TextDisabled })
						lbl.TextColor3 = v and Theme.Text or Theme.TextDisabled
						flag(o.Flag, v)
						if o.Callback then task.spawn(o.Callback, v) end
					end
					function obj:Get() return state end
					sw.MouseButton1Click:Connect(function() obj:Set(not state) end)
					if state then sw.BackgroundColor3 = Theme.FrameActive; knob.Position = UDim2.new(0, 22, 0.5, 0); knob.BackgroundColor3 = Theme.Accent end
					flag(o.Flag, state)
					return obj
				end

				function G:AddDropdown(o)
					local items = o.Items or {}
					local sel = o.Default or items[1]
					local r = row(22)
					r.ZIndex = 10
					Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -135, 1, 0), Parent = r })
					local box = New("TextButton", {
						Size = UDim2.fromOffset(130, 22), Position = UDim2.new(1, -130, 0, 0),
						BackgroundColor3 = Theme.FrameInactive, AutoButtonColor = false,
						Active = true, ZIndex = 11, Text = "", Parent = r,
					}, { Corner(3), Stroke() })
					local pv = Label({
						Text = tostring(sel or ""), TextColor3 = Theme.Text, ClipsDescendants = true,
						Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(4, 0), ZIndex = 12, Parent = box,
					})
					Label({
						Text = "▼", TextSize = 9, TextXAlignment = Enum.TextXAlignment.Center,
						Size = UDim2.fromOffset(14, 22), Position = UDim2.new(1, -17, 0, 0), ZIndex = 12, Parent = box,
					})

					local itemH = 22
					local popup = New("ScrollingFrame", {
						Visible = false, ZIndex = 120, Size = UDim2.fromOffset(130, 0),
						BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 0.05, BorderSizePixel = 0,
						ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Accent,
						CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = gui,
					}, { Corner(4), Stroke(Theme.Accent, 0.35), New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
					local popScale = New("UIScale", { Scale = Window.Scale, Parent = popup })

					local obj, open, openedAt = {}, false, 0
					local function build()
						for _, c in ipairs(popup:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
						for i, it in ipairs(items) do
							local b = New("TextButton", {
								Size = UDim2.new(1, 0, 0, itemH),
								BackgroundColor3 = (it == sel) and Theme.FrameActive or Theme.FrameInactive,
								BackgroundTransparency = (it == sel) and 0.1 or 0.25,
								AutoButtonColor = false, ZIndex = 121,
								Text = "  " .. tostring(it), Font = Theme.Font, TextSize = Theme.TextSize,
								TextColor3 = (it == sel) and Theme.Text or Theme.TextDisabled,
								TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i, Parent = popup,
							})
							b.MouseButton1Click:Connect(function() obj:Set(it); obj:Close() end)
						end
					end
					function obj:Close()
						if not open then return end
						open = false
						popup.Visible = false
						popup.Size = UDim2.fromOffset(130, 0)
					end
					function obj:Open()
						for _, fechar in ipairs(Window.Closers) do pcall(fechar) end
						local s = Window.Scale or 1
						popScale.Scale = s
						build()
						local ap = box.AbsolutePosition
						popup.Position = UDim2.fromOffset(ap.X, ap.Y + (24 * s))
						popup.Size = UDim2.fromOffset(130, math.min(#items, 7) * itemH)
						popup.Visible = true
						open = true
						openedAt = os.clock()
					end
					function obj:Set(v)
						sel = v; pv.Text = tostring(v)
						flag(o.Flag, v)
						if o.Callback then task.spawn(o.Callback, v) end
					end
					function obj:Get() return sel end
					box.MouseButton1Click:Connect(function() if open then obj:Close() else obj:Open() end end)
					table.insert(Window.Closers, function() obj:Close() end)
					UserInputService.InputBegan:Connect(function(i)
						if not open or (os.clock() - openedAt) < 0.15 then return end
						if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
							local m, p, s = i.Position, popup.AbsolutePosition, popup.AbsoluteSize
							local b, bs = box.AbsolutePosition, box.AbsoluteSize
							local inPop = m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
							local inBox = m.X >= b.X and m.X <= b.X + bs.X and m.Y >= b.Y and m.Y <= b.Y + bs.Y
							if not inPop and not inBox then obj:Close() end
						end
					end)
					flag(o.Flag, sel)
					return obj
				end

				function G:AddButton(o)
					o = type(o) == "string" and { Name = o } or o
					local r = row(25)
					local b = New("TextButton", {
						Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Button, AutoButtonColor = false,
						Text = o.Name, Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.TextDisabled, Parent = r,
					}, { Corner(4), Stroke() })
					b.MouseEnter:Connect(function() Tween(b, .15, { BackgroundColor3 = Theme.ButtonHovered }); b.TextColor3 = Theme.Text end)
					b.MouseLeave:Connect(function() Tween(b, .15, { BackgroundColor3 = Theme.Button }); b.TextColor3 = Theme.TextDisabled end)
					b.MouseButton1Down:Connect(function() Tween(b, .1, { BackgroundColor3 = Theme.ButtonActive }) end)
					b.MouseButton1Up:Connect(function() Tween(b, .1, { BackgroundColor3 = Theme.ButtonHovered }) end)
					b.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
					return b
				end

				function G:AddLabel(text)
					local h = medicaoTexto(text, 217, Theme.TextSize, Theme.Font)
					local r = row(h)
					local lbl = Label({ Text = text, TextColor3 = Theme.TextDisabled, Size = UDim2.fromScale(1, 1), TextWrapped = true, Parent = r })
					return {
						Set = function(_, v)
							local novo = tostring(v)
							lbl.Text = novo
							r.Size = UDim2.new(1, 0, 0, medicaoTexto(novo, 217, Theme.TextSize, Theme.Font))
						end,
					}
				end

				return G
			end

			table.insert(Tab.Subtabs, Sub)
			layoutSubs()
			if Window.CurrentTab == Tab and not Tab.Current then Sub:Select() end
			return Sub
		end

		function Tab:AddGroup(...)
			Tab._default = Tab._default or Tab:AddSubtab("General")
			return Tab._default:AddGroup(...)
		end

		table.insert(Window.Tabs, Tab)
		if not Window.CurrentTab then Tab:Select() end
		return Tab
	end

	function Window:Destroy()
		if blur then pcall(function() blur:Destroy() end) end
		pcall(function() gui:Destroy() end)
	end

	return Window
end

local function criarJanela(cfg)
	local raw = Library:CreateWindow({
		Title = cfg.Title or "FOX HUB",
		User = cfg.User or LocalPlayer.Name,
		Till = cfg.Till or "Lifetime",
		Scale = cfg.Scale,
		MiniText = cfg.MiniText,
		BlurEnabled = cfg.BlurEnabled == true,
		Blur = cfg.Blur or 12,
		OnSave = cfg.OnSave,
		OnClose = cfg.OnClose,
	})

	if cfg.Category then
		raw:AddCategory(cfg.Category)
	end

	local ui = { Raw = raw, Icons = Icons }

	function ui:CreateTab(nome, icone, subtab, lado)
		local tab = raw:AddTab(nome, icone)
		local sub = tab:AddSubtab(subtab or "General")
		local grp = sub:AddGroup(nome, icone, lado or "Left")

		local tApi = { RawTab = tab, RawSub = sub, RawGroup = grp }
		function tApi:CreateLabel(texto) return grp:AddLabel(texto) end
		function tApi:CreateToggle(o)
			return grp:AddCheckbox({
				Name = o.Name,
				Default = o.CurrentValue or o.Default or false,
				Flag = o.Flag,
				Callback = o.Callback,
			})
		end
		function tApi:CreateDropdown(o)
			return grp:AddDropdown({
				Name = o.Name,
				Items = o.Options or o.Items or {},
				Default = (type(o.CurrentOption) == "table" and o.CurrentOption[1]) or o.CurrentOption or o.Default,
				Flag = o.Flag,
				Callback = function(v) if o.Callback then o.Callback({ v }) end end,
			})
		end
		function tApi:CreateButton(o)
			return grp:AddButton({ Name = o.Name, Callback = o.Callback })
		end
		return tApi
	end

	function ui:SetScale(escala) raw:SetScale(escala) end
	function ui:Destroy() raw:Destroy() end
	return ui
end

return {
	Library = Library,
	criarJanela = criarJanela,
	Icons = Icons,
}
