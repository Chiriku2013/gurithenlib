--[[
    Gurithen Lib 3.0 — Premium Edition
    Sidebar navigation • Liquid Island • Premium effects

    API tương thích 100% với bản 2.0 (Fluent-style).
    Bổ sung:
      • Sidebar cột trái + indicator trượt + nút thu gọn
      • Liquid Island (Dynamic Island) với intro animation premium
      • Sửa triệt để drag/scroll trên mobile (ElasticBehavior.Never + CanvasSize chuẩn)
      • Căn giữa tuyệt đối (IgnoreGuiInset + AnchorPoint 0.5)
      • Theme tối giản, sang trọng, phân tầng rõ ràng
      • 35+ hiệu ứng tinh tế (ripple, glow, hover, morph, particle, sound...)
      • Chữ to, dễ đọc hơn
]]
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Run = game:GetService("RunService")
local Stats = game:GetService("Stats")
local SoundService = game:GetService("SoundService")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local rgb, u2, v2 = Color3.fromRGB, UDim2.new, Vector2.new
local off, scl = UDim2.fromOffset, UDim2.fromScale

local Library = {
	Version = "3.0.0", Name = "Gurithen Lib",
	Options = {}, Themes = {}, Theme = "Aurora",
	Unloaded = false, UseAcrylic = false, Acrylic = false, Transparency = false,
	MinimizeKey = Enum.KeyCode.LeftControl, MinimizeKeybind = nil,
	Effects = {
		Ripple = true, Glow = true, Particles = false, Border = false,
		Sound = true, Hover = true, Intro = true,
	},
	IslandMode = "Always", -- "Always" | "IntroOnly"
	NotifyStyle = "Both", -- "Both" | "Island" | "Toast" | "Off"
	GlassStyle = "Liquid26", -- "Off" | "Frosted" | "Liquid26"
	IsSidebarCollapsed = false,
}

---------------------------------------------------------------- THEMES (tinh tế hơn — phân tầng rõ)
local ThemeData, themes = {}, Library.Themes
local function theme(name, accent, accent2, bg, bg2, sidebar, card, element, text, sub, head, body, radius, border, particle)
	ThemeData[name] = {
		Accent = accent, Accent2 = accent2,
		Bg = bg, Bg2 = bg2,
		Sidebar = sidebar, Card = card, Element = element,
		Text = text, Sub = sub,
		Head = head, Body = body,
		Radius = radius, Border = border, Particle = particle,
	}
	table.insert(themes, name)
end
local F = Enum.Font

-- Aurora: xanh lam dịu, tối chuyên nghiệp
theme("Aurora",    rgb(90, 170, 215),   rgb(135, 125, 210),  rgb(16, 20, 28),   rgb(22, 30, 42),   rgb(11, 14, 20),  rgb(28, 36, 50),   rgb(20, 26, 36),  rgb(230, 240, 250), rgb(125, 145, 170), F.GothamBold, F.GothamMedium, 14, 1, "✦")
-- NeonCity: tím/hồng cyberpunk dịu
theme("NeonCity",  rgb(200, 90, 175),   rgb(105, 155, 245),  rgb(15, 12, 22),   rgb(22, 17, 33),   rgb(10, 8, 16),   rgb(27, 21, 41),   rgb(19, 15, 31),  rgb(240, 230, 250), rgb(148, 130, 178), F.GothamBold, F.GothamMedium, 4, 1.5, "|")
-- Terminal: xanh matrix
theme("Terminal",  rgb(80, 190, 115),   rgb(45, 130, 70),    rgb(7, 11, 9),     rgb(11, 17, 13),   rgb(4, 7, 5),     rgb(17, 25, 19),   rgb(11, 17, 13),  rgb(178, 238, 198), rgb(78, 138, 98),  F.Code, F.Code, 0, 1, "1")
-- Candy: hồng/cream dịu
theme("Candy",     rgb(235, 110, 165),  rgb(255, 168, 105),  rgb(253, 240, 245),rgb(255, 250, 240),rgb(248, 228, 238),rgb(255, 255, 255),rgb(250, 243, 249),rgb(60, 30, 50),   rgb(150, 110, 140), F.FredokaOne, F.Nunito, 20, 1.5, "♥")
-- BloodMoon: đỏ sâu, horror
theme("BloodMoon", rgb(200, 55, 65),    rgb(115, 22, 32),    rgb(11, 7, 9),     rgb(21, 11, 13),   rgb(8, 4, 6),     rgb(29, 17, 19),   rgb(19, 13, 15),  rgb(230, 210, 210), rgb(150, 100, 100), F.Merriweather, F.Gotham, 6, 1.2, "•")
-- Royal: vàng gold trên navy
theme("Royal",     rgb(205, 165, 85),   rgb(145, 105, 55),   rgb(15, 13, 22),   rgb(23, 19, 33),   rgb(11, 9, 16),   rgb(31, 25, 42),   rgb(21, 17, 31),  rgb(240, 230, 210), rgb(158, 138, 118), F.Merriweather, F.Gotham, 10, 1.4, "✧")
-- Frost: xanh băng sạch sẽ
theme("Frost",     rgb(60, 135, 215),   rgb(95, 185, 235),   rgb(235, 242, 252),rgb(250, 253, 255),rgb(225, 235, 250),rgb(255, 255, 255),rgb(245, 250, 255),rgb(22, 42, 68),   rgb(108, 132, 172), F.Jura, F.GothamMedium, 14, 1, "❄")
-- Inferno: cam/lửa ấm
theme("Inferno",   rgb(225, 130, 55),   rgb(195, 68, 58),    rgb(17, 11, 9),    rgb(27, 17, 13),   rgb(12, 8, 6),    rgb(37, 23, 17),   rgb(23, 15, 11),  rgb(250, 230, 210), rgb(178, 138, 108), F.Oswald, F.GothamMedium, 8, 1.5, "▲")
-- Mono: đen trắng tối giản
theme("Mono",      rgb(215, 215, 215),  rgb(135, 135, 135),  rgb(9, 9, 9),      rgb(17, 17, 17),   rgb(5, 5, 5),     rgb(25, 25, 25),   rgb(13, 13, 13),  rgb(240, 240, 240), rgb(138, 138, 138), F.GothamBlack, F.Gotham, 0, 1, "■")

local Alias = { Gurithen = "Aurora", Cyberpunk = "NeonCity", Matrix = "Terminal", Blood = "BloodMoon", Dark = "Aurora", Darker = "Mono", Light = "Frost", Aqua = "Aurora", Amethyst = "Royal", Rose = "Candy" }

local accentOverride
local function T() return ThemeData[Library.Theme] end
local function A() return accentOverride or T().Accent end
local function onAccent()
	local c = A()
	return (c.R * 0.3 + c.G * 0.59 + c.B * 0.11) > 0.58 and rgb(14, 14, 20) or rgb(255, 255, 255)
end
local function blend(c1, c2, a)
	return Color3.new(c1.R + (c2.R - c1.R) * a, c1.G + (c2.G - c1.G) * a, c1.B + (c2.B - c1.B) * a)
end
local function lighter(c) return blend(c, Color3.new(1, 1, 1), 0.18) end
local function darker(c) return blend(c, Color3.new(0, 0, 0), 0.2) end
local function alpha(c, a) return Color3.new(c.R, c.G, c.B), a end

---------------------------------------------------------------- CORE
local registry, hooks, connections = {}, {}, {}
local activeDrags = {} -- stop() of every drag in progress
local scrollLocks = {} -- ScrollingFrame -> { count, was }
local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end
local function make(class, props, children)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	if o:IsA("GuiButton") then o.AutoButtonColor = false end
	if o:IsA("TextLabel") then o.BackgroundTransparency = 1 end
	if o:IsA("ImageLabel") then o.BackgroundTransparency = 1 end
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else o[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = o end
	o.Parent = parent
	return o
end
local function paint(obj, fn)
	if not registry[obj] then
		registry[obj] = {}
		obj.Destroying:Connect(function() registry[obj] = nil end)
	end
	table.insert(registry[obj], fn)
	fn(obj, T())
	return obj
end
local function repaint()
	for obj, fns in pairs(registry) do
		if obj.Parent then
			for _, fn in ipairs(fns) do fn(obj, T()) end
		end
	end
	for _, hook in ipairs(hooks) do hook() end
end
local function tween(o, time, props, style, dir)
	local t = Tween:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end
local function corner(parent, k)
	local c = make("UICorner", { Parent = parent })
	paint(c, function(o, t)
		if k == true then
			o.CornerRadius = t.Radius == 0 and UDim.new(0, 0) or UDim.new(1, 0)
		else
			o.CornerRadius = UDim.new(0, math.floor(t.Radius * (k or 1)))
		end
	end)
	return c
end
local function stroke(parent, transparency, useAccent)
	local s = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = transparency or 0.7, Parent = parent })
	paint(s, function(o, t)
		o.Color = useAccent and A() or blend(t.Text, t.Bg, 0.75)
		o.Thickness = t.Border
	end)
	return s
end
local function gradient(parent, rotation)
	local g = make("UIGradient", { Rotation = rotation or 0, Parent = parent })
	paint(g, function(o, t) o.Color = ColorSequence.new(A(), t.Accent2) end)
	return g
end
local function label(props, heading, dim)
	props.TextSize = props.TextSize or 14
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	local l = make("TextLabel", props)
	paint(l, function(o, t)
		o.Font = heading and t.Head or t.Body
		o.TextColor3 = dim and t.Sub or t.Text
	end)
	return l
end
local function list(parent, padding, horizontal)
	return make("UIListLayout", {
		Padding = UDim.new(0, padding), SortOrder = Enum.SortOrder.LayoutOrder, Parent = parent,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
	})
end
local function pad(parent, x, y)
	make("UIPadding", {
		PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, y), PaddingBottom = UDim.new(0, y), Parent = parent,
	})
end
local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

-- SOUND: hiệu ứng âm thanh tinh tế (bật/tắt qua Library.Effects.Sound)
local SOUND_CLICK = "rbxasset://sounds/electronicpingshort.wav"
local function playSound(pitch, volume)
	if not Library.Effects.Sound then return end
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = SOUND_CLICK
		s.Volume = volume or 0.22
		s.PlaybackSpeed = pitch or 1
		s.Parent = SoundService
		s:Play()
		game:GetService("Debris"):AddItem(s, 1.5)
	end)
end

-- locks every ScrollingFrame above handle (reference counted), returns the unlock function
local function lockScroll(handle)
	local locked = {}
	local node = handle:FindFirstAncestorWhichIsA("ScrollingFrame")
	while node do
		local info = scrollLocks[node]
		if not info then
			info = { count = 0, was = node.ScrollingEnabled }
			scrollLocks[node] = info
		end
		info.count = info.count + 1
		node.ScrollingEnabled = false
		table.insert(locked, node)
		node = node:FindFirstAncestorWhichIsA("ScrollingFrame")
	end
	local released = false
	return function()
		if released then return end
		released = true
		for _, sf in ipairs(locked) do
			local info = scrollLocks[sf]
			if info then
				info.count = info.count - 1
				if info.count <= 0 then
					scrollLocks[sf] = nil
					sf.ScrollingEnabled = info.was
				end
			end
		end
	end
end

-- DRAG: token-based, chỉ lock scroll khi thực sự chạm element và nhả scroll đúng cách
local function drag(handle, began, moved, ended, axis, opts)
	opts = opts or {}
	local busy = false
	local threshold = opts.threshold or 6
	connect(handle.InputBegan, function(input)
		if busy or not isPress(input) then return end
		if opts.ignore and opts.ignore(input) then return end
		busy = true
		local touch = input.UserInputType == Enum.UserInputType.Touch
		local start = v2(input.Position.X, input.Position.Y)
		local scroll = handle:FindFirstAncestorWhichIsA("ScrollingFrame")
		local startCanvas = scroll and scroll.CanvasPosition
		local active, done, unlock = false, false, nil
		local conns = {}
		local function activate()
			if active then return end
			active = true
			unlock = lockScroll(handle)
			if began then began(input) end
		end
		local function stop(cancelled)
			if done then return end
			done, busy = true, false
			activeDrags[stop] = nil
			for _, c in ipairs(conns) do c:Disconnect() end
			local isTap = not active and not cancelled and (not scroll or scroll.CanvasPosition == startCanvas)
			if isTap then
				if opts.tap then
					opts.tap(input)
				elseif axis then
					activate()
				end
			end
			if unlock then unlock() end
			if active and ended then ended(cancelled) end
		end
		activeDrags[stop] = true
		table.insert(conns, UIS.InputChanged:Connect(function(i)
			local mine = (touch and i == input) or (not touch and i.UserInputType == Enum.UserInputType.MouseMovement)
			if not mine then return end
			if not active then
				local d = v2(i.Position.X, i.Position.Y) - start
				if d.Magnitude < threshold then return end
				if axis == "x" and math.abs(d.Y) > math.abs(d.X) then stop(true) return end
				activate()
			end
			moved(i)
		end))
		table.insert(conns, UIS.InputEnded:Connect(function(i)
			if i == input or (not touch and i.UserInputType == Enum.UserInputType.MouseButton1) then stop() end
		end))
		table.insert(conns, input:GetPropertyChangedSignal("UserInputState"):Connect(function()
			if input.UserInputState == Enum.UserInputState.End then stop()
			elseif input.UserInputState == Enum.UserInputState.Cancel then stop(true) end
		end))
		table.insert(conns, UIS.WindowFocusReleased:Connect(function() stop(true) end))
		table.insert(conns, handle.Destroying:Connect(function() stop(true) end))
		if not axis and not opts.defer then activate() end
	end)
end

function Library:SafeCallback(fn, ...)
	if not fn then return end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = pcall(fn, table.unpack(args, 1, args.n))
		if not ok then
			warn("[Gurithen] " .. tostring(err))
		end
	end)
end

