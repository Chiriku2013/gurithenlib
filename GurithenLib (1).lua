--[[
    Gurithen Lib 3.0
    Own UI (header + sidebar + card columns + Liquid Island), Fluent-style API.
]]
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Run = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer
local rgb, u2, v2 = Color3.fromRGB, UDim2.new, Vector2.new
local off, scl = UDim2.fromOffset, UDim2.fromScale

local Library = {
	Version = "3.0.0", Name = "Gurithen Lib", Options = {}, Themes = {}, Theme = "Graphite",
	IslandMode = "Always", IslandNotify = false,
	Unloaded = false, UseAcrylic = false, Acrylic = false, Transparency = false,
	MinimizeKey = Enum.KeyCode.LeftControl, MinimizeKeybind = nil,
	Effects = { Ripple = true, Glow = true, Particles = false, Border = false },
}

---------------------------------------------------------------- THEMES
-- Every theme changes colours, fonts, corner shape, border weight and particle
local ThemeData = {}
local function lum(c) return c.R * 0.3 + c.G * 0.59 + c.B * 0.11 end
-- layers: Bg (window) > Side (darker) > Card > El (input / track / button)
local function complete(t)
	local light = lum(t.Bg) > 0.55
	t.Bg2 = t.Bg2 or t.Bg
	t.Side = t.Side or t.Bg:Lerp(Color3.new(0, 0, 0), light and 0.05 or 0.25)
	t.El = t.El or t.Card:Lerp(light and Color3.new(0, 0, 0) or Color3.new(1, 1, 1), 0.06)
	t.Line = light and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
	return t
end
local F = Enum.Font
local function theme(name, a, b, bg, side, card, el, text, sub, radius, particle, head, body)
	ThemeData[name] = complete({
		Accent = a, Accent2 = b, Bg = bg, Side = side, Card = card, El = el, Text = text, Sub = sub,
		Head = head or F.GothamBold, Body = body or F.GothamMedium, Radius = radius, Border = 1, Particle = particle,
	})
	table.insert(Library.Themes, name)
end
theme("Graphite", rgb(138,160,196), rgb(112,128,158), rgb(20,21,24), rgb(15,16,19), rgb(28,30,34), rgb(39,41,47), rgb(232,234,238), rgb(137,142,152), 12, "•")
theme("Midnight", rgb(122,142,200), rgb(94,108,160),  rgb(15,18,27), rgb(11,13,21), rgb(22,26,38), rgb(32,37,52), rgb(228,232,244), rgb(128,137,162), 12, "•")
theme("SoftGlass",rgb(166,184,196), rgb(132,150,166), rgb(28,32,38), rgb(22,25,31), rgb(38,43,51), rgb(50,56,66), rgb(236,240,244), rgb(150,160,172), 14, "•")
theme("Aurora",   rgb(108,184,162), rgb(130,128,180), rgb(16,20,28), rgb(12,15,22), rgb(23,29,39), rgb(33,41,54), rgb(230,238,244), rgb(132,148,168), 12, "✦")
theme("NeonCity", rgb(188,104,158), rgb(100,160,180), rgb(19,15,27), rgb(14,11,21), rgb(28,22,39), rgb(40,32,54), rgb(240,232,244), rgb(150,134,170), 8,  "|")
theme("Terminal", rgb(108,170,118), rgb(76,128,88),   rgb(10,14,11), rgb(7,10,8),   rgb(15,22,17), rgb(24,34,26), rgb(204,230,208), rgb(112,146,118), 4,  "1", F.Code, F.Code)
theme("Candy",    rgb(196,112,142), rgb(200,148,120), rgb(248,241,244), rgb(240,231,235), rgb(255,252,253), rgb(240,232,236), rgb(68,45,58), rgb(142,112,128), 16, "♥")
theme("BloodMoon",rgb(176,78,86),   rgb(122,52,60),   rgb(20,14,15), rgb(15,10,11), rgb(29,20,22), rgb(42,30,32), rgb(236,224,222), rgb(150,122,122), 8,  "•")
theme("Royal",    rgb(188,164,112), rgb(146,120,84),  rgb(21,18,28), rgb(16,13,22), rgb(30,26,40), rgb(42,37,55), rgb(238,232,218), rgb(152,140,142), 10, "✧")
theme("Frost",    rgb(76,124,188),  rgb(114,164,200), rgb(236,241,247), rgb(226,232,240), rgb(250,252,254), rgb(232,237,244), rgb(28,40,60), rgb(104,120,144), 12, "❄")
theme("Inferno",  rgb(196,122,76),  rgb(168,82,66),   rgb(22,17,14), rgb(17,12,10), rgb(32,24,20), rgb(45,35,30), rgb(240,230,220), rgb(158,134,120), 10, "▲")
theme("Mono",     rgb(214,214,214), rgb(130,130,130), rgb(12,12,12), rgb(7,7,7),    rgb(19,19,19), rgb(30,30,30), rgb(236,236,236), rgb(128,128,128), 6,  "■")

-- Fluent theme names keep working
local Alias = { Gurithen = "Graphite", Cyberpunk = "NeonCity", Matrix = "Terminal", Blood = "BloodMoon", Dark = "Graphite", Darker = "Mono", Light = "Frost", Aqua = "Aurora", Amethyst = "Royal", Rose = "Candy" }

local accentOverride
local function T() return ThemeData[Library.Theme] end
local function A() return accentOverride or T().Accent end
-- text colour that stays readable on the accent
local function onAccent()
	local c = A()
	return (c.R * 0.3 + c.G * 0.59 + c.B * 0.11) > 0.55 and rgb(14, 14, 20) or rgb(255, 255, 255)
end

---------------------------------------------------------------- CORE
local registry, hooks = {}, {}
local connections = {}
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
		for _, fn in ipairs(fns) do fn(obj, T()) end
	end
	for _, hook in ipairs(hooks) do hook() end
end
local function tween(o, time, props, style)
	local t = Tween:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end
-- k scales the theme radius; pass true for a full pill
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
local function stroke(parent, transparency)
	local s = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = transparency or 0.86, Parent = parent })
	paint(s, function(o, t) o.Color = t.Line o.Thickness = t.Border end)
	return s
end
local function gradient(parent, rotation)
	local g = make("UIGradient", { Rotation = rotation or 0, Parent = parent })
	paint(g, function(o, t) o.Color = ColorSequence.new(A(), t.Accent2) end)
	return g
end
local function label(props, heading, dim)
	props.TextSize = props.TextSize or 13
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

local function uiScale()
	local w = Library.Window
	return w and w.Scale and math.max(w.Scale.Scale, 0.05) or 1
end

-- manual CanvasSize (AutomaticCanvasSize is what caused the jump-back on mobile)
local function autoCanvas(scroll, layout, extra)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.None
	scroll.ElasticBehavior = Enum.ElasticBehavior.Never
	local function update()
		local s = uiScale()
		if s < 0.5 then return end
		scroll.CanvasSize = off(0, math.ceil(layout.AbsoluteContentSize.Y / s) + (extra or 0))
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update)
	update()
	return update
end

-- reference counted scroll lock, so two fingers never restore each other early
local locks = {}
local function lockScroll(handle)
	local held = {}
	local p = handle.Parent
	while p do
		if p:IsA("ScrollingFrame") then
			locks[p] = (locks[p] or 0) + 1
			p.ScrollingEnabled = false
			table.insert(held, p)
		end
		p = p.Parent
	end
	return function()
		for _, s in ipairs(held) do
			locks[s] = (locks[s] or 1) - 1
			if locks[s] <= 0 then
				locks[s] = nil
				s.ScrollingEnabled = true
			end
		end
		held = {}
	end
end