---------------------------------------------------------------- ICONS
local ICONS = "accessibility=10709751939;activity=10709752035;air-vent=10709752131;airplay=10709752254;alarm-check=10709752405;alarm-clock=10709752630;alarm-clock-off=10709752508;alarm-minus=10709752732;alarm-plus=10709752825;album=10709752906;alert-circle=10709752996;alert-octagon=10709753064;alert-triangle=10709753149;align-center=10709753570;align-center-horizontal=10709753272;align-center-vertical=10709753421;align-end-horizontal=10709753692;align-end-vertical=10709753808;align-horizontal-distribute-center=10747779791;align-horizontal-distribute-end=10747784534;align-horizontal-distribute-start=10709754118;align-horizontal-justify-center=10709754204;align-horizontal-justify-end=10709754317;align-horizontal-justify-start=10709754436;align-horizontal-space-around=10709754590;align-horizontal-space-between=10709754749;align-justify=10709759610;align-left=10709759764;align-right=10709759895;align-start-horizontal=10709760051;align-start-vertical=10709760244;align-vertical-distribute-center=10709760351;align-vertical-distribute-end=10709760434;align-vertical-distribute-start=10709760612;align-vertical-justify-center=10709760814;align-vertical-justify-end=10709761003;align-vertical-justify-start=10709761176;align-vertical-space-around=10709761324;align-vertical-space-between=10709761434;anchor=10709761530;angry=10709761629;annoyed=10709761722;aperture=10709761813;apple=10709761889;archive=10709762233;archive-restore=10709762058;armchair=10709762327;arrow-big-down=10747796644;arrow-big-left=10709762574;arrow-big-right=10709762727;arrow-big-up=10709762879;arrow-down=10709767827;arrow-down-circle=10709763034;arrow-down-left=10709767656;arrow-down-right=10709767750;arrow-left=10709768114;arrow-left-circle=10709767936;arrow-left-right=10709768019;arrow-right=10709768347;arrow-right-circle=10709768226;arrow-up=10709768939;arrow-up-circle=10709768432;arrow-up-down=10709768538;arrow-up-left=10709768661;arrow-up-right=10709768787;asterisk=10709769095;at-sign=10709769286;award=10709769406;axe=10709769508;axis-3d=10709769598;baby=10709769732;backpack=10709769841;baggage-claim=10709769935;banana=10709770005;banknote=10709770178;bar-chart=10709773755;bar-chart-2=10709770317;bar-chart-3=10709770431;bar-chart-4=10709770560;bar-chart-horizontal=10709773669;barcode=10747360675;baseline=10709773863;bath=10709773963;battery=10709774640;battery-charging=10709774068;battery-full=10709774206;battery-low=10709774370;battery-medium=10709774513;beaker=10709774756;bed=10709775036;bed-double=10709774864;bed-single=10709774968;beer=10709775167;bell=10709775704;bell-minus=10709775241;bell-off=10709775320;bell-plus=10709775448;bell-ring=10709775560;bike=10709775894;binary=10709776050;bitcoin=10709776126;bluetooth=10709776655;bluetooth-connected=10709776240;bluetooth-off=10709776344;bluetooth-searching=10709776501;bold=10747813908;bomb=10709781460;bone=10709781605;book=10709781824;book-open=10709781717;bookmark=10709782154;bookmark-minus=10709781919;bookmark-plus=10709782044;bot=10709782230;box=10709782497;box-select=10709782342;boxes=10709782582;briefcase=10709782662;brush=10709782758;bug=10709782845;building=10709783051;building-2=10709782939;bus=10709783137;cake=10709783217;calculator=10709783311;calendar=10709789505;calendar-check=10709783474;calendar-check-2=10709783392;calendar-clock=10709783577;calendar-days=10709783673;calendar-heart=10709783835;calendar-minus=10709783959;calendar-off=10709788784;calendar-plus=10709788937;calendar-range=10709789053;calendar-search=10709789200;calendar-x=10709789407;calendar-x-2=10709789329;camera=10709789686;camera-off=10747822677;car=10709789810;carrot=10709789960;cast=10709790097;charge=10709790202;check=10709790644;check-circle=10709790387;check-circle-2=10709790298;check-square=10709790537;chef-hat=10709790757;cherry=10709790875;chevron-down=10709790948;chevron-first=10709791015;chevron-last=10709791130;chevron-left=10709791281;chevron-right=10709791437;chevron-up=10709791523;chevrons-down=10709796864;chevrons-down-up=10709791632;chevrons-left=10709797151;chevrons-left-right=10709797006;chevrons-right=10709797382;chevrons-right-left=10709797274;chevrons-up=10709797622;chevrons-up-down=10709797508;chrome=10709797725;circle=10709798174;circle-dot=10709797837;circle-ellipsis=10709797985;circle-slashed=10709798100;citrus=10709798276;clapperboard=10709798350;clipboard=10709799288;clipboard-check=10709798443;clipboard-copy=10709798574;clipboard-edit=10709798682;clipboard-list=10709798792;clipboard-signature=10709798890;clipboard-type=10709798999;clipboard-x=10709799124;clock=10709805144;clock-1=10709799535;clock-10=10709799718;clock-11=10709799818;clock-12=10709799962;clock-2=10709803876;clock-3=10709803989;clock-4=10709804164;clock-5=10709804291;clock-6=10709804435;clock-7=10709804599;clock-8=10709804784;clock-9=10709804996;cloud=10709806740;cloud-cog=10709805262;cloud-drizzle=10709805371;cloud-fog=10709805477;cloud-hail=10709805596;cloud-lightning=10709805727;cloud-moon=10709805942;cloud-moon-rain=10709805838;cloud-off=10709806060;cloud-rain=10709806277;cloud-rain-wind=10709806166;cloud-snow=10709806374;cloud-sun=10709806631;cloud-sun-rain=10709806475;cloudy=10709806859;clover=10709806995;code=10709810463;code-2=10709807111;codepen=10709810534;codesandbox=10709810676;coffee=10709810814;cog=10709810948;coins=10709811110;columns=10709811261;command=10709811365;compass=10709811445;component=10709811595;concierge-bell=10709811706;connection=10747361219;contact=10709811834;contrast=10709811939;cookie=10709812067;copy=10709812159;copyleft=10709812251;copyright=10709812311;corner-down-left=10709812396;corner-down-right=10709812485;corner-left-down=10709812632;corner-left-up=10709812784;corner-right-down=10709812939;corner-right-up=10709813094;corner-up-left=10709813185;corner-up-right=10709813281;cpu=10709813383;croissant=10709818125;crop=10709818245;cross=10709818399;crosshair=10709818534;crown=10709818626;cup-soda=10709818763;curly-braces=10709818847;currency=10709818931;database=10709818996;delete=10709819059;diamond=10709819149;dice-1=10709819266;dice-2=10709819361;dice-3=10709819508;dice-4=10709819670;dice-5=10709819801;dice-6=10709819896;dices=10723343321;diff=10723343416;disc=10723343537;divide=10723343805;divide-circle=10723343636;divide-square=10723343737;dollar-sign=10723343958;download=10723344270;download-cloud=10723344088;droplet=10723344432;droplets=10734883356;drumstick=10723344737;edit=10734883598;edit-2=10723344885;edit-3=10723345088;egg=10723345518;egg-fried=10723345347;electricity=10723345749;electricity-off=10723345643;equal=10723345990;equal-not=10723345866;eraser=10723346158;euro=10723346372;expand=10723346553;external-link=10723346684;eye=10723346959;eye-off=10723346871;factory=10723347051;fan=10723354359;fast-forward=10723354521;feather=10723354671;figma=10723354801;file=10723374641;file-archive=10723354921;file-audio=10723355148;file-audio-2=10723355026;file-axis-3d=10723355272;file-badge=10723355622;file-badge-2=10723355451;file-bar-chart=10723355887;file-bar-chart-2=10723355746;file-box=10723355989;file-check=10723356210;file-check-2=10723356100;file-clock=10723356329;file-code=10723356507;file-cog=10723356830;file-cog-2=10723356676;file-diff=10723357039;file-digit=10723357151;file-down=10723357322;file-edit=10723357495;file-heart=10723357637;file-image=10723357790;file-input=10723357933;file-json=10723364435;file-json-2=10723364361;file-key=10723364605;file-key-2=10723364515;file-line-chart=10723364725;file-lock=10723364957;file-lock-2=10723364861;file-minus=10723365254;file-minus-2=10723365086;file-output=10723365457;file-pie-chart=10723365598;file-plus=10723365877;file-plus-2=10723365766;file-question=10723365987;file-scan=10723366167;file-search=10723366550;file-search-2=10723366340;file-signature=10723366741;file-spreadsheet=10723366962;file-symlink=10723367098;file-terminal=10723367244;file-text=10723367380;file-type=10723367606;file-type-2=10723367509;file-up=10723367734;file-video=10723373884;file-video-2=10723367834;file-volume=10723374172;file-volume-2=10723374030;file-warning=10723374276;file-x=10723374544;file-x-2=10723374378;files=10723374759;film=10723374981;filter=10723375128;fingerprint=10723375250;flag=10723375890;flag-off=10723375443;flag-triangle-left=10723375608;flag-triangle-right=10723375727;flame=10723376114;flashlight=10723376471;flashlight-off=10723376365;flask-conical=10734883986;flask-round=10723376614;flip-horizontal=10723376884;flip-horizontal-2=10723376745;flip-vertical=10723377138;flip-vertical-2=10723377026;flower=10747830374;flower-2=10723377305;focus=10723377537;folder=10723387563;folder-archive=10723384478;folder-check=10723384605;folder-clock=10723384731;folder-closed=10723384893;folder-cog=10723385213;folder-cog-2=10723385036;folder-down=10723385338;folder-edit=10723385445;folder-heart=10723385545;folder-input=10723385721;folder-key=10723385848;folder-lock=10723386005;folder-minus=10723386127;folder-open=10723386277;folder-output=10723386386;folder-plus=10723386531;folder-search=10723386787;folder-search-2=10723386674;folder-symlink=10723386930;folder-tree=10723387085;folder-up=10723387265;folder-x=10723387448;folders=10723387721;form-input=10723387841;forward=10723388016;frame=10723394389;framer=10723394565;frown=10723394681;fuel=10723394846;function-square=10723395041;gamepad=10723395457;gamepad-2=10723395215;gauge=10723395708;gavel=10723395896;gem=10723396000;ghost=10723396107;gift=10723396402;gift-card=10723396225;git-branch=10723396676;git-branch-plus=10723396542;git-commit=10723396812;git-compare=10723396954;git-fork=10723397049;git-merge=10723397165;git-pull-request=10723397431;git-pull-request-closed=10723397268;git-pull-request-draft=10734884302;glass=10723397788;glass-2=10723397529;glass-water=10723397678;glasses=10723397895;globe=10723404337;globe-2=10723398002;grab=10723404472;graduation-cap=10723404691;grape=10723404822;grid=10723404936;grip-horizontal=10723405090;grip-vertical=10723405236;hammer=10723405360;hand=10723405649;hand-metal=10723405508;hard-drive=10723405749;hard-hat=10723405859;hash=10723405975;haze=10723406078;headphones=10723406165;heart=10723406885;heart-crack=10723406299;heart-handshake=10723406480;heart-off=10723406662;heart-pulse=10723406795;help-circle=10723406988;hexagon=10723407092;highlighter=10723407192;history=10723407335;home=10723407389;hourglass=10723407498;ice-cream=10723414308;image=10723415040;image-minus=10723414487;image-off=10723414677;image-plus=10723414827;import=10723415205;inbox=10723415335;indent=10723415494;indian-rupee=10723415642;infinity=10723415766;info=10723415903;inspect=10723416057;italic=10723416195;japanese-yen=10723416363;joystick=10723416527;key=10723416652;keyboard=10723416765;lamp=10723417513;lamp-ceiling=10723416922;lamp-desk=10723417016;lamp-floor=10723417131;lamp-wall-down=10723417240;lamp-wall-up=10723417356;landmark=10723417608;languages=10723417703;laptop=10723423881;laptop-2=10723417797;lasso=10723424235;lasso-select=10723424058;laugh=10723424372;layers=10723424505;layout=10723425376;layout-dashboard=10723424646;layout-grid=10723424838;layout-list=10723424963;layout-template=10723425187;leaf=10723425539;library=10723425615;life-buoy=10723425685;lightbulb=10723425852;lightbulb-off=10723425762;line-chart=10723426393;link=10723426722;link-2=10723426595;link-2-off=10723426513;list=10723433811;list-checks=10734884548;list-end=10723426886;list-minus=10723426986;list-music=10723427081;list-ordered=10723427199;list-plus=10723427334;list-start=10723427494;list-video=10723427619;list-x=10723433655;loader=10723434070;loader-2=10723433935;locate=10723434557;locate-fixed=10723434236;locate-off=10723434379;lock=10723434711;log-in=10723434830;log-out=10723434906;luggage=10723434993;magnet=10723435069;mail=10734885430;mail-check=10723435182;mail-minus=10723435261;mail-open=10723435342;mail-plus=10723435443;mail-question=10723435515;mail-search=10734884739;mail-warning=10734885015;mail-x=10734885247;mails=10734885614;map=10734886202;map-pin=10734886004;map-pin-off=10734885803;maximize=10734886735;maximize-2=10734886496;medal=10734887072;megaphone=10734887454;megaphone-off=10734887311;meh=10734887603;menu=10734887784;message-circle=10734888000;message-square=10734888228;mic=10734888864;mic-2=10734888430;mic-off=10734888646;microscope=10734889106;microwave=10734895076;milestone=10734895310;minimize=10734895698;minimize-2=10734895530;minus=10734896206;minus-circle=10734895856;minus-square=10734896029;monitor=10734896881;monitor-off=10734896360;monitor-speaker=10734896512;moon=10734897102;more-horizontal=10734897250;more-vertical=10734897387;mountain=10734897956;mountain-snow=10734897665;mouse=10734898592;mouse-pointer=10734898476;mouse-pointer-2=10734898194;mouse-pointer-click=10734898355;move=10734900011;move-3d=10734898756;move-diagonal=10734900000;move-diagonal-2=10734898934;move-horizontal=10734899414;move-vertical=10734899821;music=10734905958;music-2=10734900215;music-3=10734905665;music-4=10734905823;navigation=10734906744;navigation-2=10734906332;navigation-2-off=10734906144;navigation-off=10734906580;network=10734906975;newspaper=10734907168;octagon=10734907361;option=10734907649;outdent=10734907933;package=10734909540;package-2=10734908151;package-check=10734908384;package-minus=10734908626;package-open=10734908793;package-plus=10734909016;package-search=10734909196;package-x=10734909375;paint-bucket=10734909847;paintbrush=10734910187;paintbrush-2=10734910030;palette=10734910430;palmtree=10734910680;paperclip=10734910927;party-popper=10734918735;pause=10734919336;pause-circle=10735024209;pause-octagon=10734919143;pen-tool=10734919503;pencil=10734919691;percent=10734919919;person-standing=10734920149;phone=10734921524;phone-call=10734920305;phone-forwarded=10734920508;phone-incoming=10734920694;phone-missed=10734920845;phone-off=10734921077;phone-outgoing=10734921288;pie-chart=10734921727;piggy-bank=10734921935;pin=10734922324;pin-off=10734922180;pipette=10734922497;pizza=10734922774;plane=10734922971;play=10734923549;play-circle=10734923214;plus=10734924532;plus-circle=10734923868;plus-square=10734924219;podcast=10734929553;pointer=10734929723;pound-sterling=10734929981;power=10734930466;power-off=10734930257;printer=10734930632;puzzle=10734930886;quote=10734931234;radio=10734931596;radio-receiver=10734931402;rectangle-horizontal=10734931777;rectangle-vertical=10734932081;recycle=10734932295;redo=10734932822;redo-2=10734932586;refresh-ccw=10734933056;refresh-cw=10734933222;refrigerator=10734933465;regex=10734933655;repeat=10734933966;repeat-1=10734933826;reply=10734934252;reply-all=10734934132;rewind=10734934347;rocket=10734934585;rocking-chair=10734939942;rotate-3d=10734940107;rotate-ccw=10734940376;rotate-cw=10734940654;rss=10734940825;ruler=10734941018;russian-ruble=10734941199;sailboat=10734941354;save=10734941499;scale=10734941912;scale-3d=10734941739;scaling=10734942072;scan=10734942565;scan-face=10734942198;scan-line=10734942351;scissors=10734942778;screen-share=10734943193;screen-share-off=10734942967;scroll=10734943448;search=10734943674;send=10734943902;separator-horizontal=10734944115;separator-vertical=10734944326;server=10734949856;server-cog=10734944444;server-crash=10734944554;server-off=10734944668;settings=10734950309;settings-2=10734950020;share=10734950813;share-2=10734950553;sheet=10734951038;shield=10734951847;shield-alert=10734951173;shield-check=10734951367;shield-close=10734951535;shield-off=10734951684;shirt=10734952036;shopping-bag=10734952273;shopping-cart=10734952479;shovel=10734952773;shower-head=10734952942;shrink=10734953073;shrub=10734953241;shuffle=10734953451;sidebar=10734954301;sidebar-close=10734953715;sidebar-open=10734954000;sigma=10734954538;signal=10734961133;signal-high=10734954807;signal-low=10734955080;signal-medium=10734955336;signal-zero=10734960878;siren=10734961284;skip-back=10734961526;skip-forward=10734961809;skull=10734962068;slack=10734962339;slash=10734962600;slice=10734963024;sliders=10734963400;sliders-horizontal=10734963191;smartphone=10734963940;smartphone-charging=10734963671;smile=10734964441;smile-plus=10734964188;snowflake=10734964600;sofa=10734964852;sort-asc=10734965115;sort-desc=10734965287;speaker=10734965419;sprout=10734965572;square=10734965702;star=10734966248;star-half=10734965897;star-off=10734966097;stethoscope=10734966384;sticker=10734972234;sticky-note=10734972463;stop-circle=10734972621;stretch-horizontal=10734972862;stretch-vertical=10734973130;strikethrough=10734973290;subscript=10734973457;sun=10734974297;sun-dim=10734973645;sun-medium=10734973778;sun-moon=10734973999;sun-snow=10734974130;sunrise=10734974522;sunset=10734974689;superscript=10734974850;swiss-franc=10734975024;switch-camera=10734975214;sword=10734975486;swords=10734975692;syringe=10734975932;table=10734976230;table-2=10734976097;tablet=10734976394;tag=10734976528;tags=10734976739;target=10734977012;tent=10734981750;terminal=10734982144;terminal-square=10734981995;text-cursor=10734982395;text-cursor-input=10734982297;thermometer=10734983134;thermometer-snowflake=10734982571;thermometer-sun=10734982771;thumbs-down=10734983359;thumbs-up=10734983629;ticket=10734983868;timer=10734984606;timer-off=10734984138;timer-reset=10734984355;toggle-left=10734984834;toggle-right=10734985040;tornado=10734985247;toy-brick=10747361919;train=10747362105;trash=10747362393;trash-2=10747362241;tree-deciduous=10747362534;tree-pine=10747362748;trees=10747363016;trending-down=10747363205;trending-up=10747363465;triangle=10747363621;trophy=10747363809;truck=10747364031;tv=10747364593;tv-2=10747364302;type=10747364761;umbrella=10747364971;underline=10747365191;undo=10747365484;undo-2=10747365359;unlink=10747365771;unlink-2=10747397871;unlock=10747366027;upload=10747366434;upload-cloud=10747366266;usb=10747366606;user=10747373176;user-check=10747371901;user-cog=10747372167;user-minus=10747372346;user-plus=10747372702;user-x=10747372992;users=10747373426;utensils=10747373821;utensils-crossed=10747373629;venetian-mask=10747374003;verified=10747374131;vibrate=10747374489;vibrate-off=10747374269;video=10747374938;video-off=10747374721;view=10747375132;voicemail=10747375281;volume=10747376008;volume-1=10747375450;volume-2=10747375679;volume-x=10747375880;wallet=10747376205;wand=10747376565;wand-2=10747376349;watch=10747376722;waves=10747376931;webcam=10747381992;wifi=10747382504;wifi-off=10747382268;wind=10747382750;wrap-text=10747383065;wrench=10747383470;x=10747384394;x-circle=10747383819;x-octagon=10747384037;x-square=10747384217;zoom-in=10747384552;zoom-out=10747384679;"
local icons = {}
for name, id in ICONS:gmatch("([%w%-]+)=(%d+);") do icons[name] = "rbxassetid://" .. id end
function Library:GetIcon(name) return icons[name] end

---------------------------------------------------------------- 4.0 CORE (singleton, quality, tickers)
Library.Version = "4.0.0"
local env = (getgenv and getgenv()) or _G
do
	local old = env.__GurithenLib or env.Gurithen
	if type(old) == "table" and old.Destroy then
		local function attached(g) return typeof(g) == "Instance" and g.Parent ~= nil end
		local alive = not old.Unloaded and attached(old.GUI) and old.Island and attached(old.Island.GUI)
		if alive and old.Version == Library.Version then
			old._reused = true
			return old
		end
		pcall(function() old:Destroy() end)
	end
end

Library.Shown = false
Library.Quality, Library.ReducedMotion = "Auto", false
local PROFILES = {
	High = { particles = 0.2, spin = true, ripple = true, noise = true, specular = true, rainbow = 0.12 },
	Balanced = { particles = 0.4, spin = true, ripple = true, noise = true, specular = true, rainbow = 0.2 },
	Low = { particles = 0, spin = false, ripple = false, noise = false, specular = false, rainbow = 0.4 },
}
local autoLevel, slowSamples, fastSamples = "Balanced", 0, 0
local function profile()
	return PROFILES[Library.Quality == "Auto" and autoLevel or Library.Quality] or PROFILES.Balanced
end

-- RenderStepped connections exist only while their condition holds
local tickers, showQueue, cleanups = {}, {}, {}
local function addTicker(name, wanted, step, stopped)
	local old = tickers[name]
	if old and old.conn then old.conn:Disconnect() end
	tickers[name] = { wanted = wanted, step = step, stopped = stopped }
end
local function refreshTickers()
	for _, t in pairs(tickers) do
		local want = not Library.Unloaded and Library.Shown and t.wanted()
		if want and not t.conn then
			t.conn = Run.RenderStepped:Connect(t.step)
		elseif not want and t.conn then
			t.conn:Disconnect()
			t.conn = nil
			if t.stopped then t.stopped() end
		end
	end
end
local function whenShown(fn)
	if Library.Shown then fn() else table.insert(showQueue, fn) end
end

-- adaptive quality: drop fast on low FPS, recover slowly
local function autoQuality(fps)
	if Library.Quality ~= "Auto" or not Library.Shown then return end
	slowSamples = fps < 38 and slowSamples + 1 or 0
	fastSamples = fps > 55 and fastSamples + 1 or 0
	local nextLevel
	if slowSamples >= 4 then
		nextLevel = autoLevel == "High" and "Balanced" or "Low"
	elseif fastSamples >= 16 then
		nextLevel = autoLevel == "Low" and "Balanced" or "High"
	end
	if nextLevel and nextLevel ~= autoLevel then
		autoLevel, slowSamples, fastSamples = nextLevel, 0, 0
		if Library.ApplyQuality then Library.ApplyQuality() end
	end
end

local imageCache = {}
function Library:ResolveImage(src)
	if type(src) == "number" then return "rbxassetid://" .. src end
	if type(src) ~= "string" or src == "" then return "" end
	if src:match("^%d+$") then return "rbxassetid://" .. src end
	if not src:match("^https?://") then return icons[src] or src end
	if imageCache[src] then return imageCache[src] end
	local getAsset = getcustomasset or getsynasset
	if not (getAsset and writefile) then warn("[Gurithen] image links need writefile + getcustomasset") return "" end
	local ok, result = pcall(function()
		local data = game:HttpGet(src)
		local ext = (data:sub(2, 4) == "PNG" and ".png") or (data:sub(1, 2) == "\255\216" and ".jpg")
		assert(ext, "not a direct PNG/JPG link")
		local hash = 5381
		for i = 1, #src do hash = (hash * 33 + src:byte(i)) % 2147483647 end
		local path = "Gurithen_" .. hash .. ext
		writefile(path, data)
		return getAsset(path)
	end)
	if not ok then warn("[Gurithen] " .. tostring(result)) return "" end
	imageCache[src] = result
	return result
end
local function setImage(obj, src, after)
	task.spawn(function()
		local id = Library:ResolveImage(src)
		if obj.Parent then
			obj.Image = id
			if after then after(id) end
		end
	end)
end

---------------------------------------------------------------- ROOT GUI (căn giữa chuẩn — IgnoreGuiInset)
local gui = make("ScreenGui", {
	Name = "Gurithen", ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100,
	IgnoreGuiInset = true,
})
if not (gethui and pcall(function() gui.Parent = gethui() end)) then
	if not pcall(function() gui.Parent = game:GetService("CoreGui") end) then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end
Library.GUI = gui
gui.Enabled = false -- revealed when the intro finishes
env.__GurithenLib = Library

local translateNow = function(text) return text end -- replaced by AUTO TRANSLATE
local function noTranslate(o)
	o:SetAttribute("NoTranslate", true)
	return o
end

local function ripple(button, input)
	if not Library.Effects.Ripple then return end
	button.ClipsDescendants = true
	local dot = make("Frame", {
		AnchorPoint = v2(0.5, 0.5), BackgroundColor3 = onAccent(), BackgroundTransparency = 0.65, ZIndex = 5,
		Position = off(input.Position.X - button.AbsolutePosition.X, input.Position.Y - button.AbsolutePosition.Y),
		Size = off(0, 0), Parent = button,
	})
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
	local d = button.AbsoluteSize.X * 2
	tween(dot, 0.5, { Size = off(d, d), BackgroundTransparency = 1 })
	task.delay(0.55, dot.Destroy, dot)
end

-- Accent chip: nút chuẩn bấm phát là có ripple + bounce + glow nhẹ
-- opts.GetColors: optional fn(theme) -> (bgColor, textColor) to allow selection-aware tinting
local function chip(parent, text, size, filled, opts)
	opts = opts or {}
	local b = make("TextButton", { Size = size, Text = text, TextSize = opts.TextSize or 14, Parent = parent })
	corner(b, 0.6)
	local rest = opts.Stroke or 0.55
	local s = stroke(b, rest)
	local sc = make("UIScale", { Parent = b })
	local function baseColors(t)
		if opts.GetColors then
			return opts.GetColors(t)
		end
		return filled and A() or t.Element, filled and onAccent() or t.Text
	end
	paint(b, function(o, t)
		o.Font = t.Head
		local bg, tc = baseColors(t)
		o.BackgroundColor3 = bg
		o.TextColor3 = tc
	end)
	connect(b.MouseEnter, function()
		if Library.Effects.Hover and not opts.NoHover then
			local bg, _ = baseColors(T())
			tween(b, 0.18, { BackgroundColor3 = lighter(bg) })
			tween(sc, 0.18, { Scale = 1.03 })
		end
	end)
	connect(b.MouseLeave, function()
		if Library.Effects.Hover and not opts.NoHover then
			local bg, _ = baseColors(T())
			tween(b, 0.25, { BackgroundColor3 = bg })
			tween(sc, 0.25, { Scale = 1 })
		end
	end)
	connect(b.InputBegan, function(i)
		if not isPress(i) then return end
		playSound(filled and 1.15 or 0.95, 0.18)
		if Library.Effects.Ripple then ripple(b, i) end
		tween(sc, 0.12, { Scale = 0.94 })
		if Library.Effects.Glow then
			s.Transparency = 0.15
			tween(s, 0.6, { Transparency = rest })
		end
	end)
	connect(b.InputEnded, function(i)
		if isPress(i) then tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back) end
	end)
	return b
end

local watermark

---------------------------------------------------------------- LIQUID ISLAND (Dynamic Island)
local TextService = game:GetService("TextService")
local islandGui = make("ScreenGui", {
	Name = "GurithenIsland", ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999999, IgnoreGuiInset = true,
})
if not (gethui and pcall(function() islandGui.Parent = gethui() end)) then
	if not pcall(function() islandGui.Parent = game:GetService("CoreGui") end) then
		islandGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end
Library.Island = { GUI = islandGui }

-- detached (lazy) objects and ReducedMotion get final values immediately
local playTween = tween
tween = function(o, time, props, style, dir)
	local offscreen = not (o:IsDescendantOf(gui) or o:IsDescendantOf(islandGui))
	if offscreen or (Library.ReducedMotion and style ~= Enum.EasingStyle.Linear) then
		for k, v in pairs(props) do o[k] = v end
		return nil
	end
	return playTween(o, time, props, style, dir)
end
local baseRipple = ripple
ripple = function(button, input)
	if profile().ripple and not Library.ReducedMotion then baseRipple(button, input) end
end

for _, root in ipairs({ gui, islandGui }) do
	connect(root.AncestryChanged, function()
		if root.Parent == nil and not Library.Unloaded then
			task.defer(function() Library:Destroy() end)
		end
	end)
end

local function reveal()
	if Library.Shown or Library.Unloaded then return end
	Library.Shown = true
	gui.Enabled = true
	local window = Library.Window
	if window and not window.Minimized then
		local target = window.UserScale or 1
		window.Scale.Scale = target * 0.92
		tween(window.Scale, 0.3, { Scale = target })
		window:RestoreView()
	end
	local queued = showQueue
	showQueue = {}
	for _, fn in ipairs(queued) do task.spawn(fn) end
	refreshTickers()
end
Library.IslandIntroStyle = (getgenv and getgenv().GurithenIntroStyle) or "Cycle"

local function getTopbarMetrics()
	local minY, height, minX, width = 0, nil, nil, nil
	local ok, rect = pcall(function() return GuiService.TopbarInset end)
	if ok and rect and rect.Height > 0 then
		minY, height = rect.Min.Y, rect.Height
		if rect.Width > 0 then minX, width = rect.Min.X, rect.Width end
	else
		local ok2, topLeft = pcall(function() return GuiService:GetGuiInset() end)
		if ok2 and topLeft and topLeft.Y > 0 then height = topLeft.Y end
	end
	height = height or 36
	local scaler = islandGui:FindFirstChildOfClass("UIScale")
	local k = (scaler and scaler.Scale > 0) and scaler.Scale or 1
	local big = height >= 50
	-- new Roblox topbar: 44px buttons, 12px from the top
	local islandHeight = big and 44 or math.clamp(height - 4, 30, 36)
	local centerY = big and (minY + height / 2 + 5) or (minY + math.max(height / 2, islandHeight / 2 + 2))
	local screenWidth = islandGui.AbsoluteSize.X
	if screenWidth < 50 then
		local camera = workspace.CurrentCamera
		screenWidth = camera and camera.ViewportSize.X or 800
	end
	return {
		centerY = centerY / k, islandHeight = math.floor(islandHeight / k), screenWidth = screenWidth / k,
		minX = minX and minX / k, maxX = minX and (minX + width) / k,
	}
end

local metrics = getTopbarMetrics()
local islandTopY = math.floor(metrics.centerY - metrics.islandHeight / 2)

-- centred, but pushed inside the area Roblox's own topbar buttons leave free
local function islandX(width)
	local x = metrics.screenWidth / 2
	if metrics.minX and metrics.maxX - metrics.minX >= width + 8 then
		x = math.clamp(x, metrics.minX + width / 2 + 4, metrics.maxX - width / 2 - 4)
	end
	return x
end
local function topPosition(width)
	return u2(0, islandX(width), 0, islandTopY)
end

local islandFrame
Library.Island.Frame = function() return islandFrame end

local islandState = { mode = Library.IslandMode, FPS = 60, Ping = 0, IntroRunning = true, NotificationActive = false, Token = 0 }
local islandRefresh
local islandIntro
local islandPop
local parts = {}

local function textWidth(text, size, font)
	return TextService:GetTextSize(text, size, font, v2(2000, 100)).X
end
local function miniSize()
	return metrics.islandHeight >= 40 and 15 or 13
end
local function restWidth()
	local text = parts.mini and parts.mini.Text or "Gurithen • 60 FPS"
	return math.max(160, textWidth(text, miniSize(), Enum.Font.GothamBold) + 56)
end