local activeDrags = {}
-- One drag system for slider, colour picker, window and toggle button.
-- axis = "x": a finger moving vertically scrolls the page, horizontally drags the control.
local function drag(handle, began, moved, ended, axis)
	local busy = false
	connect(handle.InputBegan, function(input)
		if busy or not isPress(input) then return end
		busy = true
		local touch = input.UserInputType == Enum.UserInputType.Touch
		local start = v2(input.Position.X, input.Position.Y)
		local scroll = handle:FindFirstAncestorWhichIsA("ScrollingFrame")
		local startCanvas = scroll and scroll.CanvasPosition
		local active, done, unlock = false, false, nil
		local conns = {}
		local function activate()
			active = true
			unlock = lockScroll(handle)
			if began then began(input) end
		end
		local function stop(cancelled)
			if done then return end
			done, busy = true, false
			activeDrags[stop] = nil
			for _, c in ipairs(conns) do c:Disconnect() end
			-- a tap without movement still sets the value
			if not active and not cancelled and (not scroll or scroll.CanvasPosition == startCanvas) then activate() end
			if unlock then unlock() end
			if active and ended then ended() end
		end
		activeDrags[stop] = true
		table.insert(conns, UIS.InputChanged:Connect(function(i)
			local mine = (touch and i == input) or (not touch and i.UserInputType == Enum.UserInputType.MouseMovement)
			if not mine then return end
			if not active then
				local d = v2(i.Position.X, i.Position.Y) - start
				if d.Magnitude < 6 then return end
				if math.abs(d.Y) > math.abs(d.X) then stop(true) return end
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
		if not (axis and touch) then activate() end
	end)
end

function Library:SafeCallback(fn, ...)
	if not fn then return end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = pcall(fn, table.unpack(args, 1, args.n))
		if not ok then
			warn("[Gurithen] " .. tostring(err))
			Library:Notify({ Title = "Callback error", Content = tostring(err), Type = "error", Duration = 5 })
		end
	end)
end

---------------------------------------------------------------- IMAGES
local ICONS = "accessibility=10709751939;activity=10709752035;air-vent=10709752131;airplay=10709752254;alarm-check=10709752405;alarm-clock=10709752630;alarm-clock-off=10709752508;alarm-minus=10709752732;alarm-plus=10709752825;album=10709752906;alert-circle=10709752996;alert-octagon=10709753064;alert-triangle=10709753149;align-center=10709753570;align-center-horizontal=10709753272;align-center-vertical=10709753421;align-end-horizontal=10709753692;align-end-vertical=10709753808;align-horizontal-distribute-center=10747779791;align-horizontal-distribute-end=10747784534;align-horizontal-distribute-start=10709754118;align-horizontal-justify-center=10709754204;align-horizontal-justify-end=10709754317;align-horizontal-justify-start=10709754436;align-horizontal-space-around=10709754590;align-horizontal-space-between=10709754749;align-justify=10709759610;align-left=10709759764;align-right=10709759895;align-start-horizontal=10709760051;align-start-vertical=10709760244;align-vertical-distribute-center=10709760351;align-vertical-distribute-end=10709760434;align-vertical-distribute-start=10709760612;align-vertical-justify-center=10709760814;align-vertical-justify-end=10709761003;align-vertical-justify-start=10709761176;align-vertical-space-around=10709761324;align-vertical-space-between=10709761434;anchor=10709761530;angry=10709761629;annoyed=10709761722;aperture=10709761813;apple=10709761889;archive=10709762233;archive-restore=10709762058;armchair=10709762327;arrow-big-down=10747796644;arrow-big-left=10709762574;arrow-big-right=10709762727;arrow-big-up=10709762879;arrow-down=10709767827;arrow-down-circle=10709763034;arrow-down-left=10709767656;arrow-down-right=10709767750;arrow-left=10709768114;arrow-left-circle=10709767936;arrow-left-right=10709768019;arrow-right=10709768347;arrow-right-circle=10709768226;arrow-up=10709768939;arrow-up-circle=10709768432;arrow-up-down=10709768538;arrow-up-left=10709768661;arrow-up-right=10709768787;asterisk=10709769095;at-sign=10709769286;award=10709769406;axe=10709769508;axis-3d=10709769598;baby=10709769732;backpack=10709769841;baggage-claim=10709769935;banana=10709770005;banknote=10709770178;bar-chart=10709773755;bar-chart-2=10709770317;bar-chart-3=10709770431;bar-chart-4=10709770560;bar-chart-horizontal=10709773669;barcode=10747360675;baseline=10709773863;bath=10709773963;battery=10709774640;battery-charging=10709774068;battery-full=10709774206;battery-low=10709774370;battery-medium=10709774513;beaker=10709774756;bed=10709775036;bed-double=10709774864;bed-single=10709774968;beer=10709775167;bell=10709775704;bell-minus=10709775241;bell-off=10709775320;bell-plus=10709775448;bell-ring=10709775560;bike=10709775894;binary=10709776050;bitcoin=10709776126;bluetooth=10709776655;bluetooth-connected=10709776240;bluetooth-off=10709776344;bluetooth-searching=10709776501;bold=10747813908;bomb=10709781460;bone=10709781605;book=10709781824;book-open=10709781717;bookmark=10709782154;bookmark-minus=10709781919;bookmark-plus=10709782044;bot=10709782230;box=10709782497;box-select=10709782342;boxes=10709782582;briefcase=10709782662;brush=10709782758;bug=10709782845;building=10709783051;building-2=10709782939;bus=10709783137;cake=10709783217;calculator=10709783311;calendar=10709789505;calendar-check=10709783474;calendar-check-2=10709783392;calendar-clock=10709783577;calendar-days=10709783673;calendar-heart=10709783835;calendar-minus=10709783959;calendar-off=10709788784;calendar-plus=10709788937;calendar-range=10709789053;calendar-search=10709789200;calendar-x=10709789407;calendar-x-2=10709789329;camera=10709789686;camera-off=10747822677;car=10709789810;carrot=10709789960;cast=10709790097;charge=10709790202;check=10709790644;check-circle=10709790387;check-circle-2=10709790298;check-square=10709790537;chef-hat=10709790757;cherry=10709790875;chevron-down=10709790948;chevron-first=10709791015;chevron-last=10709791130;chevron-left=10709791281;chevron-right=10709791437;chevron-up=10709791523;chevrons-down=10709796864;chevrons-down-up=10709791632;chevrons-left=10709797151;chevrons-left-right=10709797006;chevrons-right=10709797382;chevrons-right-left=10709797274;chevrons-up=10709797622;chevrons-up-down=10709797508;chrome=10709797725;circle=10709798174;circle-dot=10709797837;circle-ellipsis=10709797985;circle-slashed=10709798100;citrus=10709798276;clapperboard=10709798350;clipboard=10709799288;clipboard-check=10709798443;clipboard-copy=10709798574;clipboard-edit=10709798682;clipboard-list=10709798792;clipboard-signature=10709798890;clipboard-type=10709798999;clipboard-x=10709799124;clock=10709805144;clock-1=10709799535;clock-10=10709799718;clock-11=10709799818;clock-12=10709799962;clock-2=10709803876;clock-3=10709803989;clock-4=10709804164;clock-5=10709804291;clock-6=10709804435;clock-7=10709804599;clock-8=10709804784;clock-9=10709804996;cloud=10709806740;cloud-cog=10709805262;cloud-drizzle=10709805371;cloud-fog=10709805477;cloud-hail=10709805596;cloud-lightning=10709805727;cloud-moon=10709805942;cloud-moon-rain=10709805838;cloud-off=10709806060;cloud-rain=10709806277;cloud-rain-wind=10709806166;cloud-snow=10709806374;cloud-sun=10709806631;cloud-sun-rain=10709806475;cloudy=10709806859;clover=10709806995;code=10709810463;code-2=10709807111;codepen=10709810534;codesandbox=10709810676;coffee=10709810814;cog=10709810948;coins=10709811110;columns=10709811261;command=10709811365;compass=10709811445;component=10709811595;concierge-bell=10709811706;connection=10747361219;contact=10709811834;contrast=10709811939;cookie=10709812067;copy=10709812159;copyleft=10709812251;copyright=10709812311;corner-down-left=10709812396;corner-down-right=10709812485;corner-left-down=10709812632;corner-left-up=10709812784;corner-right-down=10709812939;corner-right-up=10709813094;corner-up-left=10709813185;corner-up-right=10709813281;cpu=10709813383;croissant=10709818125;crop=10709818245;cross=10709818399;crosshair=10709818534;crown=10709818626;cup-soda=10709818763;curly-braces=10709818847;currency=10709818931;database=10709818996;delete=10709819059;diamond=10709819149;dice-1=10709819266;dice-2=10709819361;dice-3=10709819508;dice-4=10709819670;dice-5=10709819801;dice-6=10709819896;dices=10723343321;diff=10723343416;disc=10723343537;divide=10723343805;divide-circle=10723343636;divide-square=10723343737;dollar-sign=10723343958;download=10723344270;download-cloud=10723344088;droplet=10723344432;droplets=10734883356;drumstick=10723344737;edit=10734883598;edit-2=10723344885;edit-3=10723345088;egg=10723345518;egg-fried=10723345347;electricity=10723345749;electricity-off=10723345643;equal=10723345990;equal-not=10723345866;eraser=10723346158;euro=10723346372;expand=10723346553;external-link=10723346684;eye=10723346959;eye-off=10723346871;factory=10723347051;fan=10723354359;fast-forward=10723354521;feather=10723354671;figma=10723354801;file=10723374641;file-archive=10723354921;file-audio=10723355148;file-audio-2=10723355026;file-axis-3d=10723355272;file-badge=10723355622;file-badge-2=10723355451;file-bar-chart=10723355887;file-bar-chart-2=10723355746;file-box=10723355989;file-check=10723356210;file-check-2=10723356100;file-clock=10723356329;file-code=10723356507;file-cog=10723356830;file-cog-2=10723356676;file-diff=10723357039;file-digit=10723357151;file-down=10723357322;file-edit=10723357495;file-heart=10723357637;file-image=10723357790;file-input=10723357933;file-json=10723364435;file-json-2=10723364361;file-key=10723364605;file-key-2=10723364515;file-line-chart=10723364725;file-lock=10723364957;file-lock-2=10723364861;file-minus=10723365254;file-minus-2=10723365086;file-output=10723365457;file-pie-chart=10723365598;file-plus=10723365877;file-plus-2=10723365766;file-question=10723365987;file-scan=10723366167;file-search=10723366550;file-search-2=10723366340;file-signature=10723366741;file-spreadsheet=10723366962;file-symlink=10723367098;file-terminal=10723367244;file-text=10723367380;file-type=10723367606;file-type-2=10723367509;file-up=10723367734;file-video=10723373884;file-video-2=10723367834;file-volume=10723374172;file-volume-2=10723374030;file-warning=10723374276;file-x=10723374544;file-x-2=10723374378;files=10723374759;film=10723374981;filter=10723375128;fingerprint=10723375250;flag=10723375890;flag-off=10723375443;flag-triangle-left=10723375608;flag-triangle-right=10723375727;flame=10723376114;flashlight=10723376471;flashlight-off=10723376365;flask-conical=10734883986;flask-round=10723376614;flip-horizontal=10723376884;flip-horizontal-2=10723376745;flip-vertical=10723377138;flip-vertical-2=10723377026;flower=10747830374;flower-2=10723377305;focus=10723377537;folder=10723387563;folder-archive=10723384478;folder-check=10723384605;folder-clock=10723384731;folder-closed=10723384893;folder-cog=10723385213;folder-cog-2=10723385036;folder-down=10723385338;folder-edit=10723385445;folder-heart=10723385545;folder-input=10723385721;folder-key=10723385848;folder-lock=10723386005;folder-minus=10723386127;folder-open=10723386277;folder-output=10723386386;folder-plus=10723386531;folder-search=10723386787;folder-search-2=10723386674;folder-symlink=10723386930;folder-tree=10723387085;folder-up=10723387265;folder-x=10723387448;folders=10723387721;form-input=10723387841;forward=10723388016;frame=10723394389;framer=10723394565;frown=10723394681;fuel=10723394846;function-square=10723395041;gamepad=10723395457;gamepad-2=10723395215;gauge=10723395708;gavel=10723395896;gem=10723396000;ghost=10723396107;gift=10723396402;gift-card=10723396225;git-branch=10723396676;git-branch-plus=10723396542;git-commit=10723396812;git-compare=10723396954;git-fork=10723397049;git-merge=10723397165;git-pull-request=10723397431;git-pull-request-closed=10723397268;git-pull-request-draft=10734884302;glass=10723397788;glass-2=10723397529;glass-water=10723397678;glasses=10723397895;globe=10723404337;globe-2=10723398002;grab=10723404472;graduation-cap=10723404691;grape=10723404822;grid=10723404936;grip-horizontal=10723405089;grip-vertical=10723405236;hammer=10723405360;hand=10723405649;hand-metal=10723405508;hard-drive=10723405749;hard-hat=10723405859;hash=10723405975;haze=10723406078;headphones=10723406165;heart=10723406885;heart-crack=10723406299;heart-handshake=10723406480;heart-off=10723406662;heart-pulse=10723406795;help-circle=10723406988;hexagon=10723407092;highlighter=10723407192;history=10723407335;home=10723407389;hourglass=10723407498;ice-cream=10723414308;image=10723415040;image-minus=10723414487;image-off=10723414677;image-plus=10723414827;import=10723415205;inbox=10723415335;indent=10723415494;indian-rupee=10723415642;infinity=10723415766;info=10723415903;inspect=10723416057;italic=10723416195;japanese-yen=10723416363;joystick=10723416527;key=10723416652;keyboard=10723416765;lamp=10723417513;lamp-ceiling=10723416922;lamp-desk=10723417016;lamp-floor=10723417131;lamp-wall-down=10723417240;lamp-wall-up=10723417356;landmark=10723417608;languages=10723417703;laptop=10723423881;laptop-2=10723417797;lasso=10723424235;lasso-select=10723424058;laugh=10723424372;layers=10723424505;layout=10723425376;layout-dashboard=10723424646;layout-grid=10723424838;layout-list=10723424963;layout-template=10723425187;leaf=10723425539;library=10723425615;life-buoy=10723425685;lightbulb=10723425852;lightbulb-off=10723425762;line-chart=10723426393;link=10723426722;link-2=10723426595;link-2-off=10723426513;list=10723433811;list-checks=10734884548;list-end=10723426886;list-minus=10723426986;list-music=10723427081;list-ordered=10723427199;list-plus=10723427334;list-start=10723427494;list-video=10723427619;list-x=10723433655;loader=10723434070;loader-2=10723433935;locate=10723434557;locate-fixed=10723434236;locate-off=10723434379;lock=10723434711;log-in=10723434830;log-out=10723434906;luggage=10723434993;magnet=10723435069;mail=10734885430;mail-check=10723435182;mail-minus=10723435261;mail-open=10723435342;mail-plus=10723435443;mail-question=10723435515;mail-search=10734884739;mail-warning=10734885015;mail-x=10734885247;mails=10734885614;map=10734886202;map-pin=10734886004;map-pin-off=10734885803;maximize=10734886735;maximize-2=10734886496;medal=10734887072;megaphone=10734887454;megaphone-off=10734887311;meh=10734887603;menu=10734887784;message-circle=10734888000;message-square=10734888228;mic=10734888864;mic-2=10734888430;mic-off=10734888646;microscope=10734889106;microwave=10734895076;milestone=10734895310;minimize=10734895698;minimize-2=10734895530;minus=10734896206;minus-circle=10734895856;minus-square=10734896029;monitor=10734896881;monitor-off=10734896360;monitor-speaker=10734896512;moon=10734897102;more-horizontal=10734897250;more-vertical=10734897387;mountain=10734897956;mountain-snow=10734897665;mouse=10734898592;mouse-pointer=10734898476;mouse-pointer-2=10734898194;mouse-pointer-click=10734898355;move=10734900011;move-3d=10734898756;move-diagonal=10734899164;move-diagonal-2=10734898934;move-horizontal=10734899414;move-vertical=10734899821;music=10734905958;music-2=10734900215;music-3=10734905665;music-4=10734905823;navigation=10734906744;navigation-2=10734906332;navigation-2-off=10734906144;navigation-off=10734906580;network=10734906975;newspaper=10734907168;octagon=10734907361;option=10734907649;outdent=10734907933;package=10734909540;package-2=10734908151;package-check=10734908384;package-minus=10734908626;package-open=10734908793;package-plus=10734909016;package-search=10734909196;package-x=10734909375;paint-bucket=10734909847;paintbrush=10734910187;paintbrush-2=10734910030;palette=10734910430;palmtree=10734910680;paperclip=10734910927;party-popper=10734918735;pause=10734919336;pause-circle=10735024209;pause-octagon=10734919143;pen-tool=10734919503;pencil=10734919691;percent=10734919919;person-standing=10734920149;phone=10734921524;phone-call=10734920305;phone-forwarded=10734920508;phone-incoming=10734920694;phone-missed=10734920845;phone-off=10734921077;phone-outgoing=10734921288;pie-chart=10734921727;piggy-bank=10734921935;pin=10734922324;pin-off=10734922180;pipette=10734922497;pizza=10734922774;plane=10734922971;play=10734923549;play-circle=10734923214;plus=10734924532;plus-circle=10734923868;plus-square=10734924219;podcast=10734929553;pointer=10734929723;pound-sterling=10734929981;power=10734930466;power-off=10734930257;printer=10734930632;puzzle=10734930886;quote=10734931234;radio=10734931596;radio-receiver=10734931402;rectangle-horizontal=10734931777;rectangle-vertical=10734932081;recycle=10734932295;redo=10734932822;redo-2=10734932586;refresh-ccw=10734933056;refresh-cw=10734933222;refrigerator=10734933465;regex=10734933655;repeat=10734933966;repeat-1=10734933826;reply=10734934252;reply-all=10734934132;rewind=10734934347;rocket=10734934585;rocking-chair=10734939942;rotate-3d=10734940107;rotate-ccw=10734940376;rotate-cw=10734940654;rss=10734940825;ruler=10734941018;russian-ruble=10734941199;sailboat=10734941354;save=10734941499;scale=10734941912;scale-3d=10734941739;scaling=10734942072;scan=10734942565;scan-face=10734942198;scan-line=10734942351;scissors=10734942778;screen-share=10734943193;screen-share-off=10734942967;scroll=10734943448;search=10734943674;send=10734943902;separator-horizontal=10734944115;separator-vertical=10734944326;server=10734949856;server-cog=10734944444;server-crash=10734944554;server-off=10734944668;settings=10734950309;settings-2=10734950020;share=10734950813;share-2=10734950553;sheet=10734951038;shield=10734951847;shield-alert=10734951173;shield-check=10734951367;shield-close=10734951535;shield-off=10734951684;shirt=10734952036;shopping-bag=10734952273;shopping-cart=10734952479;shovel=10734952773;shower-head=10734952942;shrink=10734953073;shrub=10734953241;shuffle=10734953451;sidebar=10734954301;sidebar-close=10734953715;sidebar-open=10734954000;sigma=10734954538;signal=10734961133;signal-high=10734954807;signal-low=10734955080;signal-medium=10734955336;signal-zero=10734960878;siren=10734961284;skip-back=10734961526;skip-forward=10734961809;skull=10734962068;slack=10734962339;slash=10734962600;slice=10734963024;sliders=10734963400;sliders-horizontal=10734963191;smartphone=10734963940;smartphone-charging=10734963671;smile=10734964441;smile-plus=10734964188;snowflake=10734964600;sofa=10734964852;sort-asc=10734965115;sort-desc=10734965287;speaker=10734965419;sprout=10734965572;square=10734965702;star=10734966248;star-half=10734965897;star-off=10734966097;stethoscope=10734966384;sticker=10734972234;sticky-note=10734972463;stop-circle=10734972621;stretch-horizontal=10734972862;stretch-vertical=10734973130;strikethrough=10734973290;subscript=10734973457;sun=10734974297;sun-dim=10734973645;sun-medium=10734973778;sun-moon=10734973999;sun-snow=10734974130;sunrise=10734974522;sunset=10734974689;superscript=10734974850;swiss-franc=10734975024;switch-camera=10734975214;sword=10734975486;swords=10734975692;syringe=10734975932;table=10734976230;table-2=10734976097;tablet=10734976394;tag=10734976528;tags=10734976739;target=10734977012;tent=10734981750;terminal=10734982144;terminal-square=10734981995;text-cursor=10734982395;text-cursor-input=10734982297;thermometer=10734983134;thermometer-snowflake=10734982571;thermometer-sun=10734982771;thumbs-down=10734983359;thumbs-up=10734983629;ticket=10734983868;timer=10734984606;timer-off=10734984138;timer-reset=10734984355;toggle-left=10734984834;toggle-right=10734985040;tornado=10734985247;toy-brick=10747361919;train=10747362105;trash=10747362393;trash-2=10747362241;tree-deciduous=10747362534;tree-pine=10747362748;trees=10747363016;trending-down=10747363205;trending-up=10747363465;triangle=10747363621;trophy=10747363809;truck=10747364031;tv=10747364593;tv-2=10747364302;type=10747364761;umbrella=10747364971;underline=10747365191;undo=10747365484;undo-2=10747365359;unlink=10747365771;unlink-2=10747397871;unlock=10747366027;upload=10747366434;upload-cloud=10747366266;usb=10747366606;user=10747373176;user-check=10747371901;user-cog=10747372167;user-minus=10747372346;user-plus=10747372702;user-x=10747372992;users=10747373426;utensils=10747373821;utensils-crossed=10747373629;venetian-mask=10747374003;verified=10747374131;vibrate=10747374489;vibrate-off=10747374269;video=10747374938;video-off=10747374721;view=10747375132;voicemail=10747375281;volume=10747376008;volume-1=10747375450;volume-2=10747375679;volume-x=10747375880;wallet=10747376205;wand=10747376565;wand-2=10747376349;watch=10747376722;waves=10747376931;webcam=10747381992;wifi=10747382504;wifi-off=10747382268;wind=10747382750;wrap-text=10747383065;wrench=10747383470;x=10747384394;x-circle=10747383819;x-octagon=10747384037;x-square=10747384217;zoom-in=10747384552;zoom-out=10747384679;"
local icons = {}
for name, id in ICONS:gmatch("([%w%-]+)=(%d+);") do icons[name] = "rbxassetid://" .. id end
function Library:GetIcon(name) return icons[name] end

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

---------------------------------------------------------------- ROOT GUI
local gui = make("ScreenGui", { Name = "Gurithen", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100, IgnoreGuiInset = true })
if not (gethui and pcall(function() gui.Parent = gethui() end)) then
	if not pcall(function() gui.Parent = game:GetService("CoreGui") end) then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end
Library.GUI = gui

local function ripple(button, input)
	if not Library.Effects.Ripple then return end
	button.ClipsDescendants = true
	local dot = make("Frame", {
		AnchorPoint = v2(0.5, 0.5), BackgroundColor3 = onAccent(), BackgroundTransparency = 0.65, ZIndex = 5,
		Position = off(input.Position.X - button.AbsolutePosition.X, input.Position.Y - button.AbsolutePosition.Y), Parent = button,
	})
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
	local d = button.AbsoluteSize.X * 2
	tween(dot, 0.5, { Size = off(d, d), BackgroundTransparency = 1 })
	task.delay(0.55, dot.Destroy, dot)
end

-- accent button with press bounce and glowing edge
local function chip(parent, text, size, filled)
	local b = make("TextButton", { Size = size, Text = text, TextSize = 13, Parent = parent })
	corner(b, 0.6)
	local s = stroke(b, 0.88)
	local sc = make("UIScale", { Parent = b })
	connect(b.MouseEnter, function() tween(sc, 0.2, { Scale = 1.015 }) end)
	connect(b.MouseLeave, function() tween(sc, 0.25, { Scale = 1 }) end)
	paint(b, function(o, t)
		o.Font = t.Head
		o.BackgroundColor3 = filled and A() or t.El
		o.TextColor3 = filled and onAccent() or t.Text
	end)
	connect(b.InputBegan, function(i)
		if not isPress(i) then return end
		ripple(b, i)
		tween(sc, 0.12, { Scale = 0.97 })
		if Library.Effects.Glow then
			s.Transparency = 0.5
			tween(s, 0.6, { Transparency = 0.88 })
		end
	end)
	connect(b.InputEnded, function(i)
		if isPress(i) then tween(sc, 0.3, { Scale = 1 }) end
	end)
	return b
end

---------------------------------------------------------------- LIQUID ISLAND
local function topInset()
	local y = GuiService:GetGuiInset().Y
	if y <= 0 then
		pcall(function() y = GuiService.TopbarInset.Height end)
	end
	return y > 0 and y or 36
end
local function islandMetrics()
	local inset = topInset()
	local h = math.clamp(inset - 6, 30, 36)
	return math.max(3, math.floor((inset - h) / 2)), h
end
local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or v2(1280, 720)
end

local Island
local function createIsland(cfg)
	local screen = make("ScreenGui", { Name = "GurithenIsland", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	screen.Parent = gui.Parent
	local y, h = islandMetrics()
	local pill = make("TextButton", { AnchorPoint = v2(0.5, 0), Position = u2(0.5, 0, 0, y), Size = off(h * 2, h), Text = "", BackgroundColor3 = rgb(8, 8, 10), BackgroundTransparency = 0.1, ClipsDescendants = true, ZIndex = 100, Parent = screen })
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = pill })
	local ring = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.82, Parent = pill })
	local dot = make("Frame", { AnchorPoint = v2(0, 0.5), Position = u2(0, 13, 0.5, 0), Size = off(7, 7), ZIndex = 101, Parent = pill })
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
	paint(dot, function(o) o.BackgroundColor3 = A() end)
	local text = make("TextLabel", { Position = off(28, 0), Size = u2(1, -40, 1, 0), Text = "", Font = F.GothamMedium, TextSize = 12, TextColor3 = rgb(240, 242, 245), RichText = true, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 101, Parent = pill })

	local self = { Gui = screen, Pill = pill, State = "intro" }
	local token, fps, ping, flashing, near, current = 0, 60, 0, 0, false, nil

	local function widthFor(str, size)
		local plain = str:gsub("<[^>]->", "")
		return TextService:GetTextSize(plain, size or 12, F.GothamMedium, v2(1000, 100)).X + 46
	end
	local function miniText()
		local name = cfg.IslandName and (cfg.IslandName .. "  ·  ") or ""
		return name .. fps .. " FPS  ·  " .. ping .. " ms"
	end
	local function morph(width, height)
		tween(pill, 0.55, { Size = off(math.min(width, viewport().X - 24), height) })
	end
	local function ringTarget()
		if os.clock() < flashing then return 0.4 end
		return near and 0.55 or 0.82
	end
	function self:Refresh()
		tween(ring, 0.25, { Transparency = ringTarget() })
	end
	function self:Flash()
		flashing = os.clock() + 1.2
		self:Refresh()
		task.delay(1.25, function() if screen.Parent then self:Refresh() end end)
	end
	function self:SetNear(state)
		if state ~= near then near = state self:Refresh() end
	end
	function self:Bottom() return pill.AbsolutePosition.Y + pill.AbsoluteSize.Y end

	function self:Rest()
		token = token + 1
		local id = token
		local _, height = islandMetrics()
		current = nil
		text.TextWrapped = false
		text.TextXAlignment = Enum.TextXAlignment.Left
		if Library.IslandMode == "Always" then
			self.State = "mini"
			pill.Visible = true
			text.Text = miniText()
			morph(math.max(widthFor(text.Text) + 6, 120), height)
		else
			self.State = "hidden"
			text.Text = ""
			morph(height, height)
			task.delay(0.6, function() if id == token then pill.Visible = false end end)
		end
	end

	function self:Show(str, height, duration, state)
		token = token + 1
		local id = token
		local _, base = islandMetrics()
		self.State = state
		pill.Visible = true
		text.TextWrapped = height ~= nil
		text.TextXAlignment = Enum.TextXAlignment.Left
		text.Text = str
		text.TextTransparency = 1
		local width = height and 320 or widthFor(str) + 8
		morph(math.max(width, 150), height or base)
		tween(text, 0.45, { TextTransparency = 0 })
		task.delay(duration, function()
			if id == token and screen.Parent then self:Rest() end
		end)
		return id
	end

	function self:Notify(c)
		if current then current.Closed = true end
		local str = "<b>" .. tostring(c.Title or "Gurithen") .. "</b>"
		if c.Content and c.Content ~= "" then str = str .. "\n" .. tostring(c.Content) end
		local n = { Root = pill, Closed = false }
		local id = self:Show(str, 52, c.Duration or 4, "notify")
		current = n
		function n:Close()
			if self.Closed then return end
			self.Closed = true
			if id == token then Island:Rest() end
		end
		self:Flash()
		return n
	end

	connect(pill.MouseButton1Click, function()
		if self.State == "notify" then
			if current then current:Close() end
		elseif Library.Window then
			Library.Window:Minimize()
		end
	end)

	local lastY, lastH = y, h
	local function reposition()
		local ny, nh = islandMetrics()
		if ny == lastY and nh == lastH then return end
		lastY, lastH = ny, nh
		pill.Position = u2(0.5, 0, 0, ny)
		if self.State ~= "notify" then pill.Size = off(pill.Size.X.Offset, nh) end
	end
	pcall(function() connect(GuiService:GetPropertyChangedSignal("TopbarInset"), reposition) end)

	local frames, last = 0, os.clock()
	connect(Run.RenderStepped, function()
		frames = frames + 1
		local now = os.clock()
		if now - last < 0.5 then return end
		fps = math.floor(frames / (now - last) + 0.5)
		frames, last = 0, now
		local ok, value = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		if ok then ping = math.floor(value + 0.5) end
		if self.State == "mini" then
			text.Text = miniText()
			local want = math.max(widthFor(text.Text) + 6, 120)
			if math.abs(pill.Size.X.Offset - want) > 14 then morph(want, pill.Size.Y.Offset) end
		end
		reposition()
	end)

	-- intro: small pill, then liquid expand
	task.delay(0.35, function()
		if screen.Parent and self.State == "intro" then
			self:Show("Welcome, " .. LocalPlayer.DisplayName, nil, 3, "intro")
		end
	end)
	return self