local function buildIsland()
	if islandFrame and islandFrame.Parent then islandFrame:Destroy() end
	local h = metrics.islandHeight
	local root = make("Frame", {
		AnchorPoint = v2(0.5, 0), Position = topPosition(h), Size = off(h, h),
		BackgroundColor3 = rgb(8, 10, 16), BackgroundTransparency = 0.08,
		Parent = islandGui, ClipsDescendants = true,
	})
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = root })
	local border = make("UIStroke", {
		Color = rgb(255, 255, 255), Thickness = 1, Transparency = 0.82,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = root,
	})
	paint(border, function(o, t)
		o.Color = t.Accent
		o.Transparency = 0.7
	end)
	local content = make("Frame", { Size = scl(1, 1), BackgroundTransparency = 1, Visible = false, Parent = root })
	local scale = make("UIScale", { Parent = root })

	local dot = make("Frame", { AnchorPoint = v2(0.5, 0.5), Position = u2(0, 20, 0.5, 0), Size = off(10, 10), Parent = content })
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
	paint(dot, function(o, t) o.BackgroundColor3 = t.Accent end)

	local icon = make("ImageLabel", {
		AnchorPoint = v2(0.5, 0.5), Position = u2(0.5, 0, 0.5, 0), Size = off(0, 0),
		BackgroundTransparency = 1, Visible = false, ImageColor3 = rgb(255, 255, 255), Parent = content,
	})
	local mainText = make("TextLabel", {
		Position = off(52, 0), Size = u2(1, -64, 1, 0), BackgroundTransparency = 1, Text = "",
		TextColor3 = rgb(240, 244, 250), Font = Enum.Font.GothamBold, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = content,
	})
	local mainScale = make("UIScale", { Parent = mainText })
	local sub = make("TextLabel", {
		Position = off(52, 30), Size = u2(1, -64, 0, 16), BackgroundTransparency = 1, Text = "", Visible = false,
		TextColor3 = rgb(160, 170, 190), Font = Enum.Font.GothamMedium, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = content,
	})
	local progress = make("Frame", {
		AnchorPoint = v2(0.5, 1), Position = u2(0.5, 0, 1, -3), Size = u2(0, 0, 0, 3),
		BackgroundColor3 = rgb(255, 255, 255), Parent = content,
	})
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = progress })
	paint(progress, function(o, t) o.BackgroundColor3 = t.Accent end)

	local mini = make("TextLabel", {
		Position = off(18, 0), Size = u2(1, -26, 1, 0), BackgroundTransparency = 1, Text = "Gurithen • 60 FPS",
		TextColor3 = rgb(240, 244, 250), Font = Enum.Font.GothamBold, TextSize = miniSize(),
		Visible = false, Parent = root,
	})
	noTranslate(mini)
	local miniDot = make("Frame", { AnchorPoint = v2(0, 0.5), Position = u2(0, 16, 0.5, 0), Size = off(9, 9), Visible = false, Parent = root })
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = miniDot })
	paint(miniDot, function(o, t) o.BackgroundColor3 = t.Accent end)

	local clickBtn = make("TextButton", { Size = scl(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5, Parent = root })
	connect(clickBtn.MouseButton1Click, function()
		if islandState.IntroRunning then return end
		playSound(1.0, 0.2)
		scale.Scale = 0.92
		tween(scale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		if islandState.NotificationActive then
			parts.sub.Visible = false
			if parts.rest then parts.rest() end
		elseif Library.Window then
			Library.Window:Minimize()
		end
	end)

	islandFrame = root
	parts = { mini = mini, miniDot = miniDot, sub = sub }
	Library.Island.Border = border
	Library.Island.Root = root
	Library.Island.MiniLabel = mini
	Library.Island.MiniDot = miniDot
	return root, border, content, dot, mainText, icon, progress, scale, mainScale
end

local islandUI = {} -- the objects of the current island
local function rebuild()
	local rest = parts.rest
	local root, border, content, dot, mainText, icon, progress, scale, mainScale = buildIsland()
	islandUI = { root = root, border = border, content = content, dot = dot, mainText = mainText, icon = icon, progress = progress, scale = scale, mainScale = mainScale }
	parts.rest = rest
end

local function alive(token)
	return not Library.Unloaded and islandGui.Parent and token == islandState.Token
end
local function islandDelay(t, token, fn)
	task.delay(t, function()
		if alive(token) then fn() end
	end)
end

-- compact pill in the topbar
local function setRest()
	local ui = islandUI
	if not ui.root or not ui.root.Parent then return end
	islandState.Token = islandState.Token + 1
	local token = islandState.Token
	islandState.NotificationActive, islandState.IntroRunning = false, false
	islandState.mode = Library.IslandMode
	ui.content.Visible = false
	ui.root.Visible = true
	parts.mini.Visible, parts.miniDot.Visible = true, true
	parts.mini.TextSize = miniSize()
	parts.mini.TextTransparency = 1
	tween(parts.mini, 0.35, { TextTransparency = 0 })
	local width = restWidth()
	tween(ui.root, 0.55, { Size = off(width, metrics.islandHeight), Position = topPosition(width), BackgroundTransparency = 0.08 }, Enum.EasingStyle.Back)
	tween(ui.border, 0.4, { Transparency = 0.7 })
	if Library.IslandMode == "IntroOnly" then
		islandDelay(2.5, token, function()
			tween(ui.root, 0.4, { Size = off(metrics.islandHeight, metrics.islandHeight), Position = topPosition(metrics.islandHeight), BackgroundTransparency = 1 })
			tween(ui.border, 0.4, { Transparency = 1 })
			tween(parts.mini, 0.3, { TextTransparency = 1 })
			islandDelay(0.45, token, function() ui.root.Visible = false end)
		end)
	end
end

local function refreshIslandLayout()
	if Library.Unloaded then return end
	metrics = getTopbarMetrics()
	islandTopY = math.floor(metrics.centerY - metrics.islandHeight / 2)
	local root = islandFrame
	if root and root.Parent and not islandState.IntroRunning and not islandState.NotificationActive then
		local width = restWidth()
		if parts.mini then parts.mini.TextSize = miniSize() end
		tween(root, 0.25, { Size = off(width, metrics.islandHeight), Position = topPosition(width) })
	end
	if watermark and watermark.Parent then
		tween(watermark, 0.25, { Position = u2(0.5, 0, 0, islandTopY + 50) })
	end
end

do
	pcall(function() connect(GuiService:GetPropertyChangedSignal("TopbarInset"), refreshIslandLayout) end)
	local viewportConn
	local function watchCamera()
		if viewportConn then viewportConn:Disconnect() end
		local camera = workspace.CurrentCamera
		if camera then
			viewportConn = connect(camera:GetPropertyChangedSignal("ViewportSize"), refreshIslandLayout)
		end
		refreshIslandLayout()
	end
	connect(workspace:GetPropertyChangedSignal("CurrentCamera"), watchCamera)
	watchCamera()
	local function watchScale(o)
		if o:IsA("UIScale") and o.Parent == islandGui then
			connect(o:GetPropertyChangedSignal("Scale"), refreshIslandLayout)
			refreshIslandLayout()
		end
	end
	connect(islandGui.DescendantAdded, watchScale)
	for _, child in ipairs(islandGui:GetChildren()) do watchScale(child) end
end

local function updateIslandContent(fps, ping)
	islandState.FPS, islandState.Ping = fps, ping
	autoQuality(fps)
	if islandRefresh then islandRefresh(fps, ping) end
end

islandRefresh = function(fps)
	if not parts.mini or not parts.mini.Parent then return end
	if islandState.IntroRunning or islandState.NotificationActive then return end
	parts.mini.Text = string.format("Gurithen • %d FPS", fps)
	if islandState.mode ~= Library.IslandMode then setRest() end
end

---------------- intro effects (drawn around the screen centre)
local function shape(layer, size, round, color)
	local f = make("Frame", { AnchorPoint = v2(0.5, 0.5), Position = scl(0.5, 0.5), Size = size, BackgroundColor3 = color or A(), Parent = layer })
	make("UICorner", { CornerRadius = round or UDim.new(1, 0), Parent = f })
	return f
end
local function ringOut(layer, round, delayTime, rotation, token)
	islandDelay(delayTime, token, function()
		local f = shape(layer, off(70, 70), round)
		f.BackgroundTransparency, f.Rotation = 1, rotation
		local s = make("UIStroke", { Color = A(), Thickness = 3, Parent = f })
		tween(f, 1.1, { Size = off(300, 300), Rotation = rotation + 90 })
		tween(s, 1.1, { Transparency = 1, Thickness = 1 })
	end)
end
local function polar(angle, radius)
	return u2(0.5, math.cos(angle) * radius, 0.5, math.sin(angle) * radius)
end

local introStyles = {
	{ name = "Ripple", fly = Enum.EasingStyle.Back, run = function(layer, token)
		for i = 0, 3 do ringOut(layer, UDim.new(1, 0), i * 0.28, 0, token) end
	end },
	{ name = "Orbit", fly = Enum.EasingStyle.Quint, run = function(layer, token)
		for i = 1, 8 do
			local d = shape(layer, off(10, 10))
			d.Position = polar(i * math.pi / 4, 80)
			for step = 1, 10 do
				islandDelay(step * 0.22, token, function()
					tween(d, 0.22, { Position = polar(i * math.pi / 4 + step * 0.6, 80 - step * 5) }, Enum.EasingStyle.Linear)
				end)
			end
			islandDelay(2.4, token, function() tween(d, 0.3, { BackgroundTransparency = 1 }) end)
		end
	end },
	{ name = "Burst", fly = Enum.EasingStyle.Elastic, run = function(layer, token)
		islandDelay(0.4, token, function()
			for i = 1, 18 do
				local d = shape(layer, off(8, 8), nil, i % 2 == 0 and A() or T().Accent2)
				tween(d, 1.2, { Position = polar(i * math.pi / 9, 90 + (i % 3) * 40), BackgroundTransparency = 1, Size = off(2, 2) })
			end
		end)
	end },
	{ name = "Scan", fly = Enum.EasingStyle.Quart, run = function(layer, token)
		for i = 0, 2 do
			islandDelay(i * 0.7, token, function()
				local line = shape(layer, off(260, 2))
				line.Position = u2(0.5, 0, 0.5, -90)
				tween(line, 0.9, { Position = u2(0.5, 0, 0.5, 90), BackgroundTransparency = 0.85 }, Enum.EasingStyle.Sine)
				islandDelay(0.9, token, function() line:Destroy() end)
			end)
		end
	end },
	{ name = "Diamond", fly = Enum.EasingStyle.Back, run = function(layer, token)
		for i = 0, 3 do ringOut(layer, UDim.new(0, 8), i * 0.3, 45, token) end
	end },
	{ name = "Typewriter", fly = Enum.EasingStyle.Exponential, typed = true, run = function(layer, token)
		local caret = shape(layer, off(160, 3))
		caret.Position = u2(0.5, 0, 0.5, 56)
		for i = 1, 5 do
			islandDelay(i * 0.45, token, function() tween(caret, 0.2, { BackgroundTransparency = i % 2 }) end)
		end
		islandDelay(2.6, token, function() caret:Destroy() end)
	end },
	{ name = "Drop", fly = Enum.EasingStyle.Back, drop = true, run = function(layer, token)
		islandDelay(0.7, token, function() ringOut(layer, UDim.new(1, 0), 0, 0, token) end)
	end },
	{ name = "Flip", fly = Enum.EasingStyle.Elastic, flip = true, run = function(layer, token)
		ringOut(layer, UDim.new(0, 20), 0.5, 0, token)
	end },
	{ name = "Equalizer", fly = Enum.EasingStyle.Quint, run = function(layer, token)
		for i = -5, 5 do
			local bar = shape(layer, off(7, 8), UDim.new(1, 0))
			bar.Position = u2(0.5, i * 14, 0.5, 74)
			for step = 0, 9 do
				islandDelay(step * 0.25, token, function()
					tween(bar, 0.22, { Size = off(7, 6 + math.random(4, 40)) }, Enum.EasingStyle.Sine)
				end)
			end
			islandDelay(2.6, token, function() tween(bar, 0.3, { BackgroundTransparency = 1 }) end)
		end
	end },
	{ name = "Converge", fly = Enum.EasingStyle.Back, run = function(layer, token)
		for i = 1, 20 do
			local d = shape(layer, off(7, 7))
			d.Position = polar(i * math.pi / 10, 360 + (i % 4) * 40)
			islandDelay((i % 5) * 0.12, token, function()
				tween(d, 0.9, { Position = scl(0.5, 0.5), BackgroundTransparency = 1 }, Enum.EasingStyle.Quart)
			end)
		end
	end },
}

local function pickStyle(style)
	style = style or Library.IslandIntroStyle
	if type(style) == "number" then return introStyles[(style - 1) % #introStyles + 1] end
	for _, s in ipairs(introStyles) do
		if s.name == style then return s end
	end
	if style == "Random" then return introStyles[math.random(#introStyles)] end
	-- "Cycle": the next one on every run
	local store = getgenv and getgenv() or islandState
	store.GurithenIntroIndex = (store.GurithenIntroIndex or 0) % #introStyles + 1
	return introStyles[store.GurithenIntroIndex]
end

-- ~8s: centre of the screen -> morph -> fly up into the topbar
local function playIslandIntro(style)
	local chosen = pickStyle(style)
	islandState.Token = islandState.Token + 1
	local token = islandState.Token
	islandState.IntroRunning, islandState.NotificationActive = true, false
	rebuild()
	refreshIslandLayout()
	local ui = islandUI
	local root, content, icon, mainText, progress = ui.root, ui.content, ui.icon, ui.mainText, ui.progress

	local layer = make("Frame", { Size = scl(1, 1), BackgroundTransparency = 1, ZIndex = 0, Parent = islandGui })
	root.ZIndex = 2
	root.AnchorPoint = v2(0.5, 0.5)
	root.Position = u2(0.5, 0, 0.5, chosen.drop and -220 or 0)
	root.Size = off(92, 92)
	content.Visible = true
	ui.dot.Visible = false
	mainText.Visible = false
	icon.Visible = true
	icon.Image = icons["crown"] or icons["star"] or ""
	ui.scale.Scale = 0
	tween(ui.scale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
	tween(icon, 0.9, { Size = off(46, 46), Rotation = 360 }, Enum.EasingStyle.Back)
	if chosen.drop then tween(root, 0.9, { Position = scl(0.5, 0.5) }, Enum.EasingStyle.Bounce) end
	playSound(1.4, 0.2)
	chosen.run(layer, token)

	if chosen.flip then
		islandDelay(1.1, token, function() tween(root, 0.25, { Size = off(92, 4) }) end)
		islandDelay(1.4, token, function() tween(root, 0.4, { Size = off(92, 92) }, Enum.EasingStyle.Back) end)
	end

	-- morph into a wide pill
	islandDelay(1.9, token, function()
		local width = math.min(380, metrics.screenWidth - 30)
		tween(root, 0.9, { Size = off(width, 68) }, Enum.EasingStyle.Quint)
		tween(icon, 0.9, { Position = u2(0, 34, 0.5, 0), Size = off(32, 32) })
		local greeting = "Welcome, " .. LocalPlayer.DisplayName
		mainText.Visible = true
		mainText.TextSize = 18
		mainText.TextTransparency = 1
		ui.mainScale.Scale = 0.85
		mainText.Position = off(64, 0)
		mainText.Size = u2(1, -74, 1, 0)
		mainText.Text = greeting
		tween(mainText, 0.7, { TextTransparency = 0 })
		tween(ui.mainScale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
		if chosen.typed then
			local total = utf8.len(greeting) or #greeting
			for i = 1, total do
				mainText.MaxVisibleGraphemes = 0
				islandDelay(i * 0.06, token, function() mainText.MaxVisibleGraphemes = i end)
			end
		end
		tween(progress, 3.4, { Size = u2(1, -60, 0, 3) }, Enum.EasingStyle.Sine)
	end)

	local function swap(text, color)
		tween(mainText, 0.25, { TextTransparency = 1 })
		islandDelay(0.28, token, function()
			mainText.MaxVisibleGraphemes = -1
			mainText.Text = text
			mainText.TextColor3 = color
			tween(mainText, 0.35, { TextTransparency = 0 })
		end)
	end
	islandDelay(3.9, token, function() swap("Gurithen Lib • " .. chosen.name, rgb(240, 244, 250)) end)
	islandDelay(5.3, token, function()
		swap("Ready", rgb(120, 240, 180))
		tween(ui.border, 0.3, { Transparency = 0.15, Thickness = 2 })
	end)

	-- gather, then spring up to the topbar
	islandDelay(6.3, token, function()
		tween(mainText, 0.25, { TextTransparency = 1 })
		tween(progress, 0.25, { BackgroundTransparency = 1 })
		tween(root, 0.45, { Size = off(74, 74) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		tween(icon, 0.45, { Position = scl(0.5, 0.5), Size = off(36, 36), Rotation = 720 })
	end)
	islandDelay(6.85, token, function()
		playSound(1.25, 0.2)
		local width = restWidth()
		content.Visible = false
		root.AnchorPoint = v2(0.5, 0)
		root.Position = u2(0.5, 0, 0.5, -37)
		tween(root, 0.9, { Position = topPosition(width), Size = off(width, metrics.islandHeight) }, chosen.fly)
		tween(ui.border, 0.9, { Transparency = 0.7, Thickness = 1 })
	end)
	islandDelay(7.75, token, function()
		layer:Destroy()
		ui.scale.Scale = 1.14
		tween(ui.scale, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
		setRest()
		reveal()
		local waiting = islandState.Pending
		islandState.Pending = nil
		if waiting then islandPop(table.unpack(waiting, 1, 4)) end
	end)
	-- a replay cancels this run: still remove its effect layer
	task.delay(9, function() layer:Destroy() end)
	-- failsafe: a broken intro step must not leave the UI hidden
	task.delay(9.5, function()
		if token == islandState.Token then reveal() end
	end)
end

islandIntro = playIslandIntro
Library.Island.PlayIntro = function(style) islandIntro(style) end

-- notification: the pill springs wide, shows icon + text + timer, then shrinks back
islandPop = function(title, message, duration, color)
	local ui = islandUI
	if not ui.root or not ui.root.Parent then return end
	if islandState.IntroRunning then
		islandState.Pending = { title, message, duration, color }
		return
	end
	islandState.Token = islandState.Token + 1
	local token = islandState.Token
	islandState.NotificationActive = true
	duration = duration or 4
	title = translateNow(tostring(title or "Thông báo"))
	message = message and message ~= "" and translateNow(tostring(message)) or nil

	local h = metrics.islandHeight
	local height = message and h + 22 or h + 8
	local textW = textWidth(title, 16, Enum.Font.GothamBold)
	if message then textW = math.max(textW, textWidth(message, 13, Enum.Font.GothamMedium)) end
	local width = math.clamp(textW + 82, 260, math.max(260, math.min(420, metrics.screenWidth - 24)))

	parts.mini.Visible, parts.miniDot.Visible = false, false
	ui.root.Visible = true
	ui.root.BackgroundTransparency = 0.08
	ui.content.Visible = true
	ui.dot.Visible = false
	ui.icon.Visible = true
	ui.icon.Rotation = 0
	ui.icon.Image = icons["bell"] or icons["info"] or ""
	ui.icon.ImageColor3 = color or A()
	ui.icon.Position = u2(0, 28, 0.5, 0)
	ui.icon.Size = off(0, 0)
	tween(ui.icon, 0.5, { Size = off(24, 24) }, Enum.EasingStyle.Back)
	ui.mainText.Visible = true
	ui.mainText.MaxVisibleGraphemes = -1
	ui.mainText.TextSize = 16
	ui.mainText.TextColor3 = rgb(240, 244, 250)
	ui.mainText.Text = title
	ui.mainText.Position = off(52, message and 7 or 0)
	ui.mainText.Size = message and u2(1, -64, 0, 20) or u2(1, -64, 1, 0)
	ui.mainText.TextTransparency = 1
	tween(ui.mainText, 0.4, { TextTransparency = 0 })
	parts.sub.Visible = message ~= nil
	parts.sub.Position = off(52, 28)
	parts.sub.Text = message or ""
	ui.progress.BackgroundTransparency = 0
	ui.progress.BackgroundColor3 = color or A()
	ui.progress.Size = u2(1, -40, 0, 3)
	tween(ui.progress, duration, { Size = u2(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
	tween(ui.root, 0.65, { Size = off(width, height), Position = topPosition(width) }, Enum.EasingStyle.Back)
	ui.border.Transparency = 0.2
	tween(ui.border, 1, { Transparency = 0.7 })

	islandDelay(duration, token, function()
		parts.sub.Visible = false
		setRest()
	end)
end
-- clicking an open notification closes it
local function dismissPop()
	parts.sub.Visible = false
	setRest()
end

local fpsFrames, fpsElapsed = 0, 0
connect(Run.Heartbeat, function(dt)
	fpsFrames = fpsFrames + 1
	fpsElapsed = fpsElapsed + dt
	if fpsElapsed >= 0.5 then
		updateIslandContent(math.floor(fpsFrames / fpsElapsed + 0.5), islandState.Ping)
		fpsFrames, fpsElapsed = 0, 0
	end
end)

-- Kick off intro (short wait so CreateWindow settings can apply first)
parts.rest = dismissPop
rebuild()
islandFrame.Visible = false
task.delay(0.35, function()
	if Library.Unloaded then return end
	if Library.Effects.Intro and not Library.ReducedMotion and pcall(playIslandIntro) then
		return
	end
	setRest()
	reveal()
end)

---------------------------------------------------------------- NOTIFICATIONS (toast) — FIX: compact, bounded, top-right close
local toasts = make("Frame", {
	AnchorPoint = v2(1, 1), Position = u2(1, -10, 1, -10),
	Size = u2(0, 240, 1, -(islandTopY + 70)), BackgroundTransparency = 1, ZIndex = 20, Parent = gui,
})
local toastList = list(toasts, 6)
toastList.VerticalAlignment = Enum.VerticalAlignment.Bottom -- newest at the bottom, older ones move up
local toastOrder, openToasts = 0, {}
local typeColor = { success = rgb(70, 200, 130), error = rgb(220, 80, 90), warning = rgb(230, 175, 60), info = rgb(90, 155, 230) }

function Library:Notify(cfg)
	playSound(cfg.Type == "error" and 0.7 or 1.0, 0.22)
	local style = cfg.Style or Library.NotifyStyle
	if islandPop and (style == "Both" or style == "Island") then
		local message = cfg.Content
		if not message or message == "" then message = cfg.SubContent end
		islandPop(cfg.Title or "Thông báo", message, cfg.Duration, typeColor[cfg.Type])
	end
	if style == "Off" or style == "Island" then
		local handle = { Root = style == "Island" and Library.Island.Root or nil, Closed = false }
		function handle:Close() self.Closed = true end
		return handle
	end
	toastOrder = toastOrder + 1
	local holder = make("Frame", {
		Size = u2(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = toastOrder,
		Parent = toasts,
	})
	local card = make("Frame", {
		Size = u2(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = u2(1, 60, 0, 0),
		Parent = holder,
	})
	paint(card, function(o, t) o.BackgroundColor3 = t.Card end)
	card.BackgroundTransparency = Library.GlassStyle == "Liquid26" and 0.14 or 0
	corner(card)
	local edge = stroke(card, 0.5)
	paint(edge, function(o, t)
		o.Color = typeColor[cfg.Type] or t.Sub
	end)
	-- the text sits in its own list, so the close button takes no row
	local body = make("Frame", { Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = card })
	make("UIPadding", {
		PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7),
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = body,
	})
	list(body, 2)

	local title = label({
		Size = u2(1, -20, 0, 16),
		Text = cfg.Title or "Gurithen", TextTruncate = Enum.TextTruncate.AtEnd,
		TextSize = 13, RichText = true, LayoutOrder = 1, Parent = body,
	}, true)
	if typeColor[cfg.Type] then
		paint(title, function(o) o.TextColor3 = typeColor[cfg.Type] end)
	end
	for i, text in ipairs({ cfg.Content or "", cfg.SubContent or "" }) do
		if text ~= "" then
			label({
				Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				Text = text, TextWrapped = true, TextSize = 11, RichText = true,
				LayoutOrder = 1 + i, Parent = body,
			}, false, i == 2)
		end
	end
	if cfg.Image then
		local img = make("ImageLabel", { Size = off(32, 32), LayoutOrder = 4, Parent = body })
		corner(img, 0.5)
		setImage(img, cfg.Image)
	end
	local bar = make("Frame", {
		Size = u2(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1),
		LayoutOrder = 5, Parent = body,
	})
	gradient(bar)

	-- FIX: small top-right close button, not a full-size overlay
	local closeBtn = make("TextButton", {
		AnchorPoint = v2(1, 0), Position = u2(1, -5, 0, 5),
		Size = off(18, 18), BackgroundTransparency = 1, Text = "X",
		TextSize = 11, Font = Enum.Font.GothamBold, Parent = card, ZIndex = 4,
	})
	paint(closeBtn, function(o, t) o.TextColor3 = t.Sub end)

	-- FIX: bounce-in via UIScale + subtle stroke glow
	local scale = make("UIScale", { Scale = 0.85, Parent = card })

	local n = { Root = card, Closed = false }
	function n:Close()
		if self.Closed then return end
		self.Closed = true
		tween(card, 0.28, { Position = u2(1, 60, 0, 0) })
		tween(scale, 0.25, { Scale = 0.85 })
		task.delay(0.3, function()
			if holder.Parent then holder:Destroy() end
		end)
	end
	connect(closeBtn.MouseButton1Click, function() n:Close() end)
	table.insert(openToasts, n)
	for i = #openToasts, 1, -1 do
		if openToasts[i].Closed then table.remove(openToasts, i) end
	end
	if #openToasts > 5 then table.remove(openToasts, 1):Close() end

	-- bounce in
	tween(card, 0.42, { Position = u2(0, 0, 0, 0) }, Enum.EasingStyle.Back)
	tween(scale, 0.42, { Scale = 1 }, Enum.EasingStyle.Back)
	-- stroke glow pulse on appear
	edge.Transparency = 0.05
	tween(edge, 0.6, { Transparency = 0.5 })

	if cfg.Duration then
		whenShown(function()
			if n.Closed then return end
			tween(bar, cfg.Duration, { Size = u2(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
			task.delay(cfg.Duration, function() n:Close() end)
		end)
	end
	return n
end

---------------------------------------------------------------- ELEMENTS (đơn cột, chữ to hơn)
local Elements = {}
Elements.__index = Elements
Library.Elements = Elements
local function register(idx, obj) if idx then Library.Options[idx] = obj end end

local function row(self, cfg, rightWidth, idx)
	local card = self:_card()
	local frame = make("Frame", {
		Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Parent = card.Body,
	})
	card.Count = card.Count + 1
	frame.LayoutOrder = card.Count
	list(frame, 8)
	local top = make("Frame", {
		Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = 1, Parent = frame,
	})
	local texts = make("Frame", {
		Size = u2(1, -(rightWidth or 0), 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Parent = top,
	})
	list(texts, 3)
	local title = label({
		Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true, RichText = true, TextSize = 14,
		Text = cfg.Title or "", LayoutOrder = 1, Parent = texts,
	}, true)
	local desc = label({
		Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true, TextSize = 12, Text = "", LayoutOrder = 2, Parent = texts,
	}, false, true)
	local right = make("Frame", {
		AnchorPoint = v2(1, 0), Position = u2(1, 0, 0, 0),
		Size = off(rightWidth or 0, (rightWidth or 0) > 0 and 28 or 0),
		BackgroundTransparency = 1, Parent = top,
	})
	local element = { Frame = frame, Right = right }
	local entry = { Frame = frame, Title = title }
	table.insert(card.Rows, entry)
	function element:SetTitle(text) title.Text = tostring(text or "") end
	function element:SetDesc(text)
		desc.Text = tostring(text or "")
		desc.Visible = desc.Text ~= ""
	end
	function element:Destroy()
		entry.Dead = true
		frame:Destroy()
		if idx then Library.Options[idx] = nil end
	end
	element:SetDesc(cfg.Description)
	return element
end

local function extend(obj, element)
	function obj:SetTitle(t) element:SetTitle(t) end
	function obj:SetDesc(t) element:SetDesc(t) end
	function obj:Destroy() element:Destroy() end
	obj.Frame = element.Frame
	return obj
end
local function changedEvent(obj, value)
	function obj:OnChanged(fn)
		self.Changed = fn
		Library:SafeCallback(fn, value and value() or self.Value)
	end
end
local function fire(cfg, obj, ...)
	Library:SafeCallback(cfg.Callback, ...)
	Library:SafeCallback(obj.Changed, ...)
end

function Elements:AddParagraph(cfg)
	local c = {}
	for k, v in pairs(cfg) do c[k] = v end
	c.Description = cfg.Content
	return row(self, c)
end

function Elements:AddButton(cfg)
	local e = row(self, { Title = "", Description = cfg.Description })
	local b = chip(e.Frame, cfg.Title or "Button", u2(1, 0, 0, 34), true)
	b.LayoutOrder = 2
	connect(b.MouseButton1Click, function() Library:SafeCallback(cfg.Callback) end)
	local titleLabel
	for _, d in ipairs(e.Frame:GetDescendants()) do
		if d:IsA("TextLabel") then titleLabel = d break end
	end
	if titleLabel then titleLabel.Visible = false titleLabel.Text = cfg.Title or "Button" end
	function e:SetTitle(t) b.Text = t if titleLabel then titleLabel.Text = t end end
	return e
end

function Elements:AddToggle(idx, cfg)
	local e = row(self, cfg, 54, idx)
	local track = make("TextButton", { Size = off(48, 26), Position = off(6, 0), Text = "", Parent = e.Right })
	corner(track, true)
	local s = stroke(track, 0.6)
	local knob = make("Frame", {
		AnchorPoint = v2(0, 0.5), Size = off(18, 18), Position = u2(0, 4, 0.5, 0),
		BackgroundColor3 = rgb(255, 255, 255), Parent = track,
	})
	corner(knob, true)
	local obj = extend({ Type = "Toggle", Value = false }, e)
	local function look(time)
		local on = obj.Value
		tween(track, time, { BackgroundColor3 = on and A() or T().Element })
		tween(knob, time, { Position = u2(0, on and 26 or 4, 0.5, 0), BackgroundColor3 = on and onAccent() or T().Sub }, Enum.EasingStyle.Back)
	end
	paint(track, function(_, t)
		local on = obj.Value
		track.BackgroundColor3 = on and A() or t.Element
		knob.Position = u2(0, on and 26 or 4, 0.5, 0)
		knob.BackgroundColor3 = on and onAccent() or t.Sub
	end)
	function obj:SetValue(v)
		self.Value = not not v
		look(0.28)
		fire(cfg, self, self.Value)
	end
	changedEvent(obj)
	connect(track.MouseButton1Click, function()
		playSound(0.9, 0.18)
		obj:SetValue(not obj.Value)
	end)
	register(idx, obj)
	obj:SetValue(cfg.Default)
	return obj
end

function Elements:AddSlider(idx, cfg)
	local e = row(self, cfg, 118, idx)
	e.Right.Size = off(110, 28)
	local minus = noTranslate(chip(e.Right, "<", off(26, 28), false, { NoHover = true }))
	local number = make("TextBox", {
		Position = off(30, 0), Size = off(50, 28), Text = "", TextSize = 13,
		ClearTextOnFocus = false, ClipsDescendants = true, Parent = e.Right,
	})
	corner(number, 0.5) stroke(number, 0.75)
	paint(number, function(o, t) o.BackgroundColor3 = t.Element o.TextColor3 = t.Text o.Font = t.Head end)
	local plus = noTranslate(chip(e.Right, ">", off(26, 28), false, { NoHover = true }))
	plus.Position = off(84, 0)
	local hit = make("TextButton", { Size = u2(1, 0, 0, 28), BackgroundTransparency = 1, Text = "", LayoutOrder = 2, Parent = e.Frame })
	local rail = make("Frame", {
		AnchorPoint = v2(0, 0.5), Position = u2(0, 10, 0.5, 0), Size = u2(1, -20, 0, 8), Parent = hit,
	})
	paint(rail, function(o, t) o.BackgroundColor3 = t.Element end)
	corner(rail, true)
	local fill = make("Frame", { Size = scl(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = rail })
	corner(fill, true) gradient(fill)
	local knob = make("Frame", {
		AnchorPoint = v2(0.5, 0.5), Position = scl(0, 0.5), Size = off(18, 18), ZIndex = 2, Parent = rail,
	})
	paint(knob, function(o, t) o.BackgroundColor3 = t.Text end)
	corner(knob, true)
	local ks = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.5, Parent = knob })

	local min, max, rounding = cfg.Min or 0, cfg.Max or 100, cfg.Rounding or 0
	local obj = extend({ Type = "Slider", Min = min, Max = max, Rounding = rounding, Value = nil }, e)
	local dragging = false
	local function snap(v)
		local m = 10 ^ rounding
		return math.clamp(math.floor(v * m + 0.5) / m, min, max)
	end
	local function show(a, time)
		if time == 0 then
			fill.Size, knob.Position = scl(a, 1), scl(a, 0.5)
		else
			tween(fill, time, { Size = scl(a, 1) })
			tween(knob, time, { Position = scl(a, 0.5) })
		end
	end
	local function set(v)
		v = snap(v)
		if v == obj.Value then return end
		obj.Value = v
		number.Text = tostring(v)
		if not (dragging and cfg.CommitOnRelease) then fire(cfg, obj, v) end
	end
	function obj:SetValue(v)
		set(tonumber(v) or self.Value or min)
		if not dragging then show((self.Value - min) / math.max(max - min, 1e-9), 0.2) end
	end
	local function follow(i)
		local a = math.clamp((i.Position.X - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
		show(a, 0)
		set(min + (max - min) * a)
	end
	local step = cfg.Step or cfg.Increment or 10 ^ -rounding
	connect(minus.MouseButton1Click, function() obj:SetValue(obj.Value - step) end)
	connect(plus.MouseButton1Click, function() obj:SetValue(obj.Value + step) end)
	connect(number.FocusLost, function()
		local typed = tonumber((number.Text:gsub("%%", ""):gsub(",", ".")))
		if typed and typed == typed then obj:SetValue(typed) end
		number.Text = tostring(obj.Value) -- invalid or out of range: show the real value
	end)
	local startValue
	drag(hit, function(i)
		startValue = obj.Value
		dragging = true
		tween(knob, 0.2, { Size = off(24, 24) }, Enum.EasingStyle.Back)
		tween(ks, 0.2, { Transparency = 0.2 })
		follow(i)
	end, follow, function()
		dragging = false
		tween(knob, 0.2, { Size = off(18, 18) })
		tween(ks, 0.2, { Transparency = 0.5 })
		obj:SetValue(obj.Value)
		if cfg.CommitOnRelease and obj.Value ~= startValue then fire(cfg, obj, obj.Value) end
	end, "x")
	changedEvent(obj)
	register(idx, obj)
	obj:SetValue(cfg.Default or min)
	return obj
end

function Elements:AddDropdown(idx, cfg)
	local e = row(self, cfg, 0, idx)
	e.Frame:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 5)
	local head = chip(e.Frame, "", u2(1, 0, 0, 32), false, { NoHover = true, Stroke = 0.85 })
	head.LayoutOrder = 2
	-- text and arrow live in separate boxes, so neither can push the other
	local value = label({
		Position = off(12, 0), Size = u2(1, -46, 1, 0), Text = "--", TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = head,
	})
	local arrowBox = make("Frame", { AnchorPoint = v2(1, 0), Position = u2(1, -4, 0, 0), Size = u2(0, 28, 1, 0), BackgroundTransparency = 1, Parent = head })
	local arrow = make("ImageLabel", {
		AnchorPoint = v2(0.5, 0.5), Size = off(14, 14), Position = scl(0.5, 0.5),
		BackgroundTransparency = 1, Image = icons["chevron-down"], Parent = arrowBox,
	})
	paint(arrow, function(o, t) o.ImageColor3 = t.Sub end)
	if cfg.NoTranslate then noTranslate(value) end

	local panel = make("ScrollingFrame", {
		Size = u2(1, 0, 0, 0), BackgroundTransparency = 1, Visible = false,
		LayoutOrder = 3, ScrollBarThickness = 3, CanvasSize = scl(0, 0),
		ElasticBehavior = Enum.ElasticBehavior.Never, ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = e.Frame,
	})
	list(panel, 4)
	local obj = extend({ Type = "Dropdown", Multi = cfg.Multi or false, Values = cfg.Values or {}, Value = nil, Opened = false }, e)
	if obj.Multi then obj.Value = {} end
	local buttons = {}
	local function selected(v) return obj.Multi and obj.Value[v] == true or obj.Value == v end
	local function display()
		local names = {}
		for _, v in ipairs(obj.Values) do
			if selected(v) then table.insert(names, tostring(v)) end
		end
		value.Text = (#names > 0 and table.concat(names, ", ") or "--")
		for v, b in pairs(buttons) do
			b.BackgroundColor3 = selected(v) and A() or T().Element
			b.TextColor3 = selected(v) and onAccent() or T().Text
		end
	end
	local function height()
		local content = math.max(#obj.Values * 34 - 4, 0)
		panel.CanvasSize = off(0, content)
		panel.ScrollingEnabled = content > 180
		return math.min(content, 180)
	end
	function obj:Open()
		self.Opened = true
		panel.Visible = true
		tween(panel, 0.28, { Size = u2(1, 0, 0, height()) })
		tween(arrow, 0.28, { Rotation = 180 })
		display()
		playSound(1.15, 0.15)
	end
	function obj:Close()
		self.Opened = false
		tween(panel, 0.22, { Size = u2(1, 0, 0, 0) })
		tween(arrow, 0.22, { Rotation = 0 })
		task.delay(0.22, function() if not obj.Opened then panel.Visible = false end end)
		display()
	end
	function obj:BuildDropdownList()
		for _, b in pairs(buttons) do b:Destroy() end
		buttons = {}
		for i, v in ipairs(self.Values) do
			local scrolls = #self.Values * 34 - 4 > 180
			local b = chip(panel, tostring(v), u2(1, scrolls and -6 or 0, 0, 30), false, {
				NoHover = true, Stroke = 1, TextSize = 13,
				GetColors = function(t)
					local on = selected(v)
					return on and A() or t.Element, on and onAccent() or t.Text
				end,
			})
			b.LayoutOrder = i
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.TextTruncate = Enum.TextTruncate.AtEnd
			make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 8), Parent = b })
			if cfg.NoTranslate then noTranslate(b) end
			buttons[v] = b
			connect(b.MouseButton1Click, function()
				if obj.Multi then
					obj.Value[v] = not obj.Value[v] or nil
				elseif obj.Value == v then
					if not cfg.AllowNull then obj:Close() return end
					obj.Value = nil
				else
					obj.Value = v
					obj:Close()
				end
				display()
				fire(cfg, obj, obj.Value)
			end)
		end
		display()
	end
	function obj:SetValues(values)
		if values then self.Values = values end
		self:BuildDropdownList()
		if self.Opened then tween(panel, 0.2, { Size = u2(1, 0, 0, height()) }) end
	end
	local function assign(v)
		if obj.Multi then
			local out = {}
			for k, val in pairs(v or {}) do
				local name = type(k) == "number" and val or (val and k)
				if name and table.find(obj.Values, name) then out[name] = true end
			end
			obj.Value = out
		elseif v == nil then
			obj.Value = nil
		elseif table.find(obj.Values, v) then
			obj.Value = v
		end
	end
	function obj:SetValue(v)
		assign(v)
		display()
		fire(cfg, self, self.Value)
	end
	changedEvent(obj)
	connect(head.MouseButton1Click, function()
		if obj.Opened then obj:Close() else obj:Open() end
	end)
	local default = cfg.Default
	if type(default) == "number" then default = obj.Values[default] end
	if obj.Multi and type(default) ~= "table" then default = { default } end
	assign(default)
	obj:BuildDropdownList()
	register(idx, obj)
	return obj
end

function Elements:AddColorpicker(idx, cfg)
	local e = row(self, cfg, 54, idx)
	local swatch = make("TextButton", { Size = off(46, 26), Position = off(8, 0), Text = "", Parent = e.Right })
	corner(swatch, 0.5) stroke(swatch, 0.3)
	local panel = make("Frame", {
		Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Visible = false, LayoutOrder = 2, Parent = e.Frame,
	})
	list(panel, 8)
	local start = cfg.Default or Color3.new(1, 1, 1)
	local h, s, v = Color3.toHSV(start)
	local obj = extend({ Type = "Colorpicker", Value = start, Transparency = cfg.Transparency or 0 }, e)

	local square = make("TextButton", { Size = u2(1, 0, 0, 110), Text = "", LayoutOrder = 1, Parent = panel })
	corner(square, 0.4)
	local white = make("Frame", { Size = scl(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = square }, {
		make("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
	})
	corner(white, 0.4)
	local black = make("Frame", { Size = scl(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = square }, {
		make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
	})
	corner(black, 0.4)
	local cursor = make("Frame", {
		AnchorPoint = v2(0.5, 0.5), Size = off(14, 14), BackgroundTransparency = 1, ZIndex = 3, Parent = square,
	}, {
		make("UICorner", { CornerRadius = UDim.new(1, 0) }),
		make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }),
	})
	local function bar(order)
		local b = make("TextButton", {
			Size = u2(1, 0, 0, 20), Text = "", BackgroundColor3 = Color3.new(1, 1, 1),
			LayoutOrder = order, Parent = panel,
		})
		corner(b, true)
		local mark = make("Frame", {
			AnchorPoint = v2(0.5, 0.5), Size = off(6, 24), BackgroundColor3 = Color3.new(1, 1, 1), Parent = b,
		})
		make("UIStroke", { Thickness = 1, Parent = mark })
		return b, mark
	end
	local hue, hueMark = bar(2)
	local keys = {}
	for i = 0, 6 do table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))) end
	make("UIGradient", { Color = ColorSequence.new(keys), Parent = hue })
	local alphaBar, alphaMark
	if cfg.Transparency ~= nil then
		alphaBar, alphaMark = bar(3)
		make("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = alphaBar })
	end
	local hex = make("TextBox", {
		Size = u2(1, 0, 0, 30), Text = "", ClearTextOnFocus = false, TextSize = 14, LayoutOrder = 4, Parent = panel,
	})
	corner(hex, 0.5) stroke(hex, 0.7)
	paint(hex, function(o, t) o.BackgroundColor3 = t.Element o.TextColor3 = t.Text o.Font = t.Body end)

	local function update(silent)
		obj.Value = Color3.fromHSV(h, s, v)
		swatch.BackgroundColor3 = obj.Value
		swatch.BackgroundTransparency = obj.Transparency
		square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		cursor.Position = scl(s, 1 - v)
		hueMark.Position = scl(h, 0.5)
		if alphaMark then alphaMark.Position = scl(obj.Transparency, 0.5) end
		hex.Text = "#" .. obj.Value:ToHex()
		if not silent then fire(cfg, obj, obj.Value) end
	end
	local function ratio(frame, i)
		return math.clamp((i.Position.X - frame.AbsolutePosition.X) / frame.AbsoluteSize.X, 0, 1),
			math.clamp((i.Position.Y - frame.AbsolutePosition.Y) / frame.AbsoluteSize.Y, 0, 1)
	end
	local function pickSquare(i) local x, y = ratio(square, i) s, v = x, 1 - y update() end
	local function pickHue(i) h = ratio(hue, i) update() end
	drag(square, pickSquare, pickSquare)
	drag(hue, pickHue, pickHue, nil, "x")
	if alphaBar then
		local function pickAlpha(i) obj.Transparency = ratio(alphaBar, i) update() end
		drag(alphaBar, pickAlpha, pickAlpha, nil, "x")
	end
	connect(hex.FocusLost, function()
		local ok, c = pcall(Color3.fromHex, hex.Text)
		if ok then h, s, v = Color3.toHSV(c) end
		update()
	end)
	function obj:SetValueRGB(color, transparency)
		h, s, v = Color3.toHSV(color)
		self.Transparency = transparency or 0
		update()
	end
	function obj:SetValue(hsv, transparency)
		h, s, v = hsv[1], hsv[2], hsv[3]
		self.Transparency = transparency or 0
		update()
	end
	changedEvent(obj)
	connect(swatch.MouseButton1Click, function() panel.Visible = not panel.Visible end)
	register(idx, obj)
	update()
	return obj
end

local mouseNames = { MB1 = "MouseLeft", MB2 = "MouseRight" }
local function inputName(i)
	if i.UserInputType == Enum.UserInputType.Keyboard then return i.KeyCode.Name end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then return "MouseLeft" end
	if i.UserInputType == Enum.UserInputType.MouseButton2 then return "MouseRight" end
end

function Elements:AddKeybind(idx, cfg)
	local e = row(self, cfg, 100, idx)
	local b = noTranslate(chip(e.Right, "", off(100, 28), false))
	local obj = extend({ Type = "Keybind", Value = "None", Mode = cfg.Mode or "Toggle", Toggled = false }, e)
	local listening = false
	function obj:SetValue(key, mode)
		key = key or self.Value
		self.Value = mouseNames[key] or key
		self.Mode = mode or self.Mode
		b.Text = self.Value
	end
	function obj:GetState()
		if self.Mode == "Always" then return true end
		if UIS:GetFocusedTextBox() then return false end
		if self.Mode ~= "Hold" then return self.Toggled end
		if self.Value == "MouseLeft" then return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) end
		if self.Value == "MouseRight" then return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end
		local ok, down = pcall(function() return UIS:IsKeyDown(Enum.KeyCode[self.Value]) end)
		return ok and down
	end
	function obj:OnClick(fn) self.Clicked = fn end
	function obj:DoClick()
		Library:SafeCallback(cfg.Callback, self.Toggled)
		Library:SafeCallback(self.Clicked, self.Toggled)
	end
	changedEvent(obj)
	connect(b.MouseButton1Click, function()
		if listening then return end
		task.wait()
		listening = true
		b.Text = "..."
	end)
	connect(UIS.InputBegan, function(i)
		if not obj.Frame.Parent then return end -- element was removed
		local name = inputName(i)
		if not name then return end
		if listening then
			listening = false
			obj:SetValue(name)
			local key = i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode or i.UserInputType
			Library:SafeCallback(cfg.ChangedCallback, key)
			Library:SafeCallback(obj.Changed, key)
		elseif obj.Mode == "Toggle" and name == obj.Value and not UIS:GetFocusedTextBox() then
			obj.Toggled = not obj.Toggled
			obj:DoClick()
		end
	end)
	obj:SetValue(cfg.Default or "None")
	register(idx, obj)
	return obj
end

function Elements:AddInput(idx, cfg)
	-- compact Fluent-like layout: text on the left, small box on the right
	local win = Library.Window
	local content = win and (win.Root.Size.X.Offset - win.SidebarWidth - 48) or 320
	local boxWidth = math.clamp(cfg.Width or math.floor(content * 0.42), 90, 160)
	local e = row(self, cfg, boxWidth + 8, idx)
	e.Right.Size = off(boxWidth, 30)
	local box = make("TextBox", {
		Size = u2(1, 0, 0, 30), Text = "", PlaceholderText = cfg.Placeholder or "",
		ClearTextOnFocus = false, TextSize = 13, ClipsDescendants = true, Parent = e.Right,
	})
	make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = box })
	corner(box, 0.5)
	local s = stroke(box, 0.75)
	paint(box, function(o, t)
		o.BackgroundColor3 = t.Element o.TextColor3 = t.Text
		o.PlaceholderColor3 = t.Sub o.Font = t.Body
	end)
	local obj = extend({ Type = "Input", Value = tostring(cfg.Default or ""), Numeric = cfg.Numeric, Finished = cfg.Finished }, e)
	box.Text = obj.Value
	function obj:SetValue(text)
		text = tostring(text)
		if cfg.MaxLength then text = text:sub(1, cfg.MaxLength) end
		if self.Numeric and text ~= "" and text ~= "-" and not tonumber(text) then text = self.Value end
		if box.Text ~= text then box.Text = text end
		if text == self.Value then return end
		self.Value = text
		fire(cfg, self, text)
	end
	connect(box.Focused, function() tween(s, 0.2, { Transparency = 0 }) end)
	connect(box.FocusLost, function(enter)
		tween(s, 0.2, { Transparency = 0.75 })
		if cfg.Finished and enter then obj:SetValue(box.Text) end
	end)
	if not cfg.Finished then
		connect(box:GetPropertyChangedSignal("Text"), function() obj:SetValue(box.Text) end)
	end
	changedEvent(obj)
	register(idx, obj)
	return obj
end

function Elements:AddDivider(text)
	local e = row(self, { Title = "" })
	local f = make("Frame", { Size = u2(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 2, Parent = e.Frame })
	local line = make("Frame", { Position = scl(0, 0.5), Size = u2(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.7, Parent = f })
	gradient(line)
	if text then
		local l = label({
			AnchorPoint = v2(0.5, 0.5), Position = scl(0.5, 0.5), Size = off(0, 18),
			AutomaticSize = Enum.AutomaticSize.X, Text = "  " .. text .. "  ", TextSize = 12, Parent = f,
		}, true)
		l.BackgroundTransparency = 0
		paint(l, function(o, t) o.BackgroundColor3 = t.Card end)
	end
	return e
end

function Elements:AddImage(cfg)
	local e = row(self, { Title = cfg.Title or "" })
	local img = make("ImageLabel", {
		Size = u2(1, 0, 0, cfg.Height or 130),
		ScaleType = cfg.ScaleType or Enum.ScaleType.Crop, LayoutOrder = 2, Parent = e.Frame,
	})
	corner(img, 0.6) stroke(img, 0.5)
	setImage(img, cfg.Image)
	function e:SetImage(src) setImage(img, src) end
	return e
end

function Elements:AddProgressBar(idx, cfg)
	local e = row(self, cfg, 52, idx)
	local pct = label({ Size = scl(1, 1), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 14, Text = "", Parent = e.Right }, true)
	local rail = make("Frame", { Size = u2(1, 0, 0, 10), LayoutOrder = 2, Parent = e.Frame })
	paint(rail, function(o, t) o.BackgroundColor3 = t.Element end)
	corner(rail, true)
	local fill = make("Frame", { Size = scl(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = rail })
	corner(fill, true) gradient(fill)
	local obj = extend({ Type = "Progress", Value = 0, Max = cfg.Max or 100 }, e)
	function obj:SetValue(v)
		self.Value = math.clamp(tonumber(v) or 0, 0, self.Max)
		tween(fill, 0.35, { Size = scl(self.Value / self.Max, 1) })
		pct.Text = math.floor(self.Value / self.Max * 100) .. "%"
	end
	obj:SetValue(cfg.Default)
	register(idx, obj)
	return obj
end

function Elements:AddStepper(idx, cfg)
	local e = row(self, cfg, 108, idx)
	local minus = chip(e.Right, "-", off(28, 28), true)
	local number = label({
		Position = off(32, 0), Size = off(48, 28),
		TextXAlignment = Enum.TextXAlignment.Center, TextSize = 14, Text = "", Parent = e.Right,
	}, true)
	local plus = chip(e.Right, "+", off(28, 28), true)
	plus.Position = off(80, 0)
	local min, max, step = cfg.Min or 0, cfg.Max or 100, cfg.Step or 1
	local obj = extend({ Type = "Slider", Value = nil }, e)
	function obj:SetValue(v)
		v = tonumber(v) or self.Value or min
		self.Value = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
		number.Text = tostring(self.Value)
		fire(cfg, self, self.Value)
	end
	changedEvent(obj)
	connect(minus.MouseButton1Click, function() obj:SetValue(obj.Value - step) end)
	connect(plus.MouseButton1Click, function() obj:SetValue(obj.Value + step) end)
	register(idx, obj)
	obj:SetValue(cfg.Default or min)
	return obj
end

-- FIX: selection-aware chip colors via GetColors, remove paint(b, look) overwrite.
function Elements:AddSegmented(idx, cfg)
	local e = row(self, cfg, 0, idx)
	local holder = make("Frame", { Size = u2(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 2, Parent = e.Frame })
	list(holder, 4, true)
	local obj = extend({ Type = "Dropdown", Multi = false, Values = cfg.Values, Value = nil }, e)
	local chips, n = {}, #cfg.Values
	function obj:SetValue(v)
		if not table.find(self.Values, v) then return end
		self.Value = v
		-- Update all chips immediately (cancel any in-flight colour tweens by direct set)
		for name, b in pairs(chips) do
			local on = self.Value == name
			b.BackgroundColor3 = on and A() or T().Element
			b.TextColor3 = on and onAccent() or T().Text
		end
		fire(cfg, self, v)
	end
	changedEvent(obj)
	for i, name in ipairs(cfg.Values) do
		local b = chip(holder, tostring(name), u2(1 / n, -math.ceil(4 * (n - 1) / n), 1, 0), false, {
			GetColors = function(t)
				local on = obj.Value == name
				return on and A() or t.Element, on and onAccent() or t.Text
			end,
		})
		b.LayoutOrder = i
		chips[name] = b
		connect(b.MouseButton1Click, function() obj:SetValue(name) end)
	end
	local default = cfg.Default
	if type(default) == "number" then default = cfg.Values[default] end
	register(idx, obj)
	obj:SetValue(default or cfg.Values[1])
	return obj
end

function Elements:AddPlayerDropdown(idx, cfg)
	local function names()
		local out = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer or cfg.IncludeSelf then table.insert(out, p.Name) end
		end
		return out
	end
	local d = self:AddDropdown(idx, {
		Title = cfg.Title or "Player", Description = cfg.Description,
		Values = names(), NoTranslate = true, Multi = cfg.Multi, AllowNull = true, Callback = cfg.Callback,
	})
	local function refresh()
		task.defer(function()
			if d.Frame.Parent then d:SetValues(names()) end
		end)
	end
	connect(Players.PlayerAdded, refresh)
	connect(Players.PlayerRemoving, refresh)
	return d
end

function Elements:AddConfirmButton(cfg)
	local idle, armed = cfg.Text or cfg.Title or "Run", 0
	local e
	e = self:AddButton({
		Title = idle, Description = cfg.Description, Callback = function()
			if os.clock() < armed then
				armed = 0
				e:SetTitle(idle)
				Library:SafeCallback(cfg.Callback)
			else
				armed = os.clock() + 3
				e:SetTitle("Bấm lần nữa để xác nhận")
				task.delay(3.1, function() if os.clock() >= armed then e:SetTitle(idle) end end)
			end
		end,
	})
	return e
end

function Elements:AddCopyButton(cfg)
	return self:AddButton({
		Title = cfg.Title or "Copy", Description = cfg.Description, Callback = function()
			if setclipboard then
				setclipboard(tostring(cfg.Value or ""))
				Library:Notify({ Title = "Copied", Type = "success", Duration = 2 })
			end
		end,
	})
end

---------------------------------------------------------------- TOGGLE BUTTON (nâng cấp)
local function createToggle(cfg)
	local size = cfg.Size or 64
	local b = make("TextButton", {
		AnchorPoint = v2(0.5, 0.5), Position = cfg.Position or u2(0, 60, 0.24, 0),
		Size = off(size, size), Text = "", ZIndex = 15, Parent = gui,
	})
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = b })
	paint(b, function(o, t) o.BackgroundColor3 = t.Card end)
	local ring = make("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 2.5,
		Color = Color3.new(1, 1, 1), Parent = b,
	})
	local spin = gradient(ring)
	local glow = make("Frame", {
		Size = scl(1, 1), BackgroundTransparency = 1, Parent = b, ZIndex = -1,
	})
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = glow })
	local sc = make("UIScale", { Scale = 0, Parent = b })
	local img = make("ImageLabel", {
		Size = u2(1, -6, 1, -6), Position = off(3, 3),
		ScaleType = Enum.ScaleType.Crop, Visible = false, Parent = b,
	})
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = img })
	local text = label({
		Size = u2(1, -10, 1, -10), Position = off(5, 5),
		Text = cfg.Text or "G", TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center, Parent = b,
	}, true)
	make("UITextSizeConstraint", { MaxTextSize = math.floor(size / 4.5), Parent = text })
	connect(b.MouseEnter, function()
		if Library.Effects.Hover then
			tween(sc, 0.22, { Scale = 1.08 })
		end
	end)
	connect(b.MouseLeave, function()
		if Library.Effects.Hover then
			tween(sc, 0.22, { Scale = 1 })
		end
	end)
	noTranslate(text)
	local api = { Frame = b, Button = b }
	function api:SetText(t) text.Text = t end
	function api:SetVisible(s) b.Visible = s end
	function api:SetImage(src)
		if not src or src == "" then img.Visible, text.Visible = false, true return end
		setImage(img, src, function(id)
			img.Visible, text.Visible = id ~= "", id == ""
		end)
	end
	local origin, startPos
	connect(b.InputBegan, function(input)
		if not isPress(input) then return end
		tween(sc, 0.12, { Scale = 0.85 })
		if Library.Effects.Glow then
			local wave = make("Frame", {
				AnchorPoint = v2(0.5, 0.5), Position = b.Position,
				Size = off(size, size), BackgroundTransparency = 1, ZIndex = 14, Parent = gui,
			})
			make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = wave })
			local ws = make("UIStroke", { Color = A(), Thickness = 3, Transparency = 0.4, Parent = wave })
			tween(wave, 0.6, { Size = off(size * 2, size * 2) })
			tween(ws, 0.6, { Transparency = 1 })
			task.delay(0.65, wave.Destroy, wave)
		end
	end)
	connect(b.InputEnded, function(input)
		if isPress(input) then tween(sc, 0.8, { Scale = 1 }, Enum.EasingStyle.Elastic) end
	end)
	drag(b, function(input)
		startPos = input.Position
		origin = b.AbsolutePosition + b.AbsoluteSize / 2 - gui.AbsolutePosition
	end, function(input)
		local d = input.Position - startPos
		local screen = gui.AbsoluteSize
		b.Position = off(
			math.clamp(origin.X + d.X, size / 2, screen.X - size / 2),
			math.clamp(origin.Y + d.Y, size / 2, screen.Y - size / 2)
		)
	end, function()
		tween(sc, 0.8, { Scale = 1 }, Enum.EasingStyle.Elastic)
	end, nil, {
		threshold = 8,
		defer = true,
		tap = function()
			if Library.Window then Library.Window:Minimize() end
		end,
	})
	addTicker("spin", function()
		local window = Library.Window
		return b.Parent ~= nil and b.Visible and profile().spin and not Library.ReducedMotion
			and not (window and window.Minimized)
	end, function()
		spin.Rotation = (os.clock() * 120) % 360
	end)
	task.defer(refreshTickers)
	if cfg.Image then api:SetImage(cfg.Image) end
	tween(sc, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
	return api
end
function Library:SetToggleButton(cfg)
	if Library.ToggleButton then Library.ToggleButton.Frame:Destroy() end
	Library.ToggleButton = createToggle(cfg or {})
	return Library.ToggleButton
end

---------------------------------------------------------------- LIQUID GLASS
-- Layered fake glass (Roblox has no real backdrop blur for GUI)
local NOISE = "rbxassetid://9968344227"
local GLASS = {
	Off = { root = 0, side = 0, card = 0, sheen = false, edge = 0.88 },
	SoftGlass = { root = 0.07, side = 0.11, card = 0.08, sheen = true, edge = 0.72 },
	Liquid26 = { root = 0.18, side = 0.3, card = 0.24, sheen = true, edge = 0.25 },
}
local GLASS_ALIAS = { Frosted = "SoftGlass" } -- 3.0 name still accepted

local function seq(points)
	local keys = {}
	for _, p in ipairs(points) do table.insert(keys, NumberSequenceKeypoint.new(p[1], p[2])) end
	return NumberSequence.new(keys)
end

local function buildGlassLayers(root)
	local layer = make("Frame", { Name = "GlassLayers", Size = scl(1, 1), BackgroundTransparency = 1, ZIndex = 1, Parent = root })
	local rim = make("Frame", { Position = off(2, 2), Size = u2(1, -4, 1, -4), BackgroundTransparency = 1, Parent = layer })
	corner(rim, 1.2)
	local rimStroke = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.8, Parent = rim })
	local rimGrad = make("UIGradient", { Rotation = 90, Transparency = seq({ { 0, 0 }, { 0.5, 1 }, { 1, 0.6 } }), Parent = rimStroke })
	local noise = make("ImageLabel", { Size = scl(1, 1), Image = NOISE, ScaleType = Enum.ScaleType.Tile, TileSize = off(128, 128), ImageTransparency = 0.95, Parent = layer })
	corner(noise, 1.2)
	-- short highlight on the top edge, moved only by input (no looping animation)
	local specular = make("Frame", {
		AnchorPoint = v2(0.5, 0), Position = u2(0.5, 0, 0, 1), Size = u2(0.42, 0, 0, 2),
		BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 6, Visible = false, Parent = root,
	})
	make("UIGradient", { Transparency = seq({ { 0, 1 }, { 0.5, 0.35 }, { 1, 1 } }), Parent = specular })

	local last = 0
	local function active()
		return Library.GlassStyle == "Liquid26" and profile().specular
	end
	local function follow(input)
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseMovement and kind ~= Enum.UserInputType.Touch then return end
		if not active() or os.clock() - last < 1 / 30 then return end
		last = os.clock()
		local size = root.AbsoluteSize
		local x = math.clamp((input.Position.X - root.AbsolutePosition.X) / math.max(size.X, 1), 0, 1)
		local y = math.clamp((input.Position.Y - root.AbsolutePosition.Y) / math.max(size.Y, 1), 0, 1)
		specular.Position = u2(math.clamp(x, 0.22, 0.78), 0, 0, 1)
		local angle = math.deg(math.atan2(y - 0.5, x - 0.5)) + 180
		rimGrad.Rotation = angle
		if Library.Window then Library.Window.EdgeGradient.Rotation = angle end
	end
	connect(root.InputChanged, follow)
	connect(root.InputBegan, function(input)
		if isPress(input) and active() then
			follow(input)
			tween(rimStroke, 0.12, { Transparency = 0.45 })
		end
	end)
	connect(root.InputEnded, function(input)
		if isPress(input) then tween(rimStroke, 0.35, { Transparency = 0.8 }) end
	end)
	connect(root.MouseLeave, function()
		rimGrad.Rotation = 90
		specular.Position = u2(0.5, 0, 0, 1)
		if Library.Window then Library.Window.EdgeGradient.Rotation = 55 end
	end)
	return { layer = layer, rim = rim, noise = noise, specular = specular }
end

-- optional real blur: glass part + DepthOfField (needs graphics quality 8+)
local acrylicParts
local function setAcrylic(state)
	if acrylicParts then
		acrylicParts.conn:Disconnect()
		acrylicParts.part:Destroy()
		acrylicParts.dof:Destroy()
		acrylicParts = nil
	end
	if not state or not Library.Window then return end
	local ok = pcall(function()
		local dof = Instance.new("DepthOfFieldEffect")
		dof.Name = "GurithenDOF"
		dof.FarIntensity, dof.NearIntensity, dof.FocusDistance, dof.InFocusRadius = 0, 1, 51.6, 50
		dof.Parent = game:GetService("Lighting")
		local part = Instance.new("Part")
		part.Name = "GurithenGlass"
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
		part.Material, part.Transparency, part.Color = Enum.Material.Glass, 0.98, Color3.new(0, 0, 0)
		part.Size = Vector3.new(1, 1, 1)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Brick
		mesh.Parent = part
		part.Parent = workspace.CurrentCamera
		local conn = connect(Run.RenderStepped, function()
			local camera, window = workspace.CurrentCamera, Library.Window
			if not camera or not window or not window.Root.Visible then
				part.Transparency = 1
				return
			end
			part.Transparency = 0.98
			if part.Parent ~= camera then part.Parent = camera end
			local root = window.Root
			local inset = GuiService:GetGuiInset()
			local p, size = root.AbsolutePosition + inset + v2(12, 12), root.AbsoluteSize - v2(24, 24)
			local look = camera.CFrame.LookVector
			local function at(x, y)
				local ray = camera:ViewportPointToRay(x, y)
				return ray.Origin + ray.Direction * (0.3 / ray.Direction:Dot(look))
			end
			local tl, tr, br = at(p.X, p.Y), at(p.X + size.X, p.Y), at(p.X + size.X, p.Y + size.Y)
			part.CFrame = CFrame.fromMatrix((tl + br) / 2, camera.CFrame.RightVector, camera.CFrame.UpVector)
			mesh.Scale = Vector3.new((tr - tl).Magnitude, (br - tr).Magnitude, 0.001)
		end)
		acrylicParts = { dof = dof, part = part, conn = conn }
	end)
	if not ok then warn("[Gurithen] Acrylic is not supported here") end
end

local function applyGlass()
	local w = Library.Window
	if not w then return end
	local g = GLASS[Library.GlassStyle] or GLASS.SoftGlass
	local extra = Library.Transparency and 0.08 or 0
	w.Root.BackgroundTransparency = g.root + extra
	w.Sidebar.BackgroundTransparency = g.side
	w.CardAlpha = g.card
	for _, tab in ipairs(w.Tabs) do
		for _, card in ipairs(tab.Cards) do card.Frame.BackgroundTransparency = g.card end
	end
	local layers = w.Glass
	local liquid = Library.GlassStyle == "Liquid26"
	layers.layer.Visible = g.sheen
	layers.rim.Visible = liquid
	layers.specular.Visible = liquid and profile().specular
	layers.noise.Visible = profile().noise
	layers.noise.ImageTransparency = liquid and 0.96 or 0.91
	local glow = Library.Effects.Border
	w.Edge.Color = glow and A() or rgb(255, 255, 255)
	w.Edge.Transparency = glow and 0.35 or g.edge
	w.EdgeGradient.Enabled = liquid and not glow
end

function Library:SetGlass(style)
	style = GLASS_ALIAS[style] or style
	if not GLASS[style] then return end
	Library.GlassStyle = style
	applyGlass()
end

function Library.ApplyQuality()
	applyGlass()
	refreshTickers()
end
function Library:SetQuality(name)
	if name ~= "Auto" and not PROFILES[name] then return end
	Library.Quality = name
	slowSamples, fastSamples = 0, 0
	Library.ApplyQuality()
end
function Library:SetReducedMotion(state)
	Library.ReducedMotion = state and true or false
	refreshTickers()
end

---------------------------------------------------------------- WINDOW (sidebar + single column)
function Library:CreateWindow(cfg)
	local HEADER = 52
	if Library.Window then
		-- script re-executed: reuse the window, AddTab rebuilds tabs of the same title
		if Library._reused then
			Library._reused = false
			for _, tab in ipairs(Library.Window.Tabs) do tab.Stale = true end
			return Library.Window
		end
		warn("[Gurithen] only one window")
		return
	end
	local wanted = cfg.Theme or "Aurora"
	Library.Theme = ThemeData[wanted] and wanted or Alias[wanted] or "Aurora"
	Library.MinimizeKey = cfg.MinimizeKey or Library.MinimizeKey
	if cfg.IslandMode then Library.IslandMode = cfg.IslandMode end
	if cfg.IslandIntroStyle then Library.IslandIntroStyle = cfg.IslandIntroStyle end

	local camera = workspace.CurrentCamera
	local view = camera and camera.ViewportSize or v2(1280, 720)
	local want = cfg.Size or off(540, 480)
	local w = math.min(want.X.Offset, math.max(340, view.X - 24))
	local h = math.min(want.Y.Offset, math.max(280, view.Y - 90))
	local sidebarW = w >= 480 and 140 or 120
	local collapsedW = 46

	local window = { Minimized = false, Tabs = {}, Selected = nil, SidebarCollapsed = false, SidebarWidth = sidebarW }
	local root = make("Frame", {
		AnchorPoint = v2(0.5, 0.5), Position = scl(0.5, 0.5),
		Size = off(w, h), Parent = gui,
	})
	window.Root = root
	window.Glass = buildGlassLayers(root)
	paint(root, function(o, t) o.BackgroundColor3 = t.Bg end)
	corner(root, 1.2)
	local bgGrad = make("UIGradient", { Rotation = 50, Parent = root })
	paint(bgGrad, function(o, t) o.Color = ColorSequence.new(t.Bg, t.Bg2) end)
	local edge = make("UIStroke", {
		Thickness = 1, Color = rgb(255, 255, 255), Transparency = 0.88, Parent = root,
	})
	window.Edge = edge
	window.EdgeGradient = make("UIGradient", {
		Rotation = 55, Transparency = seq({ { 0, 0 }, { 0.45, 0.85 }, { 0.75, 0.9 }, { 1, 0.25 } }), Parent = edge,
	})
	local scale = make("UIScale", { Parent = root })
	window.Scale = scale

	local background = make("ImageLabel", {
		Size = scl(1, 1), ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.9,
		ZIndex = 1, Parent = root,
	})
	window.Background = background
	corner(background, 1.2)

	-- SIDEBAR
	local sidebar = make("Frame", {
		Size = u2(0, sidebarW, 1, 0), Parent = root, ZIndex = 2, ClipsDescendants = true,
	})
	paint(sidebar, function(o, t) o.BackgroundColor3 = t.Sidebar end)
	corner(sidebar, 1.2)
	window.Sidebar = sidebar
	root.ClipsDescendants = true

	-- Vertical divider between sidebar and content
	local sideDivider = make("Frame", {
		Position = u2(0, sidebarW, 0, 0), Size = u2(0, 1, 1, 0),
		BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.82,
		ZIndex = 3, Parent = root,
	})
	paint(sideDivider, function(o, t)
		o.BackgroundColor3 = blend(t.Text, t.Bg, 0.75)
	end)

	-- Header (trong content area)
	local contentX = sidebarW + 1
	local header = make("TextButton", {
		Size = u2(1, -contentX, 0, HEADER), Position = off(contentX, 0),
		BackgroundTransparency = 1, Text = "", ZIndex = 2, Parent = root,
	})
	local title = label({
		Position = off(16, 9), Size = u2(1, -240, 0, 22),
		Text = cfg.Title or "Gurithen", TextSize = 18, RichText = true,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = header,
	}, true)
	local subtitle = label({
		Position = off(16, 31), Size = u2(1, -240, 0, 15),
		Text = cfg.SubTitle or "", TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = header,
	}, false, true)

	-- Header divider
	local headerDivider = make("Frame", {
		Position = off(contentX, HEADER), Size = u2(1, -contentX, 0, 1),
		BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.82, ZIndex = 3, Parent = root,
	})
	paint(headerDivider, function(o, t)
		o.BackgroundColor3 = blend(t.Text, t.Bg, 0.75)
	end)

	-- Search (trong header)
	local search = make("TextBox", {
		AnchorPoint = v2(1, 0), Position = u2(1, -84, 0, 12),
		Size = off(w < 580 and 104 or 150, 28), Text = "",
		PlaceholderText = "Tìm...", TextSize = 13, ClearTextOnFocus = false,
		ClipsDescendants = true, Visible = cfg.Search ~= false, ZIndex = 3, Parent = header,
	})
	make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 24), Parent = search })
	local clear = noTranslate(make("TextButton", {
		AnchorPoint = v2(1, 0.5), Position = u2(1, 22, 0.5, 0), Size = off(20, 20), Text = "X",
		TextSize = 10, Font = Enum.Font.GothamBold, BackgroundTransparency = 0.85, Visible = false, ZIndex = 4, Parent = search,
	}))
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = clear })
	paint(clear, function(o, t) o.TextColor3 = t.Text o.BackgroundColor3 = t.Sub end)
	connect(clear.MouseButton1Click, function() search.Text = "" end)
	connect(search:GetPropertyChangedSignal("Text"), function() clear.Visible = search.Text ~= "" end)
	corner(search, true) stroke(search, 0.65)
	paint(search, function(o, t)
		o.BackgroundColor3 = t.Element o.TextColor3 = t.Text
		o.PlaceholderColor3 = t.Sub o.Font = t.Body
	end)
	-- game name / subtitle badge right after the title
	local badgeText = type(cfg.Badge) == "string" and cfg.Badge or (type(cfg.GameName) == "string" and cfg.GameName) or nil
	local useSubtitle = badgeText == nil and not cfg.GameName
	if useSubtitle then
		badgeText = cfg.SubTitle or ""
		subtitle.Visible = false
		title.Position = off(16, 16)
	end
	local badge = label({
		Size = off(0, 18), Text = badgeText or "", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = header,
	}, false, true)
	paint(badge, function(o, t) o.BackgroundColor3 = t.Element end)
	badge.BackgroundTransparency = 0.15
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = badge })
	local function fitHeader(sideWidth)
		local space = w - (sideWidth or sidebarW) - 16 - (cfg.Search ~= false and search.Size.X.Offset + 92 or 88)
		local function textW(o)
			return TextService:GetTextSize((o.Text:gsub("<[^>]->", "")), o.TextSize, o.Font, v2(1000, 40)).X
		end
		local want = badge.Text ~= "" and textW(badge) + 14 or 0
		local titleW = math.max(40, math.min(textW(title) + 2, want > 0 and math.max(space - want - 6, space * 0.6) or space))
		local badgeW = math.min(want, space - titleW - 6)
		title.Size = off(titleW, 22)
		badge.Visible = badgeW >= 34
		badge.Size = off(math.max(badgeW, 0), 18)
		badge.Position = off(16 + titleW + 6, useSubtitle and 18 or 11)
		subtitle.Size = off(math.max(space, 40), 15)
	end
	fitHeader()
	connect(title:GetPropertyChangedSignal("Text"), function() fitHeader(window.SidebarCollapsed and collapsedW or sidebarW) end)
	connect(badge:GetPropertyChangedSignal("Text"), function() fitHeader(window.SidebarCollapsed and collapsedW or sidebarW) end)
	if cfg.GameName == true then
		task.spawn(function()
			local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
			if ok and badge.Parent then badge.Text = info.Name end
		end)
	end

	local hide = chip(header, "—", off(28, 28), false)
	hide.AnchorPoint, hide.Position = v2(1, 0), u2(1, -48, 0, 12)
	hide.ZIndex = 3
	local close = chip(header, "X", off(28, 28), true)
	close.AnchorPoint, close.Position = v2(1, 0), u2(1, -12, 0, 12)
	close.ZIndex = 3

	-- FIX: tabList is now a ScrollingFrame so many tabs scroll smoothly on mobile
	local tabList = make("ScrollingFrame", {
		Position = off(8, 10),
		Size = u2(1, -16, 1, -108),
		BackgroundTransparency = 1, Parent = sidebar,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		CanvasSize = UDim2.new(0, 0, 0, 0),
	})
	local tabListLayout = list(tabList, 4)

	-- Sliding indicator
	local indicator = make("Frame", {
		AnchorPoint = v2(0, 0.5), Position = off(2, 0),
		Size = off(3, 16), BackgroundColor3 = A(), ZIndex = 5, Parent = sidebar,
	})
	corner(indicator, true)
	indicator.Visible = false

	-- Sidebar footer: avatar + name
	local footer = make("Frame", {
		Position = u2(0, 0, 1, -58), Size = u2(1, 0, 0, 58),
		BackgroundTransparency = 1, Parent = sidebar,
	})
	local footerDivider = make("Frame", {
		Position = u2(0, 0, 1, -58), Size = u2(1, 0, 0, 1),
		BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.85, Parent = sidebar,
	})
	paint(footerDivider, function(o, t)
		o.BackgroundColor3 = blend(t.Text, t.Bg, 0.75)
	end)
	local avatar = make("ImageLabel", {
		Position = off(10, 12), Size = off(32, 32),
		BackgroundColor3 = T().Element, Parent = footer,
	})
	corner(avatar, true)
	pcall(function()
		avatar.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
	end)
	local nameLabel = label({
		Position = off(50, 13), Size = u2(1, -56, 0, 16),
		Text = LocalPlayer.DisplayName, TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = footer,
	}, true)
	local subLabel = label({
		Position = off(50, 30), Size = u2(1, -56, 0, 14),
		Text = "@" .. LocalPlayer.Name, TextSize = 11,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = footer,
	}, false, true)
	noTranslate(nameLabel) noTranslate(subLabel)
	local footerScale = make("UIScale", { Parent = footer })

	-- FIX: collapse button placed in its own row above footerDivider (clear of edge/footer)
	local collapseRow = make("Frame", {
		Position = u2(0, 0, 1, -93), Size = u2(1, 0, 0, 30),
		BackgroundTransparency = 1, Parent = sidebar,
	})
	local collapseBtn = chip(collapseRow, "<", off(26, 26), false)
	collapseBtn.AnchorPoint, collapseBtn.Position = v2(1, 0.5), u2(1, -8, 0.5, 0)
	collapseBtn.ZIndex = 4

	-- Pages container
	local pagesHolder = make("Frame", {
		Position = off(contentX, HEADER + 2), Size = u2(1, -contentX - 2, 1, -(HEADER + 4)),
		BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2, Parent = root,
	})

	-- Sidebar look refresh
	local function sidebarLook()
		for _, tab in ipairs(window.Tabs) do
			local on = tab == window.Selected
			tab.Button.BackgroundColor3 = on and A() or T().Element
			tab.Button.BackgroundTransparency = on and 0.82 or 1
			tab.Text.TextColor3 = on and T().Text or T().Sub
			tab.Text.TextTransparency = window.SidebarCollapsed and 1 or 0
			tab.Icon.ImageColor3 = on and A() or T().Sub
			tab.Indicator.Visible = on and not window.SidebarCollapsed
			-- FIX: center icon when collapsed
			if window.SidebarCollapsed then
				tab.Icon.AnchorPoint = v2(0.5, 0)
				tab.Icon.Position = u2(0.5, 0, 0, 7)
			else
				tab.Icon.AnchorPoint = v2(0, 0)
				tab.Icon.Position = off(10, 7)
			end
		end
	end
	table.insert(hooks, sidebarLook)

	local function moveIndicator(tab, instant)
		if not tab or window.SidebarCollapsed then
			indicator.Visible = false
			return
		end
		-- hide it when the active tab is scrolled out of the list
		local middle = tab.Button.AbsolutePosition.Y + tab.Button.AbsoluteSize.Y / 2
		indicator.Visible = middle >= tabList.AbsolutePosition.Y + 8 and middle <= tabList.AbsolutePosition.Y + tabList.AbsoluteSize.Y - 8
		local y = (tab.Button.AbsolutePosition.Y - sidebar.AbsolutePosition.Y + tab.Button.AbsoluteSize.Y / 2) / math.max(scale.Scale, 0.05)
		if instant then
			indicator.Position = off(2, y)
		else
			tween(indicator, 0.3, { Position = off(2, y) }, Enum.EasingStyle.Quint)
		end
	end

	connect(tabList:GetPropertyChangedSignal("CanvasPosition"), function()
		if window.Selected then moveIndicator(window.Selected, true) end
	end)

	-- Sidebar collapse toggle
	local function toggleSidebar(state)
		if state == nil then window.SidebarCollapsed = not window.SidebarCollapsed else window.SidebarCollapsed = state end
		local targetW = window.SidebarCollapsed and collapsedW or sidebarW
		local contentX2 = targetW + 1
		tween(sidebar, 0.3, { Size = u2(0, targetW, 1, 0) }, Enum.EasingStyle.Quint)
		tween(sideDivider, 0.3, { Position = u2(0, targetW, 0, 0) }, Enum.EasingStyle.Quint)
		tween(header, 0.3, { Position = off(contentX2, 0), Size = u2(1, -contentX2, 0, HEADER) }, Enum.EasingStyle.Quint)
		tween(headerDivider, 0.3, { Position = off(contentX2, HEADER), Size = u2(1, -contentX2, 0, 1) }, Enum.EasingStyle.Quint)
		tween(pagesHolder, 0.3, { Position = off(contentX2, HEADER + 2), Size = u2(1, -contentX2 - 2, 1, -(HEADER + 4)) }, Enum.EasingStyle.Quint)
		collapseBtn.Text = window.SidebarCollapsed and ">" or "<"
		tween(collapseBtn, 0.3, {
			AnchorPoint = window.SidebarCollapsed and v2(0.5, 0.5) or v2(1, 0.5),
			Position = window.SidebarCollapsed and scl(0.5, 0.5) or u2(1, -8, 0.5, 0),
		})
		-- FIX: hide name/sub when collapsed and centre avatar instead of scaling whole footer to 0
		nameLabel.Visible = not window.SidebarCollapsed
		subLabel.Visible = not window.SidebarCollapsed
		if window.SidebarCollapsed then
			avatar.AnchorPoint = v2(0.5, 0)
			avatar.Position = u2(0.5, 0, 0, 12)
		else
			avatar.AnchorPoint = v2(0, 0)
			avatar.Position = off(10, 12)
		end
		sidebarLook()
		fitHeader(targetW)
		if window.Selected then moveIndicator(window.Selected) end
		playSound(window.SidebarCollapsed and 0.85 or 1.1, 0.16)
	end
	connect(collapseBtn.MouseButton1Click, function() toggleSidebar() end)

	-- Search
	-- per-tab scroll memory
	local function saveScroll(tab)
		if tab and not tab.Restoring then tab.Scroll = tab.Page.CanvasPosition end
	end
	local function restoreScroll(tab)
		if not tab then return end
		local saved = tab.Scroll or v2(0, 0)
		tab.Restoring = (tab.Restoring or 0) + 1
		local token = tab.Restoring
		local function apply()
			if tab.Restoring ~= token or window.Selected ~= tab or window.Minimized then return end
			tab.UpdateCanvas()
			tab.Page.CanvasPosition = saved
		end
		task.defer(apply)
		task.delay(0.05, apply)
		task.delay(0.5, function()
			apply()
			if tab.Restoring == token then tab.Restoring = nil end
		end)
	end
	function window:RestoreView()
		local tab = self.Selected
		if not tab then return end
		restoreScroll(tab)
		task.delay(0.05, function()
			if window.Selected == tab then moveIndicator(tab, true) end
		end)
	end

	local function applySearch()
		local query = search.Text:lower()
		local tab = window.Selected
		if not tab then return end
		for _, card in ipairs(tab.Cards) do
			local any = false
			local whole = card.Name:lower():find(query, 1, true) ~= nil
			for _, r in ipairs(card.Rows) do
				if not r.Dead then
					r.Frame.Visible = query == "" or whole or r.Title.Text:lower():find(query, 1, true) ~= nil
					any = any or r.Frame.Visible
				end
			end
			card.Frame.Visible = any or query == ""
		end
		if tab.Page and tab.UpdateCanvas then tab.UpdateCanvas() end
	end
	connect(search:GetPropertyChangedSignal("Text"), applySearch)

	function window:SelectTab(index)
		local tab = self.Tabs[index] or self.Tabs[1]
		if not tab then return end
		local prev = self.Selected
		if prev == tab then return end
		saveScroll(prev)
		if prev then prev.Restoring = nil end
		self.Selected = tab
		if not tab.Column.Parent then
			tab.Column.Parent = tab.Page -- lazy: laid out on first visit
			for _, hook in ipairs(hooks) do hook() end
		end
		playSound(1.05, 0.14)
		for _, other in ipairs(self.Tabs) do
			if other == tab then
				other.Page.Visible = true
				other.PageGroup.Visible = true
			else
				other.Page.Visible = false
				other.PageGroup.Visible = false
			end
		end
		-- FIX: slide animation without CanvasGroup (CanvasGroup was swallowing touch on mobile)
		tab.Page.Position = off(0, 10)
		tween(tab.Page, 0.3, { Position = off(0, 0) }, Enum.EasingStyle.Quint)
		sidebarLook()
		moveIndicator(tab)
		task.delay(0.45, function()
			if window.Selected == tab then moveIndicator(tab) end
		end)
		applySearch()
		restoreScroll(tab)
	end

	function window:AddTab(info)
		for _, existing in ipairs(self.Tabs) do
			if existing.Stale and existing.Name == info.Title then
				existing.Stale = nil
				existing.Reset()
				return existing
			end
		end
		local tab = setmetatable({ Cards = {}, Type = "Tab", Name = info.Title }, Elements)
		local index = #self.Tabs + 1
		local button = make("TextButton", {
			Size = u2(1, 0, 0, 34), BackgroundTransparency = 1,
			Text = "", LayoutOrder = index, Parent = tabList, ZIndex = 3,
		})
		tabList.CanvasSize = off(0, index * 38)
		corner(button, 0.6)
		local btnScale = make("UIScale", { Parent = button })
		local icon = make("ImageLabel", {
			AnchorPoint = v2(0, 0), Position = off(10, 7), Size = off(20, 20),
			BackgroundTransparency = 1, Visible = false, ImageColor3 = T().Sub, Parent = button,
		})
		if info.Icon and info.Icon ~= "" then
			icon.Visible = true
			setImage(icon, info.Icon)
		end
		local text = label({
			Position = off(36, 0), Size = u2(1, -42, 1, 0),
			Text = info.Title or "Tab", TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, Parent = button,
		}, false)
		local tabIndicator = make("Frame", { Size = off(0, 0), Parent = button, Visible = false })

		-- FIX: plain Frame wrapper instead of CanvasGroup (touch-safe on mobile)
		local pageGroup = make("Frame", {
			Size = scl(1, 1), BackgroundTransparency = 1, Visible = false, Parent = pagesHolder,
		})
		local page = make("ScrollingFrame", {
			Size = scl(1, 1), BackgroundTransparency = 1, Visible = true,
			CanvasSize = UDim2.new(0, 0, 0, 0), ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 3, ElasticBehavior = Enum.ElasticBehavior.Never,
			Parent = pageGroup,
		})
		local column = make("Frame", {
			Position = off(10, 6), Size = u2(1, -20, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = index == 1 and page or nil,
		})
		table.insert(cleanups, function() column:Destroy() end)
		local columnLayout = list(column, 10)

		tab.Button, tab.Text, tab.Icon, tab.Indicator = button, text, icon, tabIndicator
		tab.Page, tab.PageGroup, tab.Column = page, pageGroup, column
		-- buttons/textboxes tracked as they appear, so dragging never scans the tree
		local interactive = {}
		tab.Interactive = interactive
		connect(page.DescendantAdded, function(d)
			if d:IsA("GuiButton") or d:IsA("TextBox") then interactive[d] = true end
		end)
		connect(page.DescendantRemoving, function(d) interactive[d] = nil end)
		for _, d in ipairs(page:GetDescendants()) do -- once, at creation
			if d:IsA("GuiButton") or d:IsA("TextBox") then interactive[d] = true end
		end
		local function userScrolled(input)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseWheel or kind == Enum.UserInputType.MouseButton1 then
				tab.Restoring = nil
			end
		end
		connect(page.InputBegan, userScrolled)
		connect(page.InputChanged, userScrolled)
		tab.UpdateCanvas = function()
			if window.Minimized or scale.Scale < 0.05 then return end
			page.CanvasSize = UDim2.new(0, 0, 0, math.ceil(columnLayout.AbsoluteContentSize.Y / scale.Scale) + 20)
		end
		connect(columnLayout:GetPropertyChangedSignal("AbsoluteContentSize"), tab.UpdateCanvas)
		connect(scale:GetPropertyChangedSignal("Scale"), tab.UpdateCanvas)

		local function newCard(name)
			local frame = make("Frame", {
				Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = #tab.Cards + 1, Parent = column,
			})
			paint(frame, function(o, t) o.BackgroundColor3 = t.Card end)
			frame.BackgroundTransparency = window.CardAlpha or 0
			corner(frame, 0.9) stroke(frame, 0.75) pad(frame, 14, 12) list(frame, 9)
			local firstLineIdx = 1
			if name ~= "" then
				label({
					Size = u2(1, 0, 0, 20), Text = name, TextSize = 15,
					LayoutOrder = firstLineIdx, Parent = frame,
				}, true)
				firstLineIdx = firstLineIdx + 1
				local line = make("Frame", {
					Size = off(28, 3), BackgroundColor3 = Color3.new(1, 1, 1),
					LayoutOrder = firstLineIdx, Parent = frame,
				})
				gradient(line)
				firstLineIdx = firstLineIdx + 1
			end
			local body = make("Frame", {
				Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1, LayoutOrder = firstLineIdx, Parent = frame,
			})
			list(body, 12)
			local card = { Frame = frame, Body = body, Name = name, Rows = {}, Count = 0 }
			table.insert(tab.Cards, card)
			frame.Position = off(0, 6)
			local fs = 0.85
			local uis = make("UIScale", { Scale = fs, Parent = frame })
			tween(frame, 0.35, { Position = off(0, 0) }, Enum.EasingStyle.Quint)
			tween(uis, 0.35, { Scale = 1 }, Enum.EasingStyle.Quint)
			task.defer(tab.UpdateCanvas)
			return card
		end
		local loose
		function tab.Reset()
			for idx, option in pairs(Library.Options) do
				if typeof(option.Frame) == "Instance" and option.Frame:IsDescendantOf(column) then
					Library.Options[idx] = nil
				end
			end
			for _, card in ipairs(tab.Cards) do card.Frame:Destroy() end
			table.clear(tab.Cards)
			loose, tab.Scroll = nil, nil
		end
		function tab:_card()
			loose = loose or newCard("")
			return loose
		end
		function tab:AddSection(name)
			local card = newCard(name or "")
			loose = nil
			local section = setmetatable({ Type = "Section" }, Elements)
			function section:_card() return card end
			return section
		end
		connect(button.MouseEnter, function()
			if Library.Effects.Hover and window.Selected ~= tab then
				tween(button, 0.18, { BackgroundTransparency = 0.88 })
				tween(btnScale, 0.18, { Scale = 1.02 })
			end
		end)
		connect(button.MouseLeave, function()
			if Library.Effects.Hover and window.Selected ~= tab then
				tween(button, 0.22, { BackgroundTransparency = 1 })
				tween(btnScale, 0.22, { Scale = 1 })
			end
		end)
		connect(button.MouseButton1Click, function() window:SelectTab(index) end)
		table.insert(self.Tabs, tab)
		if index == 1 then self:SelectTab(1) else sidebarLook() end
		return tab
	end

	function window:Minimize()
		-- only Scale/Visible change here: Position, Size and AnchorPoint stay as the user left them
		if not self.Minimized then saveScroll(self.Selected) end
		self.Minimized = not self.Minimized
		if self.Minimized then
			if self.Selected then self.Selected.Restoring = nil end
			tween(scale, 0.18, { Scale = 0 })
			task.delay(0.18, function() if window.Minimized then root.Visible = false end end)
		else
			root.Visible = true
			tween(scale, 0.45, { Scale = window.UserScale or 1 }, Library.GlassStyle == "Liquid26" and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
			self:RestoreView()
		end
		refreshTickers()
		playSound(self.Minimized and 0.7 or 1.2, 0.18)
	end

	function window:Dialog(info)
		local shade = make("TextButton", {
			Size = scl(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1, Text = "", ZIndex = 10, Parent = root,
		})
		corner(shade, 1.2)
		tween(shade, 0.2, { BackgroundTransparency = 0.55 })
		local box = make("Frame", {
			AnchorPoint = v2(0.5, 0.5), Position = scl(0.5, 0.5),
			Size = off(math.min(340, w - 40), 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = shade,
		})
		paint(box, function(o, t) o.BackgroundColor3 = t.Card end)
		corner(box) stroke(box, 0.1) pad(box, 18, 16) list(box, 12)
		label({
			Size = u2(1, 0, 0, 22), Text = info.Title or "Dialog", TextSize = 17,
			LayoutOrder = 1, Parent = box,
		}, true)
		label({
			Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			Text = info.Content or "", TextWrapped = true, TextSize = 13,
			LayoutOrder = 2, Parent = box,
		}, false, true)
		local row2 = make("Frame", {
			Size = u2(1, 0, 0, 32), BackgroundTransparency = 1,
			LayoutOrder = 3, Parent = box,
		})
		list(row2, 8, true)
		local function closeDialog()
			tween(shade, 0.2, { BackgroundTransparency = 1 })
			task.delay(0.22, function() shade:Destroy() end)
		end
		local buttons = info.Buttons or {
			{ Title = info.ConfirmText or "OK", Callback = info.Callback },
			{ Title = info.CancelText or "Cancel" },
		}
		local count = #buttons
		for i, entry in ipairs(buttons) do
			local b = chip(row2, entry.Title or "OK", u2(1 / count, -math.ceil(8 * (count - 1) / count), 1, 0), i == 1)
			b.LayoutOrder = i
			connect(b.MouseButton1Click, function()
				Library:SafeCallback(entry.Callback)
				closeDialog()
			end)
		end
		connect(shade.MouseButton1Click, closeDialog)
		return box
	end

	-- hide / close / keyboard
	connect(hide.MouseButton1Click, function() window:Minimize() end)
	connect(close.MouseButton1Click, function()
		window:Dialog({ Title = "Đóng Gurithen?", Content = "UI sẽ được gỡ hoàn toàn.", Buttons = {
			{ Title = "Đóng", Callback = function() Library:Destroy() end }, { Title = "Hủy" },
		} })
	end)
	connect(UIS.InputBegan, function(input)
		if not Library.Shown or UIS:GetFocusedTextBox() or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local bind = Library.MinimizeKeybind
		local name = bind and bind.Value or Library.MinimizeKey.Name
		if input.KeyCode.Name == name then window:Minimize() end
	end)

	-- window drag
	local function over(g, point)
		if not g.Visible then return false end
		local p, size = g.AbsolutePosition, g.AbsoluteSize
		return point.X >= p.X and point.X <= p.X + size.X and point.Y >= p.Y and point.Y <= p.Y + size.Y
	end
	local function bindWindowDrag(frame, blocked)
		local origin, startPos
		drag(frame, function(input)
			startPos, origin = input.Position, root.Position
		end, function(input)
			if window.Minimized then return end
			local d = input.Position - startPos
			local current = workspace.CurrentCamera
			local screen = current and current.ViewportSize or view
			local x = math.clamp(origin.X.Offset + d.X, -screen.X / 2 + 40, screen.X / 2 - 40)
			local top = h / 2 - screen.Y / 2
			local y = math.clamp(origin.Y.Offset + d.Y, top, math.max(top, screen.Y / 2 + h / 2 - HEADER))
			root.Position = u2(0.5, x, 0.5, y)
		end, nil, nil, {
			threshold = 6,
			defer = true,
			ignore = function(input)
				return window.Minimized or blocked(input.Position)
			end,
		})
	end
	bindWindowDrag(header, function(point)
		return over(search, point) or over(hide, point) or over(close, point)
	end)
	bindWindowDrag(sidebar, function(point) -- the footer is part of the sidebar
		return over(tabList, point) or over(collapseBtn, point)
	end)
	bindWindowDrag(pagesHolder, function(point)
		local tab = window.Selected
		if not tab then return false end
		if tab.Page.CanvasSize.Y.Offset > tab.Page.AbsoluteSize.Y / math.max(scale.Scale, 0.05) then return true end
		for d in pairs(tab.Interactive) do
			if over(d, point) then return true end
		end
		return false
	end)

	-- particles
	local particles = make("Frame", { Size = scl(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1, Parent = root })
	local nextParticle = 0
	addTicker("particles", function()
		return Library.Effects.Particles and not window.Minimized and not Library.ReducedMotion and profile().particles > 0
	end, function()
		local now = os.clock()
		if now < nextParticle then return end
		nextParticle = now + math.max(profile().particles, 0.2)
		local x, life = math.random(), math.random(50, 80) / 10
		local kind = math.random(1, 3) -- 1 circle, 2 diamond, 3 streak
		local size = math.random(4, 8)
		local p = make("Frame", {
			Position = u2(x, 0, 0, -12), Size = kind == 3 and off(2, size * 2) or off(size, size),
			Rotation = kind == 2 and 45 or 0, BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.45, Parent = particles,
		})
		make("UICorner", { CornerRadius = kind == 2 and UDim.new(0, 1) or UDim.new(1, 0), Parent = p })
		make("UIGradient", { Rotation = 45, Color = ColorSequence.new(A(), T().Accent2), Parent = p })
		tween(p, life, {
			Position = u2(x + math.random(-10, 10) / 100, 0, 1, 10), BackgroundTransparency = 1,
			Rotation = p.Rotation + math.random(-90, 90),
		}, Enum.EasingStyle.Linear)
		task.delay(life, p.Destroy, p)
	end, function()
		particles:ClearAllChildren()
	end)

	Library.Window = window
	if cfg.Particles ~= nil then Library.Effects.Particles = cfg.Particles end
	if cfg.GlowBorder ~= nil then Library:SetGlowBorder(cfg.GlowBorder) end
	if cfg.BackgroundImage then Library:SetBackgroundImage(cfg.BackgroundImage, cfg.BackgroundTransparency) end
	if cfg.Glass ~= nil then
		local style = GLASS_ALIAS[cfg.Glass] or cfg.Glass
		Library.GlassStyle = GLASS[style] and style or "Off"
	end
	if cfg.Quality then Library:SetQuality(cfg.Quality) end
	if cfg.ReducedMotion ~= nil then Library:SetReducedMotion(cfg.ReducedMotion) end
	if cfg.NotifyStyle then Library.NotifyStyle = cfg.NotifyStyle end
	applyGlass()
	table.insert(hooks, applyGlass)
	if cfg.Acrylic then Library:ToggleAcrylic(true) end
	if cfg.Language then Library:SetLanguage(cfg.Language) end
	if cfg.ToggleButton ~= false then
		Library:SetToggleButton(type(cfg.ToggleButton) == "table" and cfg.ToggleButton or {})
	end
	return window
end

---------------------------------------------------------------- AUTO TRANSLATE
local HttpService = game:GetService("HttpService")
local LANGS = { "en", "vi", "ja", "ko", "zh-CN", "es", "fr", "de", "ru", "id", "th" }
-- offline dictionary: one row per phrase, columns in the order of LANGS
local PHRASES = {
	{ "Settings", "Cài đặt", "設定", "설정", "设置", "Ajustes", "Paramètres", "Einstellungen", "Настройки", "Pengaturan", "การตั้งค่า" },
	{ "Main", "Chính", "メイン", "메인", "主页", "Principal", "Principal", "Start", "Главная", "Utama", "หลัก" },
	{ "Search...", "Tìm...", "検索...", "검색...", "搜索...", "Buscar...", "Chercher...", "Suchen...", "Поиск...", "Cari...", "ค้นหา..." },
	{ "Close", "Đóng", "閉じる", "닫기", "关闭", "Cerrar", "Fermer", "Schließen", "Закрыть", "Tutup", "ปิด" },
	{ "Cancel", "Hủy", "キャンセル", "취소", "取消", "Cancelar", "Annuler", "Abbrechen", "Отмена", "Batal", "ยกเลิก" },
	{ "Language", "Ngôn ngữ", "言語", "언어", "语言", "Idioma", "Langue", "Sprache", "Язык", "Bahasa", "ภาษา" },
	{ "Theme", "Giao diện", "テーマ", "테마", "主题", "Tema", "Thème", "Design", "Тема", "Tema", "ธีม" },
	{ "Notification", "Thông báo", "通知", "알림", "通知", "Aviso", "Notification", "Hinweis", "Уведомление", "Notifikasi", "การแจ้งเตือน" },
	{ "Ready", "Sẵn sàng", "準備完了", "준비 완료", "就绪", "Listo", "Prêt", "Bereit", "Готово", "Siap", "พร้อม" },
	{ "Sound", "Âm thanh", "サウンド", "소리", "声音", "Sonido", "Son", "Ton", "Звук", "Suara", "เสียง" },
	{ "Particles", "Hạt nổi", "パーティクル", "입자", "粒子", "Partículas", "Particules", "Partikel", "Частицы", "Partikel", "อนุภาค" },
	{ "UI scale (%)", "Cỡ UI (%)", "UIサイズ (%)", "UI 크기 (%)", "界面大小 (%)", "Escala (%)", "Échelle (%)", "UI-Größe (%)", "Масштаб (%)", "Skala UI (%)", "ขนาด UI (%)" },
}
local phraseIndex = {}
for _, row_ in ipairs(PHRASES) do
	for _, word in ipairs(row_) do phraseIndex[word] = row_ end
end
local function fromDictionary(text, lang)
	local row_ = phraseIndex[text]
	local column = table.find(LANGS, lang)
	return row_ and column and row_[column] or nil
end

Library.Language = "Original"
Library.TranslateStatus = "off"
local cache, queue, queued, tracked = {}, {}, {}, {}
local generation, working, failures, offlineUntil, warned = 0, nil, 0, 0, false

local function isPlayerName(text)
	local padded = " " .. text:gsub("[,!%.%?:;]", " ") .. " "
	for _, p in ipairs(Players:GetPlayers()) do
		for _, name in ipairs({ p.Name, p.DisplayName }) do
			if text == name or (#name >= 4 and padded:find(" " .. name .. " ", 1, true)) then return true end
		end
	end
	return false
end

-- "A, B, C" / "X/Y/Z" style lists of short codes
local function isCodeList(text)
	if not text:find("[,/|]") then return false end
	for token in text:gmatch("[^%s,/|]+") do
		if not (#token == 1 or (#token <= 3 and token:match("^[%u%d]+$"))) then return false end
	end
	return true
end

local function translatable(text)
	text = text:gsub("<[^>]->", ""):match("^%s*(.-)%s*$")
	if #text <= 2 or text == "Gurithen" or text == "Gurithen Lib" then return false end
	if not (text:find("%a") or text:find("[\194-\244]")) then return false end -- numbers, symbols
	if text:match("^%l%l%-%u%u$") or text:find("://", 1, true) or text:match("^www%.")
		or text:match("^rbx") or text:match("^@[%w_]+$") then return false end
	if text:match("^[vV]?%d+%.%d[%.%d]*[%-%w]*$") or text:match("^[vV]%d+$") then return false end -- versions
	if text:match("^[%+%-]?%d[%d%.,:]*%s?%%?%a?%a?%a?$") then return false end -- 60 FPS, 12ms, 5%
	if not text:find("%s") and #text >= 6 and text:find("%d") and text:match("^[%w_%-]+$") then return false end -- IDs
	return not isCodeList(text) and not isPlayerName(text)
end

local function excluded(obj)
	local node = obj
	while node and node ~= gui and node ~= islandGui do
		if node:GetAttribute("NoTranslate") then return true end
		node = node.Parent
	end
	return false
end

local function requestUrl(url)
	local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
	if req then
		local res = req({ Url = url, Method = "GET" })
		assert(res and (res.StatusCode or 200) == 200, "http error")
		return res.Body
	end
	return game:HttpGet(url)
end

-- yields; returns the translation or nil. Gives up after 8 seconds
local function online(text, lang)
	local done, result = false, nil
	task.spawn(function()
		local ok, value = pcall(function()
			local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&dt=t&tl=" .. lang .. "&q=" .. HttpService:UrlEncode(text)
			local data = HttpService:JSONDecode(requestUrl(url))
			local out = {}
			for _, part in ipairs(data[1]) do table.insert(out, part[1]) end
			return table.concat(out)
		end)
		if ok and value ~= "" then result = value end
		done = true
	end)
	local started = os.clock()
	while not done and os.clock() - started < 8 do task.wait(0.05) end
	return result
end

local function lookup(text, lang)
	return (cache[lang] and cache[lang][text]) or fromDictionary(text, lang)
end

local function render(obj)
	local st = tracked[obj]
	if not st or not obj.Parent then return end
	local value = st.source
	if Library.Language ~= "Original" and not excluded(obj) and translatable(st.source) then
		local plain = st.source:gsub("<[^>]->", "")
		local found = lookup(plain, Library.Language)
		if found then
			value = found
		else
			local key = Library.Language .. "\0" .. plain
			if not queued[key] then
				queued[key] = {}
				table.insert(queue, { key = key, text = plain, lang = Library.Language })
			end
			queued[key][obj] = true
		end
	end
	st.applied = value
	if obj[st.prop] ~= value then obj[st.prop] = value end
end

-- up to 20 single-line strings / ~900 bytes per request
local function nextBatch()
	local batch, size = {}, 0
	while queue[1] and #batch < 20 do
		local job = queue[1]
		local multiline = job.text:find("\n") ~= nil
		if #batch > 0 and (multiline or size + #job.text > 900) then break end
		table.insert(batch, table.remove(queue, 1))
		size = size + #job.text
		if multiline then break end
	end
	return batch
end

local function translateBatch(batch, lang)
	local texts = {}
	for i, job in ipairs(batch) do texts[i] = job.text end
	local joined = online(table.concat(texts, "\n"), lang)
	if not joined then return nil end
	if #batch == 1 then return { joined } end
	local out = {}
	for line in (joined .. "\n"):gmatch("([^\n]*)\n") do
		table.insert(out, (line:match("^%s*(.-)%s*$")))
	end
	if #out == #batch then return out end
	out = {} -- the service merged lines: redo one by one
	for i, job in ipairs(batch) do out[i] = online(job.text, lang) or false end
	return out
end

local function work()
	if working == generation then return end
	local mine = generation
	working = mine
	task.defer(function() -- deferred so that one frame's strings share a batch
		while mine == generation and #queue > 0 and not Library.Unloaded do
			local batch = nextBatch()
			local lang = batch[1].lang
			local results
			if os.clock() >= offlineUntil then results = translateBatch(batch, lang) end
			if results then
				cache[lang] = cache[lang] or {}
				for i, job in ipairs(batch) do
					if results[i] and results[i] ~= "" then cache[lang][job.text] = results[i] end
				end
			end
			if mine ~= generation then break end -- language switched: keep the cache, drop the render
			if results then
				failures, Library.TranslateStatus = 0, "online"
			elseif os.clock() >= offlineUntil then
				failures = failures + 1
				if failures >= 3 then
					offlineUntil, failures = os.clock() + 60, 0
					Library.TranslateStatus = "offline"
					if not warned then
						warned = true
						Library:Notify({ Title = "Translate offline", Content = "Using the built-in dictionary only", Type = "warning", Duration = 5 })
					end
				end
			end
			for _, job in ipairs(batch) do
				local waiting = queued[job.key]
				queued[job.key] = nil
				if waiting and cache[lang] and cache[lang][job.text] then
					for obj in pairs(waiting) do render(obj) end
				end
			end
			task.wait(0.1)
		end
		if working == mine then working = nil end
	end)
end

local function track(obj)
	if tracked[obj] or not obj.Parent then return end
	local prop
	if obj:IsA("TextBox") then
		prop = "PlaceholderText" -- never touch what the user types
	elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then
		prop = "Text"
	else
		return
	end
	local st = { prop = prop, source = obj[prop], applied = obj[prop] }
	tracked[obj] = st
	obj.Destroying:Connect(function() tracked[obj] = nil end)
	obj:GetPropertyChangedSignal(prop):Connect(function()
		local now = obj[prop]
		if now == st.applied or now == st.source then return end
		st.source = now
		if Library.Language ~= "Original" then
			render(obj)
			work()
		end
	end)
	if Library.Language ~= "Original" then render(obj) work() end
end

for _, root in ipairs({ gui, islandGui }) do
	connect(root.DescendantAdded, function(obj) task.defer(track, obj) end)
	for _, obj in ipairs(root:GetDescendants()) do track(obj) end
end

translateNow = function(text)
	if Library.Language == "Original" then return text end
	return lookup(text, Library.Language) or text
end

function Library:SetLanguage(lang)
	if lang == "zh" then lang = "zh-CN" end
	lang = lang or "Original"
	if lang == Library.Language then return end
	Library.Language = lang
	Library.TranslateStatus = lang == "Original" and "off" or "ready"
	generation = generation + 1
	local mine = generation
	queue, queued, offlineUntil, failures, warned = {}, {}, 0, 0, false
	local objects = {}
	for obj in pairs(tracked) do table.insert(objects, obj) end
	task.spawn(function()
		for i, obj in ipairs(objects) do
			if mine ~= generation or Library.Unloaded then return end
			render(obj)
			if i % 40 == 0 then task.wait() end
		end
		work()
	end)
end

---------------------------------------------------------------- LIBRARY METHODS
function Library:SetTheme(name)
	name = ThemeData[name] and name or Alias[name]
	if not name then return end
	Library.Theme = name
	repaint()
	playSound(1.1, 0.15)
end
function Library:RegisterTheme(name, data)
	local t = {}
	for k, v in pairs(ThemeData.Aurora) do t[k] = v end
	for k, v in pairs(data) do t[k] = v end
	ThemeData[name] = t
	if not table.find(Library.Themes, name) then table.insert(Library.Themes, name) end
end
function Library:SetAccent(color)
	Library.Rainbow = false
	accentOverride = color
	repaint()
end
local rainbowRun = 0
function Library:SetRainbow(state)
	rainbowRun = rainbowRun + 1
	local id = rainbowRun
	Library.Rainbow = state
	if not state then accentOverride = nil repaint() return end
	task.spawn(function()
		while id == rainbowRun and Library.Rainbow and not Library.Unloaded do
			local window = Library.Window
			if Library.Shown and not (window and window.Minimized) then
				accentOverride = Color3.fromHSV(os.clock() * 0.08 % 1, 0.55, 0.95)
				repaint()
			end
			task.wait(profile().rainbow)
		end
	end)
end
function Library:SetScale(n)
	local w = Library.Window
	if not w then return end
	w.UserScale = math.clamp(n, 0.5, 1.5)
	local slider = Library.Options.GurithenScale
	local percent = math.floor(w.UserScale * 100 + 0.5)
	if slider and slider.Value ~= percent and percent >= slider.Min and percent <= slider.Max then slider:SetValue(percent) end
	if not w.Minimized then tween(w.Scale, 0.3, { Scale = w.UserScale }) end
end
function Library:SetParticles(state)
	Library.Effects.Particles = state
	refreshTickers()
end
function Library:SetGlowBorder(state)
	Library.Effects.Border = state
	applyGlass()
end
function Library:SetBackgroundImage(src, transparency)
	local w = Library.Window
	if not w then return end
	w.Background.ImageTransparency = transparency or 0.9
	setImage(w.Background, src)
end
function Library:SetLogo(src) end -- deprecated
function Library:ToggleAcrylic(state)
	Library.Acrylic = state and true or false
	setAcrylic(Library.Acrylic)
end
function Library:ToggleTransparency(state)
	Library.Transparency = state
	applyGlass()
end

function Library:SetWatermark(text)
	if watermark then watermark:Destroy() watermark = nil end
	if not text then return end
	local w = label({
		AnchorPoint = v2(0.5, 0), Position = u2(0.5, 0, 0, islandTopY + 50),
		Size = off(0, 28), AutomaticSize = Enum.AutomaticSize.X, Text = text, TextSize = 12,
		Parent = gui,
	}, true)
	noTranslate(w)
	w.BackgroundTransparency = 0.1
	paint(w, function(o, t) o.BackgroundColor3 = t.Card end)
	corner(w, true) stroke(w, 0.3) pad(w, 14, 0)
	watermark = w
	task.spawn(function()
		while w.Parent and not Library.Unloaded do
			task.wait(1)
			if w.Parent then
				w.Text = text .. "  •  " .. islandState.FPS .. " FPS"
			end
		end
	end)
end

function Library:BuildGurithenSection(tab)
	local s = tab:AddSection("Gurithen")
	s:AddDropdown("GurithenTheme", {
		Title = "Theme", NoTranslate = true, Values = Library.Themes, Default = Library.Theme,
		Callback = function(v) Library:SetTheme(v) end,
	})
	s:AddToggle("GurithenRipple", {
		Title = "Ripple", Default = Library.Effects.Ripple,
		Callback = function(v) Library.Effects.Ripple = v end,
	})
	s:AddToggle("GurithenGlow", {
		Title = "Glow khi chạm", Default = Library.Effects.Glow,
		Callback = function(v) Library.Effects.Glow = v end,
	})
	s:AddToggle("GurithenHover", {
		Title = "Hiệu ứng hover", Default = Library.Effects.Hover,
		Callback = function(v) Library.Effects.Hover = v end,
	})
	s:AddToggle("GurithenSound", {
		Title = "Âm thanh UI", Default = Library.Effects.Sound,
		Callback = function(v) Library.Effects.Sound = v end,
	})
	s:AddToggle("GurithenBorder", {
		Title = "Viền phát sáng", Default = Library.Effects.Border,
		Callback = function(v) Library:SetGlowBorder(v) end,
	})
	s:AddToggle("GurithenParticles", {
		Title = "Hạt nổi", Default = Library.Effects.Particles,
		Callback = function(v) Library:SetParticles(v) end,
	})
	s:AddToggle("GurithenRainbow", {
		Title = "Rainbow", Default = false,
		Callback = function(v) if v or Library.Rainbow then Library:SetRainbow(v) end end,
	})
	s:AddSlider("GurithenScale", {
		Title = "Cỡ UI (%)", Min = 60, Max = 130, Default = 100, Rounding = 0, Step = 5, CommitOnRelease = true,
		Callback = function(v)
			if Library.Window and (v ~= 100 or Library.Window.UserScale) then
				Library:SetScale(v / 100)
			end
		end,
	})
	s:AddDropdown("GurithenGlass", {
		Title = "Liquid Glass", NoTranslate = true, Values = { "Off", "SoftGlass", "Liquid26" }, Default = Library.GlassStyle,
		Callback = function(v) Library:SetGlass(v) end,
	})
	s:AddDropdown("GurithenQuality", {
		Title = "Quality", NoTranslate = true, Values = { "Auto", "High", "Balanced", "Low" }, Default = Library.Quality,
		Callback = function(v) Library:SetQuality(v) end,
	})
	s:AddToggle("GurithenReducedMotion", {
		Title = "Reduced motion", Default = Library.ReducedMotion,
		Callback = function(v) Library:SetReducedMotion(v) end,
	})
	s:AddToggle("GurithenAcrylic", {
		Title = "Acrylic (mờ nền thật)", Default = Library.Acrylic,
		Callback = function(v) if v ~= Library.Acrylic then Library:ToggleAcrylic(v) end end,
	})
	s:AddDropdown("GurithenNotify", {
		Title = "Kiểu thông báo", NoTranslate = true, Values = { "Both", "Island", "Toast", "Off" }, Default = Library.NotifyStyle,
		Callback = function(v) Library.NotifyStyle = v end,
	})
	s:AddDropdown("GurithenLanguage", {
		Title = "Ngôn ngữ", NoTranslate = true, Default = Library.Language,
		Values = { "Original", "vi", "en", "ja", "ko", "zh-CN", "fr", "es", "de", "ru", "id", "th", "pt" },
		Callback = function(v) Library:SetLanguage(v) end,
	})
	s:AddDropdown("IslandMode", {
		Title = "Liquid Island mode", Values = { "Always", "IntroOnly" },
		Default = Library.IslandMode,
		Callback = function(v) Library.IslandMode = v end,
	})
	s:AddDropdown("IslandIntroStyle", {
		Title = "Kiểu intro", NoTranslate = true, Default = Library.IslandIntroStyle,
		Values = { "Cycle", "Random", "Ripple", "Orbit", "Burst", "Scan", "Diamond", "Typewriter", "Drop", "Flip", "Equalizer", "Converge" },
		Callback = function(v) Library.IslandIntroStyle = v end,
	})
	s:AddButton({ Title = "Xem lại intro", Callback = function() Library.Island.PlayIntro() end })
	s:AddInput("GurithenButtonImage", {
		Title = "Ảnh nút", Placeholder = "ID hoặc link", Finished = true,
		Callback = function(v)
			if Library.ToggleButton then Library.ToggleButton:SetImage(v) end
		end,
	})
	s:AddInput("GurithenBackground", {
		Title = "Ảnh nền", Placeholder = "ID hoặc link", Finished = true,
		Callback = function(v) Library:SetBackgroundImage(v) end,
	})
end

function Library:Destroy()
	if Library.Unloaded then return end
	Library.Unloaded = true
	Library.Rainbow = false
	setAcrylic(false)
	refreshTickers()
	for _, fn in ipairs(cleanups) do pcall(fn) end
	cleanups, showQueue = {}, {}
	if env.__GurithenLib == Library then env.__GurithenLib = nil end
	if env.Gurithen == Library then env.Gurithen, env.Fluent = nil, nil end
	if Library.FlushDragLocks then Library.FlushDragLocks() end
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	pcall(function() gui:Destroy() end)
	pcall(function() islandGui:Destroy() end)
end

local function flushDragLocks()
	local stops = {}
	for stop in pairs(activeDrags) do table.insert(stops, stop) end
	for _, stop in ipairs(stops) do stop(true) end
	activeDrags = {}
	for sf, info in pairs(scrollLocks) do sf.ScrollingEnabled = info.was end
	scrollLocks = {}
end
Library.FlushDragLocks = flushDragLocks

-- keeps tickers in step with direct writes such as Library.Effects.Particles = true
task.spawn(function()
	while not Library.Unloaded do
		refreshTickers()
		task.wait(0.5)
	end
end)

if getgenv then
	getgenv().Fluent = Library
	getgenv().Gurithen = Library
end
return Library