end

function Library:SetIslandMode(mode)
	Library.IslandMode = (mode == "IntroOnly") and "IntroOnly" or "Always"
	if Island and Island.State ~= "intro" and Island.State ~= "notify" then Island:Rest() end
end

---------------------------------------------------------------- NOTIFICATIONS
local toasts = make("Frame", { AnchorPoint = v2(1, 0), Position = u2(1, -12, 0, topInset() + 8), Size = u2(0, 270, 1, -(topInset() + 20)), BackgroundTransparency = 1, ZIndex = 20, Parent = gui })
list(toasts, 10)
local typeColor = { success = rgb(50, 220, 120), error = rgb(245, 65, 80), warning = rgb(255, 185, 40), info = rgb(60, 165, 255) }
function Library:Notify(cfg)
	if Island then
		local inIsland = cfg.Island
		if inIsland == nil then inIsland = Library.IslandNotify end
		if inIsland then return Island:Notify(cfg) end
		Island:Flash()
	end
	local holder = make("Frame", { Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = toasts })
	local card = make("Frame", { Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = u2(1, 40, 0, 0), Parent = holder })
	paint(card, function(o, t) o.BackgroundColor3 = t.Card end)
	corner(card) stroke(card, 0.84) pad(card, 14, 10) list(card, 3)
	local title = label({ Size = u2(1, -20, 0, 18), Text = cfg.Title or "Gurithen", TextSize = 14, RichText = true, LayoutOrder = 1, Parent = card }, true)
	if typeColor[cfg.Type] then
		paint(title, function(o) o.TextColor3 = typeColor[cfg.Type] end)
	end
	for i, text in ipairs({ cfg.Content or "", cfg.SubContent or "" }) do
		if text ~= "" then
			label({ Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text, TextWrapped = true, RichText = true, LayoutOrder = 1 + i, Parent = card }, false, i == 2)
		end
	end
	if cfg.Image then
		local img = make("ImageLabel", { Size = off(48, 48), LayoutOrder = 4, Parent = card })
		corner(img, 0.5)
		setImage(img, cfg.Image)
	end
	local bar = make("Frame", { Size = u2(1, 0, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = 5, Parent = card })
	gradient(bar)
	local n = { Root = card, Closed = false }
	function n:Close()
		if self.Closed then return end
		self.Closed = true
		tween(card, 0.3, { Position = u2(1, 40, 0, 0) })
		task.delay(0.32, holder.Destroy, holder)
	end
	local close = make("TextButton", { Size = u2(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", Parent = holder })
	connect(close.MouseButton1Click, function() n:Close() end)
	tween(card, 0.45, { Position = u2(0, 0, 0, 0) })
	if cfg.Duration then
		tween(bar, cfg.Duration, { Size = u2(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
		task.delay(cfg.Duration, function() n:Close() end)
	end
	return n
end

---------------------------------------------------------------- ELEMENTS
local Elements = {}
Elements.__index = Elements
Library.Elements = Elements

local function register(idx, obj)
	if idx then Library.Options[idx] = obj end
end

-- a row is: title + description, optional right side control, optional area below
local function row(self, cfg, rightWidth, idx)
	local card = self:_card()
	local frame = make("Frame", { Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = card.Body })
	card.Count = card.Count + 1
	frame.LayoutOrder = card.Count
	list(frame, 6)
	local top = make("Frame", { Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = frame })
	local texts = make("Frame", { Size = u2(1, -(rightWidth or 0), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = top })
	list(texts, 2)
	local title = label({ Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, RichText = true, Text = cfg.Title or "", LayoutOrder = 1, Parent = texts })
	local desc = label({ Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 11, Text = "", LayoutOrder = 2, Parent = texts }, false, true)
	local right = make("Frame", { AnchorPoint = v2(1, 0), Position = u2(1, 0, 0, 0), Size = off(rightWidth or 0, (rightWidth or 0) > 0 and 24 or 0), BackgroundTransparency = 1, Parent = top })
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
	local b = chip(e.Frame, cfg.Title or "Button", u2(1, 0, 0, 32), true)
	b.LayoutOrder = 2
	connect(b.MouseButton1Click, function() Library:SafeCallback(cfg.Callback) end)
	-- title lives on the button itself
	local titleLabel
	for _, d in ipairs(e.Frame:GetDescendants()) do
		if d:IsA("TextLabel") then titleLabel = d break end
	end
	titleLabel.Visible = false
	titleLabel.Text = cfg.Title or "Button"
	function e:SetTitle(t) b.Text = t titleLabel.Text = t end
	return e
end

function Elements:AddToggle(idx, cfg)
	local e = row(self, cfg, 52, idx)
	local track = make("TextButton", { Size = off(46, 24), Position = off(6, 0), Text = "", Parent = e.Right })
	corner(track, true) stroke(track, 0.86)
	local hoverScale = make("UIScale", { Parent = track })
	connect(track.MouseEnter, function() tween(hoverScale, 0.2, { Scale = 1.04 }) end)
	connect(track.MouseLeave, function() tween(hoverScale, 0.2, { Scale = 1 }) end)
	connect(track.InputBegan, function(i) if isPress(i) then tween(hoverScale, 0.12, { Scale = 0.95 }) end end)
	connect(track.InputEnded, function(i) if isPress(i) then tween(hoverScale, 0.25, { Scale = 1 }) end end)
	local knob = make("Frame", { AnchorPoint = v2(0, 0.5), Size = off(16, 16), Position = u2(0, 4, 0.5, 0), Parent = track })
	corner(knob, true)
	local obj = extend({ Type = "Toggle", Value = false }, e)
	local function look(time)
		local on = obj.Value
		tween(track, time, { BackgroundColor3 = on and A() or T().El })
		tween(knob, time, { Position = u2(0, on and 26 or 4, 0.5, 0), BackgroundColor3 = on and onAccent() or T().Sub })
	end
	paint(track, function() look(0) end)
	function obj:SetValue(v)
		self.Value = not not v
		look(0.3)
		fire(cfg, self, self.Value)
	end
	changedEvent(obj)
	connect(track.MouseButton1Click, function() obj:SetValue(not obj.Value) end)
	register(idx, obj)
	obj:SetValue(cfg.Default)
	return obj
end

function Elements:AddSlider(idx, cfg)
	local e = row(self, cfg, 56, idx)
	local number = label({ Size = scl(1, 1), TextXAlignment = Enum.TextXAlignment.Right, Text = "", Parent = e.Right }, true)
	-- tall invisible hit area so fingers never miss
	local hit = make("TextButton", { Size = u2(1, 0, 0, 26), BackgroundTransparency = 1, Text = "", LayoutOrder = 2, Parent = e.Frame })
	local rail = make("Frame", { AnchorPoint = v2(0, 0.5), Position = u2(0, 8, 0.5, 0), Size = u2(1, -16, 0, 8), Parent = hit })
	paint(rail, function(o, t) o.BackgroundColor3 = t.El end)
	corner(rail, true)
	local fill = make("Frame", { Size = scl(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = rail })
	corner(fill, true) gradient(fill)
	local knob = make("Frame", { AnchorPoint = v2(0.5, 0.5), Position = scl(0, 0.5), Size = off(18, 18), ZIndex = 2, Parent = rail })
	paint(knob, function(o, t) o.BackgroundColor3 = t.Text end)
	corner(knob, true) stroke(knob, 0.7)

	local min, max, rounding = cfg.Min or 0, cfg.Max or 100, cfg.Rounding or 0
	local obj = extend({ Type = "Slider", Min = min, Max = max, Rounding = rounding, Value = nil }, e)
	local dragging = false
	local function snap(v)
		local m = 10 ^ rounding
		return math.clamp(math.floor(v * m + 0.5) / m, min, max)
	end
	local function show(alpha, time)
		if time == 0 then
			fill.Size, knob.Position = scl(alpha, 1), scl(alpha, 0.5)
		else
			tween(fill, time, { Size = scl(alpha, 1) })
			tween(knob, time, { Position = scl(alpha, 0.5) })
		end
	end
	local function set(v)
		v = snap(v)
		if v == obj.Value then return end
		obj.Value = v
		number.Text = tostring(v)
		fire(cfg, obj, v)
	end
	function obj:SetValue(v)
		set(tonumber(v) or self.Value or min)
		if not dragging then show((self.Value - min) / math.max(max - min, 1e-9), 0.2) end
	end
	-- the knob follows the finger continuously, only the value is rounded
	local function follow(i)
		local alpha = math.clamp((i.Position.X - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
		show(alpha, 0)
		set(min + (max - min) * alpha)
	end
	drag(hit, function(i)
		dragging = true
		tween(knob, 0.2, { Size = off(22, 22) })
		follow(i)
	end, follow, function()
		dragging = false
		tween(knob, 0.2, { Size = off(18, 18) })
		obj:SetValue(obj.Value)
	end, "x")
	changedEvent(obj)
	register(idx, obj)
	obj:SetValue(cfg.Default or min)
	return obj
end

function Elements:AddDropdown(idx, cfg)
	local e = row(self, cfg, 0, idx)
	local head = chip(e.Frame, "--", u2(1, 0, 0, 30), false)
	head.LayoutOrder = 2
	head.TextTruncate = Enum.TextTruncate.AtEnd
	make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 28), Parent = head })
	local arrow = make("ImageLabel", { AnchorPoint = v2(0.5, 0.5), Position = u2(1, 16, 0.5, 0), Size = off(14, 14), Image = icons["chevron-down"], Parent = head })
	paint(arrow, function(o, t) o.ImageColor3 = t.Sub end)
	local panel = make("ScrollingFrame", {
		Size = u2(1, 0, 0, 0), BackgroundTransparency = 1, Visible = false, LayoutOrder = 3, ScrollBarThickness = 3,
		CanvasSize = scl(0, 0), ScrollingDirection = Enum.ScrollingDirection.Y, Parent = e.Frame,
	})
	autoCanvas(panel, list(panel, 4))
	local obj = extend({ Type = "Dropdown", Multi = cfg.Multi or false, Values = cfg.Values or {}, Value = nil, Opened = false }, e)
	if obj.Multi then obj.Value = {} end
	local buttons = {}
	local function selected(v)
		if obj.Multi then return obj.Value[v] == true end
		return obj.Value == v
	end
	local function display()
		local names = {}
		for _, v in ipairs(obj.Values) do
			if selected(v) then table.insert(names, tostring(v)) end
		end
		head.Text = #names > 0 and table.concat(names, ", ") or "--"
		tween(arrow, 0.25, { Rotation = obj.Opened and 180 or 0 })
		for v, b in pairs(buttons) do
			b.BackgroundColor3 = selected(v) and A() or T().El
			b.TextColor3 = selected(v) and onAccent() or T().Text
		end
	end
	local function height()
		return math.min(#obj.Values * 32, 160)
	end
	function obj:Open()
		self.Opened = true
		panel.Visible = true
		tween(panel, 0.25, { Size = u2(1, 0, 0, height()) })
		display()
	end
	function obj:Close()
		self.Opened = false
		tween(panel, 0.2, { Size = u2(1, 0, 0, 0) })
		task.delay(0.2, function() if not obj.Opened then panel.Visible = false end end)
		display()
	end
	function obj:BuildDropdownList()
		for _, b in pairs(buttons) do b:Destroy() end
		buttons = {}
		for i, v in ipairs(self.Values) do
			local b = chip(panel, tostring(v), u2(1, -6, 0, 28), false)
			b.LayoutOrder = i
			buttons[v] = b
			paint(b, function() display() end)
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
		if self.Opened then panel.Size = u2(1, 0, 0, height()) end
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
	local e = row(self, cfg, 52, idx)
	local swatch = make("TextButton", { Size = off(46, 24), Position = off(6, 0), Text = "", Parent = e.Right })
	corner(swatch, 0.5) stroke(swatch, 0.3)
	local panel = make("Frame", { Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = 2, Parent = e.Frame })
	list(panel, 8)
	local start = cfg.Default or Color3.new(1, 1, 1)
	local h, s, v = Color3.toHSV(start)
	local obj = extend({ Type = "Colorpicker", Value = start, Transparency = cfg.Transparency or 0 }, e)

	local square = make("TextButton", { Size = u2(1, 0, 0, 100), Text = "", LayoutOrder = 1, Parent = panel })
	corner(square, 0.4)
	local white = make("Frame", { Size = scl(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = square }, {
		make("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
	})
	corner(white, 0.4)
	local black = make("Frame", { Size = scl(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = square }, {
		make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
	})
	corner(black, 0.4)
	local cursor = make("Frame", { AnchorPoint = v2(0.5, 0.5), Size = off(12, 12), BackgroundTransparency = 1, ZIndex = 3, Parent = square }, {
		make("UICorner", { CornerRadius = UDim.new(1, 0) }),
		make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }),
	})
	local function bar(order)
		local b = make("TextButton", { Size = u2(1, 0, 0, 18), Text = "", BackgroundColor3 = Color3.new(1, 1, 1), LayoutOrder = order, Parent = panel })
		corner(b, true)
		local mark = make("Frame", { AnchorPoint = v2(0.5, 0.5), Size = off(6, 22), BackgroundColor3 = Color3.new(1, 1, 1), Parent = b })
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
	local hex = make("TextBox", { Size = u2(1, 0, 0, 28), Text = "", ClearTextOnFocus = false, TextSize = 13, LayoutOrder = 4, Parent = panel })
	corner(hex, 0.5) stroke(hex, 0.7)
	paint(hex, function(o, t) o.BackgroundColor3 = t.El o.TextColor3 = t.Text o.Font = t.Body end)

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
	local b = chip(e.Right, "", off(100, 26), false)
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
	local e = row(self, cfg, 0, idx)
	local box = make("TextBox", {
		Size = u2(1, 0, 0, 30), Text = "", PlaceholderText = cfg.Placeholder or "", ClearTextOnFocus = false,
		TextSize = 13, ClipsDescendants = true, LayoutOrder = 2, Parent = e.Frame,
	})
	corner(box, 0.5)
	local s = stroke(box, 0.86)
	paint(box, function(o, t) o.BackgroundColor3 = t.El o.TextColor3 = t.Text o.PlaceholderColor3 = t.Sub o.Font = t.Body end)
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
	connect(box.Focused, function() tween(s, 0.2, { Transparency = 0.6 }) end)
	connect(box.FocusLost, function(enter)
		tween(s, 0.2, { Transparency = 0.86 })
		if cfg.Finished and enter then obj:SetValue(box.Text) end
	end)
	if not cfg.Finished then
		connect(box:GetPropertyChangedSignal("Text"), function() obj:SetValue(box.Text) end)
	end
	changedEvent(obj)
	register(idx, obj)
	return obj
end

---------------------------------------------------------------- EXTRA ELEMENTS
function Elements:AddDivider(text)
	local e = row(self, { Title = "" })
	local f = make("Frame", { Size = u2(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = 2, Parent = e.Frame })
	local line = make("Frame", { Position = scl(0, 0.5), Size = u2(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), Parent = f })
	gradient(line)
	if text then
		local l = label({ AnchorPoint = v2(0.5, 0.5), Position = scl(0.5, 0.5), Size = off(0, 16), AutomaticSize = Enum.AutomaticSize.X, Text = "  " .. text .. "  ", TextSize = 11, Parent = f }, true)
		l.BackgroundTransparency = 0
		paint(l, function(o, t) o.BackgroundColor3 = t.Card end)
	end
	return e
end

function Elements:AddImage(cfg)
	local e = row(self, { Title = cfg.Title or "" })
	local img = make("ImageLabel", { Size = u2(1, 0, 0, cfg.Height or 130), ScaleType = cfg.ScaleType or Enum.ScaleType.Crop, LayoutOrder = 2, Parent = e.Frame })
	corner(img, 0.6) stroke(img, 0.5)
	setImage(img, cfg.Image)
	function e:SetImage(src) setImage(img, src) end
	return e
end

function Elements:AddProgressBar(idx, cfg)
	local e = row(self, cfg, 48, idx)
	local pct = label({ Size = scl(1, 1), TextXAlignment = Enum.TextXAlignment.Right, Text = "", Parent = e.Right }, true)
	local rail = make("Frame", { Size = u2(1, 0, 0, 10), LayoutOrder = 2, Parent = e.Frame })
	paint(rail, function(o, t) o.BackgroundColor3 = t.El end)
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
	local minus = chip(e.Right, "-", off(28, 26), true)
	local number = label({ Position = off(30, 0), Size = off(48, 26), TextXAlignment = Enum.TextXAlignment.Center, Text = "", Parent = e.Right }, true)
	local plus = chip(e.Right, "+", off(28, 26), true)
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

function Elements:AddSegmented(idx, cfg)
	local e = row(self, cfg, 0, idx)
	local holder = make("Frame", { Size = u2(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 2, Parent = e.Frame })
	list(holder, 4, true)
	local obj = extend({ Type = "Dropdown", Multi = false, Values = cfg.Values, Value = nil }, e)
	local chips, n = {}, #cfg.Values
	local function look()
		for name, b in pairs(chips) do
			b.BackgroundColor3 = obj.Value == name and A() or T().El
			b.TextColor3 = obj.Value == name and onAccent() or T().Text
		end
	end
	function obj:SetValue(v)
		if not table.find(self.Values, v) then return end
		self.Value = v
		look()
		fire(cfg, self, v)
	end
	changedEvent(obj)
	for i, name in ipairs(cfg.Values) do
		local b = chip(holder, tostring(name), u2(1 / n, -math.ceil(4 * (n - 1) / n), 1, 0), false)
		b.LayoutOrder = i
		chips[name] = b
		paint(b, look)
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
	local d = self:AddDropdown(idx, { Title = cfg.Title or "Player", Description = cfg.Description, Values = names(), Multi = cfg.Multi, AllowNull = true, Callback = cfg.Callback })
	local function refresh() task.defer(function() d:SetValues(names()) end) end
	connect(Players.PlayerAdded, refresh)
	connect(Players.PlayerRemoving, refresh)
	return d
end

function Elements:AddConfirmButton(cfg)
	local idle, armed = cfg.Text or cfg.Title or "Run", 0
	local e
	e = self:AddButton({ Title = idle, Description = cfg.Description, Callback = function()
		if os.clock() < armed then
			armed = 0
			e:SetTitle(idle)
			Library:SafeCallback(cfg.Callback)
		else
			armed = os.clock() + 3
			e:SetTitle("Bấm lần nữa để xác nhận")
			task.delay(3.1, function() if os.clock() >= armed then e:SetTitle(idle) end end)
		end
	end })
	return e
end

function Elements:AddCopyButton(cfg)
	return self:AddButton({ Title = cfg.Title or "Copy", Description = cfg.Description, Callback = function()
		if setclipboard then
			setclipboard(tostring(cfg.Value or ""))
			Library:Notify({ Title = "Copied", Type = "success", Duration = 2 })
		end
	end })
end

---------------------------------------------------------------- TOGGLE BUTTON
local function createToggle(cfg)
	local size = cfg.Size or 64
	local b = make("TextButton", { AnchorPoint = v2(0.5, 0.5), Position = cfg.Position or u2(0, 56, 0.28, 0), Size = off(size, size), Text = "", ZIndex = 15, Parent = gui })
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = b })
	paint(b, function(o, t) o.BackgroundColor3 = t.Card end)
	local ring = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 0.82, Color = Color3.new(1, 1, 1), Parent = b })
	local sc = make("UIScale", { Scale = 0, Parent = b })
	local img = make("ImageLabel", { Size = u2(1, -6, 1, -6), Position = off(3, 3), ScaleType = Enum.ScaleType.Crop, Visible = false, Parent = b })
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = img })
	local text = label({ Size = u2(1, -10, 1, -10), Position = off(5, 5), Text = cfg.Text or "Gurithen", TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center, Parent = b }, true)
	make("UITextSizeConstraint", { MaxTextSize = math.floor(size / 5), Parent = text })
	local api = { Frame = b, Button = b }
	function api:SetText(t) text.Text = t end
	function api:SetVisible(state) b.Visible = state end
	function api:SetImage(src)
		if not src or src == "" then img.Visible, text.Visible = false, true return end
		setImage(img, src, function(id)
			img.Visible, text.Visible = id ~= "", id == ""
		end)
	end
	local origin, startPos, moved
	drag(b, function(i)
		startPos, origin, moved = i.Position, b.AbsolutePosition + b.AbsoluteSize / 2 - gui.AbsolutePosition, false
		tween(sc, 0.12, { Scale = 0.8 })
		if Library.Effects.Glow then
			local wave = make("Frame", { AnchorPoint = v2(0.5, 0.5), Position = b.Position, Size = off(size, size), BackgroundTransparency = 1, ZIndex = 14, Parent = gui })
			make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = wave })
			local ws = make("UIStroke", { Color = A(), Thickness = 1, Transparency = 0.4, Parent = wave })
			tween(wave, 0.55, { Size = off(size * 2, size * 2) })
			tween(ws, 0.55, { Transparency = 1 })
			task.delay(0.6, wave.Destroy, wave)
		end
	end, function(i)
		local d = i.Position - startPos
		if d.Magnitude > 8 then moved = true end
		if moved then
			local screen = gui.AbsoluteSize
			b.Position = off(math.clamp(origin.X + d.X, size / 2, screen.X - size / 2), math.clamp(origin.Y + d.Y, size / 2, screen.Y - size / 2))
		end
	end, function()
		tween(sc, 0.35, { Scale = 1 })
		if not moved and Library.Window then Library.Window:Minimize() end
	end)
	if cfg.Image then api:SetImage(cfg.Image) end
	tween(sc, 0.5, { Scale = 1 })
	return api
end
function Library:SetToggleButton(cfg)
	if Library.ToggleButton then Library.ToggleButton.Frame:Destroy() end
	Library.ToggleButton = createToggle(cfg or {})
	return Library.ToggleButton
end

---------------------------------------------------------------- WINDOW
local SIDE_OPEN, SIDE_MINI, HEADER = 142, 46, 50

function Library:CreateWindow(cfg)
	if Library.Window then warn("[Gurithen] only one window") return end
	local wanted = cfg.Theme or "Graphite"
	Library.Theme = ThemeData[wanted] and wanted or Alias[wanted] or "Graphite"
	Library.MinimizeKey = cfg.MinimizeKey or Library.MinimizeKey
	Library.IslandMode = cfg.IslandMode == "IntroOnly" and "IntroOnly" or "Always"
	Library.IslandNotify = cfg.IslandNotify or false

	local want = cfg.Size or off(580, 460)
	local function fit()
		local view = viewport()
		local wx = want.X.Offset + want.X.Scale * view.X
		local wy = want.Y.Offset + want.Y.Scale * view.Y
		-- keep equal room above and below so the window stays truly centred
		local margin = math.min(topInset(), 48) + 4
		return math.floor(math.min(wx, view.X - 24)), math.floor(math.min(wy, view.Y - margin * 2))
	end
	local w, h = fit()

	local window = { Minimized = false, Tabs = {}, Selected = nil }
	local collapsed = w < 440
	local sideWidth = collapsed and SIDE_MINI or (w < 500 and 134 or SIDE_OPEN)

	local root = make("Frame", { AnchorPoint = v2(0.5, 0.5), Position = scl(0.5, 0.5), Size = off(w, h), Active = true, Parent = gui })
	window.Root = root
	paint(root, function(o) o.BackgroundColor3 = Color3.new(1, 1, 1) end)
	corner(root, 1.2)
	local bg = make("UIGradient", { Rotation = 50, Parent = root })
	paint(bg, function(o, t) o.Color = ColorSequence.new(t.Bg, t.Bg2) end)
	local edge = make("UIStroke", { Thickness = 1, Color = Color3.new(1, 1, 1), Parent = root })
	local edgeGradient = make("UIGradient", { Parent = edge })
	window.Edge = edge
	function window:StyleEdge()
		local on, t = Library.Effects.Border, T()
		edge.Color = on and Color3.new(1, 1, 1) or t.Line
		edge.Thickness = on and 1.5 or 1
		edge.Transparency = on and 0.35 or 0.86
		edgeGradient.Color = on and ColorSequence.new(A(), t.Accent2) or ColorSequence.new(Color3.new(1, 1, 1))
	end
	window:StyleEdge()
	table.insert(hooks, function() window:StyleEdge() end)
	local scale = make("UIScale", { Scale = 0.94, Parent = root })
	window.Scale = scale

	local background = make("ImageLabel", { Size = scl(1, 1), ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.8, ZIndex = 1, Parent = root })
	corner(background, 1.2)
	local particles = make("Frame", { Size = scl(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1, Parent = root })

	local function divider(pos, size)
		local line = make("Frame", { Position = pos, Size = size, BackgroundTransparency = 0.88, ZIndex = 3, Parent = root })
		paint(line, function(o, t) o.BackgroundColor3 = t.Line end)
		return line
	end

	-- header
	local header = make("TextButton", { Size = u2(1, 0, 0, HEADER), BackgroundTransparency = 1, Text = "", ZIndex = 2, Parent = root })
	local collapse = make("TextButton", { Position = off(9, 11), Size = off(28, 28), BackgroundTransparency = 1, Text = "", Parent = header })
	local collapseIcon = make("ImageLabel", { AnchorPoint = v2(0.5, 0.5), Position = scl(0.5, 0.5), Size = off(17, 17), Image = icons["sidebar"], Parent = collapse })
	paint(collapseIcon, function(o, t) o.ImageColor3 = t.Sub end)
	local logo = make("ImageLabel", { Position = off(44, 11), Size = off(28, 28), Visible = false, Parent = header })
	corner(logo, 0.5)
	local searchWidth = w < 440 and 80 or 140
	local rightSpace = (cfg.Search ~= false and searchWidth or 0) + 140
	local title = label({ Position = off(46, 8), Size = u2(1, -rightSpace, 0, 20), Text = cfg.Title or "Gurithen", TextSize = 16, RichText = true, TextTruncate = Enum.TextTruncate.AtEnd, Parent = header }, true)
	local subtitle = label({ Position = off(46, 29), Size = u2(1, -rightSpace, 0, 14), Text = cfg.SubTitle or "", TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Parent = header }, false, true)
	local search = make("TextBox", { AnchorPoint = v2(1, 0), Position = u2(1, -84, 0, 11), Size = off(searchWidth, 28), Text = "", PlaceholderText = "Tìm...", TextSize = 12, ClearTextOnFocus = false, ClipsDescendants = true, Visible = cfg.Search ~= false, Parent = header })
	corner(search, true) stroke(search, 0.86)
	paint(search, function(o, t) o.BackgroundColor3 = t.El o.TextColor3 = t.Text o.PlaceholderColor3 = t.Sub o.Font = t.Body end)
	local hide = chip(header, "—", off(28, 28), false)
	hide.AnchorPoint, hide.Position = v2(1, 0), u2(1, -48, 0, 11)
	local close = chip(header, "✕", off(28, 28), false)
	close.AnchorPoint, close.Position = v2(1, 0), u2(1, -12, 0, 11)

	local origin, startPos
	drag(header, function(i)
		startPos, origin = i.Position, root.Position
	end, function(i)
		local d = i.Position - startPos
		local view = viewport()
		-- the header can never leave the screen
		local x = math.clamp(origin.X.Offset + d.X, -view.X / 2 + 40, view.X / 2 - 40)
		local y = math.clamp(origin.Y.Offset + d.Y, -view.Y / 2 + h / 2, view.Y / 2 + h / 2 - HEADER)
		root.Position = u2(0.5, x, 0.5, y)
	end)

	-- sidebar (the oversized rounded fill only shows its bottom-left corner)
	local side = make("Frame", { Position = off(0, HEADER), Size = u2(0, sideWidth, 1, -HEADER), BackgroundTransparency = 1, ZIndex = 2, Parent = root })
	local clip = make("Frame", { Size = scl(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, Parent = side })
	local fill = make("Frame", { Position = off(0, -20), Size = u2(1, 20, 1, 20), Parent = clip })
	corner(fill, 1.2)
	paint(fill, function(o, t) o.BackgroundColor3 = t.Side end)
	window.SidebarFill = fill
	divider(off(0, HEADER), u2(1, 0, 0, 1))
	local vline = divider(off(sideWidth, HEADER), u2(0, 1, 1, -HEADER))

	local tabScroll = make("ScrollingFrame", { Position = off(0, 6), Size = u2(1, 0, 1, -56), BackgroundTransparency = 1, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 2, Parent = side })
	local tabHolder = make("Frame", { Size = u2(1, 0, 1, 0), BackgroundTransparency = 1, Parent = tabScroll })
	autoCanvas(tabScroll, list(tabHolder, 4), 4)
	local indicator = make("Frame", { Position = off(1, 10), Size = off(3, 16), Visible = false, ZIndex = 3, Parent = tabScroll })
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = indicator })
	paint(indicator, function(o) o.BackgroundColor3 = A() end)

	-- footer: avatar + name
	local footer = make("Frame", { Position = u2(0, 0, 1, -46), Size = u2(1, 0, 0, 46), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2, Parent = side })
	local footLine = make("Frame", { Position = off(8, 0), Size = u2(1, -16, 0, 1), BackgroundTransparency = 0.88, Parent = footer })
	paint(footLine, function(o, t) o.BackgroundColor3 = t.Line end)
	local avatar = make("ImageLabel", { Position = off(10, 10), Size = off(26, 26), BackgroundTransparency = 0, Parent = footer })
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = avatar })
	paint(avatar, function(o, t) o.BackgroundColor3 = t.El end)
	local who = label({ Position = off(44, 10), Size = u2(1, -50, 0, 26), Text = LocalPlayer.DisplayName, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Visible = not collapsed, Parent = footer })
	task.spawn(function()
		local ok, url = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and avatar.Parent then avatar.Image = url end
	end)

	-- content
	local pages = make("Frame", { Position = off(sideWidth + 9, HEADER + 7), Size = u2(1, -(sideWidth + 16), 1, -(HEADER + 14)), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2, Parent = root })

	local function contentWidth() return w - sideWidth - 16 end

	local function updateCanvas(tab)
		local s = uiScale()
		if s < 0.5 then return end
		local tallest = 0
		for i, column in ipairs(tab.Columns) do
			local height = math.ceil(tab.Layouts[i].AbsoluteContentSize.Y / s)
			column.Size = UDim2.new(column.Size.X.Scale, column.Size.X.Offset, 0, height)
			if column.Visible then tallest = math.max(tallest, height) end
		end
		tab.Page.CanvasSize = off(0, tallest + 10)
	end

	-- each card goes into whichever column is currently shortest
	local function arrange(tab)
		tab.Queued = false
		local two = contentWidth() >= 390
		local first, second = tab.Columns[1], tab.Columns[2]
		first.Position = off(2, 2)
		first.Size = UDim2.new(two and 0.5 or 1, two and -7 or -8, 0, first.Size.Y.Offset)
		second.Position = u2(0.5, 2, 0, 2)
		second.Size = UDim2.new(0.5, -7, 0, second.Size.Y.Offset)
		second.Visible = two
		local heights = { 0, 0 }
		local s = uiScale()
		for order, card in ipairs(tab.Cards) do
			local target = (two and heights[2] < heights[1]) and 2 or 1
			local real = card.Frame.AbsoluteSize.Y / s
			heights[target] = heights[target] + (real > 24 and real or 28 + #card.Rows * 44) + 8
			card.Frame.LayoutOrder = order
			card.Frame.Parent = tab.Columns[target]
		end
		updateCanvas(tab)
	end
	local function queueArrange(tab)
		if tab.Queued then return end
		tab.Queued = true
		task.defer(function() if not Library.Unloaded then arrange(tab) end end)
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
	end
	connect(search:GetPropertyChangedSignal("Text"), applySearch)

	local function sideLook()
		for index, tab in ipairs(window.Tabs) do
			local on = tab == window.Selected
			tween(tab.Button, 0.25, { BackgroundTransparency = on and 0.82 or 1 })
			tab.Button.BackgroundColor3 = A()
			local color = on and T().Text or T().Sub
			tab.Text.TextColor3 = color
			tab.Initial.TextColor3 = color
			tab.Icon.ImageColor3 = on and A() or T().Sub
			tab.Text.Visible = not collapsed
			tab.Icon.Position = u2(0, collapsed and 9 or 12, 0.5, 0)
			tab.Initial.Visible = collapsed and not tab.HasIcon
			tab.Text.Position = off(tab.HasIcon and 36 or 13, 0)
			tab.Text.Size = u2(1, tab.HasIcon and -40 or -17, 1, 0)
			if on then
				indicator.Visible = true
				tween(indicator, 0.3, { Position = off(1, (index - 1) * 40 + 10) })
			end
		end
	end
	table.insert(hooks, sideLook)

	local function applyLayout()
		sideWidth = collapsed and SIDE_MINI or (w < 500 and 134 or SIDE_OPEN)
		tween(side, 0.3, { Size = u2(0, sideWidth, 1, -HEADER) })
		tween(vline, 0.3, { Position = off(sideWidth, HEADER) })
		tween(pages, 0.3, { Position = off(sideWidth + 9, HEADER + 7), Size = u2(1, -(sideWidth + 16), 1, -(HEADER + 14)) })
		who.Visible = not collapsed
		sideLook()
		for _, tab in ipairs(window.Tabs) do queueArrange(tab) end
	end
	function window:SetSidebar(isCollapsed)
		collapsed = isCollapsed and true or false
		applyLayout()
	end
	function window:ToggleSidebar() self:SetSidebar(not collapsed) end
	connect(collapse.MouseButton1Click, function() window:ToggleSidebar() end)

	local function popCard(card)
		local pop = make("UIScale", { Scale = 0.97, Parent = card.Frame })
		tween(pop, 0.35, { Scale = 1 }).Completed:Connect(function() pop:Destroy() end)
	end

	function window:SelectTab(index)
		local tab = self.Tabs[index] or self.Tabs[1]
		if not tab then return end
		local changed = self.Selected ~= tab
		self.Selected = tab
		for _, other in ipairs(self.Tabs) do other.Holder.Visible = other == tab end
		if changed then
			tab.Holder.Position = off(0, 10)
			tab.Holder.GroupTransparency = 1
			tween(tab.Holder, 0.35, { Position = off(0, 0), GroupTransparency = 0 })
			if not tab.Seen then
				tab.Seen = true
				for _, card in ipairs(tab.Cards) do popCard(card) end
				queueArrange(tab)
			end
		end
		sideLook()
		applySearch()
	end

	function window:AddTab(info)
		local tab = setmetatable({ Cards = {}, Type = "Tab", Name = info.Title }, Elements)
		local index = #self.Tabs + 1
		local button = make("TextButton", { Size = u2(1, -8, 0, 36), Text = "", BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = index, Parent = tabHolder })
		corner(button, 0.6)
		-- UIListLayout ignores Position, so centre the row with padding on the holder
		if index == 1 then
			make("UIPadding", { PaddingLeft = UDim.new(0, 4), Parent = tabHolder })
		end
		local press = make("UIScale", { Parent = button })
		local hasIcon = info.Icon ~= nil and info.Icon ~= ""
		local icon = make("ImageLabel", { AnchorPoint = v2(0, 0.5), Size = off(16, 16), Visible = hasIcon, Parent = button })
		if hasIcon then setImage(icon, info.Icon) end
		local text = label({ Text = info.Title or "Tab", TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = button }, true)
		local first = utf8.offset(info.Title or "T", 2)
		local initial = label({ Size = scl(1, 1), Text = (info.Title or "T"):sub(1, first and first - 1 or -1), TextXAlignment = Enum.TextXAlignment.Center, Parent = button }, true)
		connect(button.MouseEnter, function()
			if window.Selected ~= tab then tween(button, 0.2, { BackgroundTransparency = 0.92 }) end
		end)
		connect(button.MouseLeave, function()
			if window.Selected ~= tab then tween(button, 0.2, { BackgroundTransparency = 1 }) end
			tween(press, 0.2, { Scale = 1 })
		end)
		connect(button.InputBegan, function(i) if isPress(i) then tween(press, 0.12, { Scale = 0.96 }) end end)
		connect(button.InputEnded, function(i) if isPress(i) then tween(press, 0.25, { Scale = 1 }) end end)

		local holder = make("CanvasGroup", { Size = scl(1, 1), BackgroundTransparency = 1, Visible = false, Parent = pages })
		local page = make("ScrollingFrame", { Size = scl(1, 1), BackgroundTransparency = 1, CanvasSize = scl(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.None, ElasticBehavior = Enum.ElasticBehavior.Never, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2, ScrollBarImageTransparency = 0.6, Parent = holder })
		tab.Columns, tab.Layouts = {}, {}
		for i = 1, 2 do
			local column = make("Frame", { Size = u2(0.5, -7, 0, 0), BackgroundTransparency = 1, Parent = page })
			tab.Columns[i] = column
			tab.Layouts[i] = list(column, 8)
			connect(tab.Layouts[i]:GetPropertyChangedSignal("AbsoluteContentSize"), function() updateCanvas(tab) end)
		end
		tab.Button, tab.Text, tab.Icon, tab.Page = button, text, icon, page
		tab.Holder, tab.Initial, tab.HasIcon = holder, initial, hasIcon
		arrange(tab)

		local function newCard(name)
			local count = #tab.Cards
			local frame = make("Frame", { Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = count, Parent = tab.Columns[1] })
			paint(frame, function(o, t) o.BackgroundColor3 = t.Card end)
			corner(frame) stroke(frame, 0.9) pad(frame, 11, 10) list(frame, 8)
			if name ~= "" then
				label({ Size = u2(1, 0, 0, 16), Text = name, TextSize = 13, LayoutOrder = 0, Parent = frame }, true)
				local line = make("Frame", { Size = off(20, 2), LayoutOrder = 1, Parent = frame })
				paint(line, function(o) o.BackgroundColor3 = A() end)
			end
			local body = make("Frame", { Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Parent = frame })
			list(body, 10)
			local card = { Frame = frame, Body = body, Name = name, Rows = {}, Count = 0 }
			table.insert(tab.Cards, card)
			if window.Selected == tab then popCard(card) end
			queueArrange(tab)
			return card
		end
		local loose
		function tab:_card()
			loose = loose or newCard("")
			queueArrange(tab)
			return loose
		end
		function tab:AddSection(name)
			local card = newCard(name or "")
			loose = nil
			local section = setmetatable({ Type = "Section" }, Elements)
			function section:_card()
				queueArrange(tab)
				return card
			end
			return section
		end
		connect(button.MouseButton1Click, function() window:SelectTab(index) end)
		table.insert(self.Tabs, tab)
		if index == 1 then self:SelectTab(1) else sideLook() end
		return tab
	end

	local function refreshCanvases()
		for _, tab in ipairs(window.Tabs) do updateCanvas(tab) end
	end

	function window:Minimize()
		self.Minimized = not self.Minimized
		if self.Minimized then
			for stop in pairs(activeDrags) do task.defer(stop, true) end
			tween(scale, 0.22, { Scale = 0 })
			task.delay(0.22, function() if window.Minimized then root.Visible = false end end)
		else
			root.Visible = true
			tween(scale, 0.35, { Scale = window.UserScale or 1 }).Completed:Connect(refreshCanvases)
		end
	end

	function window:Dialog(info)
		local shade = make("TextButton", { Size = scl(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", ZIndex = 10, Parent = root })
		corner(shade, 1.2)
		tween(shade, 0.2, { BackgroundTransparency = 0.45 })
		local box = make("Frame", { AnchorPoint = v2(0.5, 0.5), Position = scl(0.5, 0.5), Size = off(math.min(320, w - 40), 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = shade })
		paint(box, function(o, t) o.BackgroundColor3 = t.Card end)
		corner(box) stroke(box, 0.82) pad(box, 16, 14) list(box, 10)
		label({ Size = u2(1, 0, 0, 20), Text = info.Title or "Dialog", TextSize = 16, LayoutOrder = 1, Parent = box }, true)
		label({ Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = info.Content or "", TextWrapped = true, LayoutOrder = 2, Parent = box }, false, true)
		local row2 = make("Frame", { Size = u2(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 3, Parent = box })
		list(row2, 8, true)
		local buttons = info.Buttons or { { Title = "OK" } }
		local n = #buttons
		for i, entry in ipairs(buttons) do
			local b = chip(row2, entry.Title or "OK", u2(1 / n, -math.ceil(8 * (n - 1) / n), 1, 0), i == 1)
			b.LayoutOrder = i
			connect(b.MouseButton1Click, function()
				shade:Destroy()
				Library:SafeCallback(entry.Callback)
			end)
		end
		local pop = make("UIScale", { Scale = 0.94, Parent = box })
		tween(pop, 0.3, { Scale = 1 })
	end

	connect(hide.MouseButton1Click, function() window:Minimize() end)
	connect(close.MouseButton1Click, function()
		window:Dialog({ Title = "Đóng Gurithen?", Content = "UI sẽ được gỡ hoàn toàn.", Buttons = {
			{ Title = "Đóng", Callback = function() Library:Destroy() end }, { Title = "Hủy" },
		} })
	end)
	connect(UIS.InputBegan, function(i)
		if UIS:GetFocusedTextBox() or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local bind = Library.MinimizeKeybind
		local name = bind and bind.Value or Library.MinimizeKey.Name
		if i.KeyCode.Name == name then window:Minimize() end
	end)

	-- rotation / window resize: refit and recentre
	local camera = workspace.CurrentCamera
	if camera then
		connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
			w, h = fit()
			root.Size = off(w, h)
			root.Position = scl(0.5, 0.5)
			if w < 440 then collapsed = true end
			applyLayout()
		end)
	end

	local nextParticle, nextCheck = 0, 0
	connect(Run.RenderStepped, function()
		local now = os.clock()
		if Library.Effects.Border then edgeGradient.Rotation = (now * 40) % 360 end
		if Island and now > nextCheck then
			nextCheck = now + 0.1
			local p, s, ip = root.AbsolutePosition, root.AbsoluteSize, Island.Pill
			local overlap = p.X < ip.AbsolutePosition.X + ip.AbsoluteSize.X and p.X + s.X > ip.AbsolutePosition.X
			Island:SetNear(root.Visible and overlap and p.Y < Island:Bottom() + 12)
		end
		if Library.Effects.Particles and not window.Minimized and now > nextParticle then
			nextParticle = now + 0.3
			local x, life = math.random(), math.random(40, 70) / 10
			local p = make("TextLabel", { Position = u2(x, 0, 0, -10), Size = off(14, 14), Text = T().Particle, Font = T().Body, TextSize = math.random(8, 13), TextColor3 = A(), TextTransparency = 0.65, Parent = particles })
			tween(p, life, { Position = u2(x + math.random(-12, 12) / 100, 0, 1, 10), TextTransparency = 1 }, Enum.EasingStyle.Linear)
			task.delay(life, p.Destroy, p)
		end
	end)

	window.Background = background
	window.Logo = logo
	function window:ShowLogo()
		title.Position, subtitle.Position = off(80, 8), off(80, 29)
		title.Size, subtitle.Size = u2(1, -(rightSpace + 34), 0, 20), u2(1, -(rightSpace + 34), 0, 14)
		logo.Visible = true
	end

	Library.Window = window
	tween(scale, 0.4, { Scale = 1 }).Completed:Connect(refreshCanvases)
	Island = createIsland(cfg)
	Library.Island = Island
	Library.Effects.Particles = cfg.Particles or false
	if cfg.GlowBorder ~= nil then Library:SetGlowBorder(cfg.GlowBorder) end
	if cfg.BackgroundImage then Library:SetBackgroundImage(cfg.BackgroundImage, cfg.BackgroundTransparency) end
	if cfg.Logo then Library:SetLogo(cfg.Logo) end
	if cfg.ToggleButton ~= false then
		Library:SetToggleButton(type(cfg.ToggleButton) == "table" and cfg.ToggleButton or {})
	end
	return window
end

---------------------------------------------------------------- LIBRARY METHODS
function Library:SetTheme(name)
	name = ThemeData[name] and name or Alias[name]
	if not name then return end
	Library.Theme = name
	repaint()
end
function Library:RegisterTheme(name, data)
	local t = {}
	for k, v in pairs(ThemeData.Graphite) do t[k] = v end
	-- derived layers are rebuilt from the new Bg / Card
	if data.Bg then t.Bg2, t.Side = nil, nil end
	if data.Card then t.El = nil end
	for k, v in pairs(data) do t[k] = v end
	ThemeData[name] = complete(t)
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
			accentOverride = Color3.fromHSV(os.clock() * 0.1 % 1, 0.7, 1)
			repaint()
			task.wait(0.12)
		end
	end)
end
function Library:SetScale(n)
	local w = Library.Window
	if not w then return end
	w.UserScale = math.clamp(n, 0.5, 1.5)
	if not w.Minimized then tween(w.Scale, 0.3, { Scale = w.UserScale }) end
end
function Library:SetParticles(state) Library.Effects.Particles = state end
function Library:SetGlowBorder(state)
	Library.Effects.Border = state
	if Library.Window then Library.Window:StyleEdge() end
end
function Library:SetBackgroundImage(src, transparency)
	local w = Library.Window
	if not w then return end
	w.Background.ImageTransparency = transparency or 0.8
	w.SidebarFill.BackgroundTransparency = 0.3
	setImage(w.Background, src)
end
function Library:SetLogo(src)
	local w = Library.Window
	if not w then return end
	w:ShowLogo()
	setImage(w.Logo, src)
end
-- kept so InterfaceManager works
function Library:ToggleAcrylic(state) Library.Acrylic = state end
function Library:ToggleTransparency(state)
	Library.Transparency = state
	local w = Library.Window
	if w then
		w.Root.BackgroundTransparency = state and 0.12 or 0
		w.SidebarFill.BackgroundTransparency = state and 0.25 or 0
	end
end

local watermark
function Library:SetWatermark(text)
	if watermark then watermark:Destroy() watermark = nil end
	if not text then return end
	local w = label({ AnchorPoint = v2(0.5, 0), Position = u2(0.5, 0, 0, topInset() + 8), Size = off(0, 26), AutomaticSize = Enum.AutomaticSize.X, Text = text, Parent = gui }, true)
	w.BackgroundTransparency = 0.1
	paint(w, function(o, t) o.BackgroundColor3 = t.Card end)
	corner(w, true) stroke(w, 0.84) pad(w, 12, 0)
	watermark = w
	task.spawn(function()
		while w.Parent and not Library.Unloaded do
			local frames, start = 0, os.clock()
			while os.clock() - start < 1 do Run.RenderStepped:Wait() frames = frames + 1 end
			w.Text = text .. "  •  " .. math.floor(frames / (os.clock() - start)) .. " FPS"
		end
	end)
end

function Library:BuildGurithenSection(tab)
	local s = tab:AddSection("Gurithen")
	s:AddDropdown("GurithenTheme", { Title = "Theme", Values = Library.Themes, Default = Library.Theme, Callback = function(v) Library:SetTheme(v) end })
	s:AddToggle("GurithenRipple", { Title = "Ripple", Default = Library.Effects.Ripple, Callback = function(v) Library.Effects.Ripple = v end })
	s:AddToggle("GurithenGlow", { Title = "Glow khi chạm", Default = Library.Effects.Glow, Callback = function(v) Library.Effects.Glow = v end })
	s:AddToggle("GurithenBorder", { Title = "Viền sáng", Default = Library.Effects.Border, Callback = function(v) Library:SetGlowBorder(v) end })
	s:AddDropdown("GurithenIslandMode", { Title = "Liquid Island", Values = { "Always", "IntroOnly" }, Default = Library.IslandMode, Callback = function(v) Library:SetIslandMode(v) end })
	s:AddToggle("GurithenIslandNotify", { Title = "Thông báo qua Island", Default = Library.IslandNotify, Callback = function(v) Library.IslandNotify = v end })
	s:AddToggle("GurithenParticles", { Title = "Hạt rơi", Default = Library.Effects.Particles, Callback = function(v) Library:SetParticles(v) end })
	s:AddToggle("GurithenRainbow", { Title = "Rainbow", Default = false, Callback = function(v)
		if v or Library.Rainbow then Library:SetRainbow(v) end
	end })
	s:AddSlider("GurithenScale", { Title = "Cỡ UI (%)", Min = 60, Max = 130, Default = 100, Rounding = 0, Callback = function(v)
		if Library.Window and (v ~= 100 or Library.Window.UserScale) then Library:SetScale(v / 100) end
	end })
	s:AddInput("GurithenButtonImage", { Title = "Ảnh nút", Placeholder = "ID hoặc link", Finished = true, Callback = function(v)
		if Library.ToggleButton then Library.ToggleButton:SetImage(v) end
	end })
	s:AddInput("GurithenBackground", { Title = "Ảnh nền", Placeholder = "ID hoặc link", Finished = true, Callback = function(v)
		Library:SetBackgroundImage(v)
	end })
end

function Library:Destroy()
	if Library.Unloaded then return end
	Library.Unloaded = true
	Library.Rainbow = false
	local stops = {}
	for stop in pairs(activeDrags) do table.insert(stops, stop) end
	for _, stop in ipairs(stops) do stop(true) end
	for _, c in ipairs(connections) do c:Disconnect() end
	if Island then Island.Gui:Destroy() Island = nil end
	gui:Destroy()
end

if getgenv then
	getgenv().Fluent = Library
	getgenv().Gurithen = Library
end
return Library
