local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local player = Players.LocalPlayer
local CHECK = utf8.char(0xE000) -- Roblox galochkasi
local WHITE, BLUE = Color3.new(1, 1, 1), Color3.fromRGB(10, 132, 255)

local root = (gethui and gethui()) or player:WaitForChild("PlayerGui")
for _, n in ipairs({"AmirovAdmin", "DeltaMenu"}) do
	local old = root:FindFirstChild(n)
	if old then old:Destroy() end
end

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) make("UICorner", {CornerRadius = UDim.new(0, r or 16)}, o) end

local gui = make("ScreenGui", {Name = "AmirovAdmin", ResetOnSpawn = false}, root)
local main = make("Frame", {Size = UDim2.new(0, 230, 0, 260), Position = UDim2.new(0, 10, 0, 60),
	BackgroundColor3 = Color3.fromRGB(28, 32, 46), BackgroundTransparency = 0.25}, gui)
round(main, 20)
make("UIStroke", {Color = WHITE, Transparency = 0.6}, main)
local title = make("TextLabel", {Size = UDim2.new(1, -50, 0, 36), Position = UDim2.new(0, 14, 0, 0),
	BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left, Text = "AMIROV ADMIN", Active = true}, main)
local mini = make("TextButton", {Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -36, 0, 5),
	BackgroundColor3 = BLUE, TextColor3 = WHITE, TextSize = 18, Text = "-"}, main)
round(mini)
local bubble = make("TextButton", {Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 10, 0, 60),
	BackgroundColor3 = BLUE, TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 22,
	Text = "A", Visible = false}, gui)
round(bubble, 23)
mini.Activated:Connect(function() main.Visible, bubble.Visible = false, true end)
bubble.Activated:Connect(function() main.Visible, bubble.Visible = true, false end)

-- surish
local drag, from, start
title.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		drag, from, start = i, i.Position, main.Position
	end
end)
UIS.InputChanged:Connect(function(i)
	if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then
		local d = i.Position - from
		main.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
	end
end)
UIS.InputEnded:Connect(function(i) if i == drag then drag = nil end end)

local function humanoid()
	return player.Character and player.Character:FindFirstChildOfClass("Humanoid")
end

local cards = {}
local function card(order, emoji, name, colorA, colorB, apply)
	local b = make("TextButton", {Size = UDim2.new(1, -20, 0, 50), Position = UDim2.new(0, 10, 0, 40 + order * 56),
		BackgroundColor3 = WHITE, Text = ""}, main)
	round(b)
	make("UIGradient", {Color = ColorSequence.new(colorA, colorB)}, b)
	make("TextLabel", {Size = UDim2.new(1, -70, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
		TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left, Text = emoji .. "  " .. name}, b)
	local state = make("TextLabel", {Size = UDim2.new(0, 44, 0, 24), Position = UDim2.new(1, -52, 0.5, -12),
		BackgroundColor3 = Color3.fromRGB(60, 60, 70), TextColor3 = WHITE, Font = Enum.Font.GothamBold,
		TextSize = 13, Text = "OFF"}, b)
	round(state, 12)
	local c = {on = false, apply = apply}
	b.Activated:Connect(function()
		if c.busy then return end
		c.busy = true
		if c.on then
			if c.undo then c.undo() c.undo = nil end
			c.on = false
		else
			c.undo = apply()
			c.on = c.undo ~= nil
		end
		state.Text = c.on and "ON" or "OFF"
		state.BackgroundColor3 = c.on and Color3.fromRGB(48, 209, 88) or Color3.fromRGB(60, 60, 70)
		c.busy = false
	end)
	table.insert(cards, c)
end

-- ADMIN + galochka: bosh ustida, chatda va ro'yxatda (faqat sizda)
card(0, "🛡", "Galochka " .. CHECK, BLUE, Color3.fromRGB(20, 40, 90), function()
	local h = humanoid()
	if not h then return nil end
	local oldHum, oldName, oldBadge = h.DisplayName, player.DisplayName, player.HasVerifiedBadge
	h.DisplayName = oldName .. " " .. CHECK
	pcall(function() player.HasVerifiedBadge = true end)
	TextChatService.OnIncomingMessage = function(message)
		if message.TextSource and message.TextSource.UserId == player.UserId then
			local props = Instance.new("TextChatMessageProperties")
			props.PrefixText = oldName .. " " .. CHECK .. ":"
			return props
		end
		return nil
	end
	-- Roblox ro'yxati (leaderboard) va chatdagi nom yozuvlarini almashtirish
	local active, changed = true, {}
	task.spawn(function()
		while active and gui.Parent do
			pcall(function()
				for _, o in ipairs(game:GetService("CoreGui"):GetDescendants()) do
					if o:IsA("TextLabel") and not o:IsDescendantOf(gui) then
						local t = o.Text
						if t == oldName or t == player.Name then
							changed[o] = t
							o.Text = t .. " " .. CHECK
						end
					end
				end
			end)
			task.wait(0.5)
		end
	end)
	return function()
		active = false
		for o, t in pairs(changed) do pcall(function() o.Text = t end) end
		if h.Parent then h.DisplayName = oldHum end
		pcall(function() player.DisplayName = oldName end)
		pcall(function() player.HasVerifiedBadge = oldBadge end)
		TextChatService.OnIncomingMessage = function() return nil end
	end
end)

local function hide(list)
	local old = {}
	for _, p in ipairs(list) do
		old[p] = p.Transparency
		p.Transparency = 1
	end
	return function()
		for p, t in pairs(old) do p.Transparency = t end
	end
end

card(1, "👻", "Headless", Color3.fromRGB(120, 70, 220), Color3.fromRGB(35, 25, 70), function()
	local head = player.Character and player.Character:FindFirstChild("Head")
	if not head then return nil end
	local list = {head}
	for _, d in ipairs(head:GetDescendants()) do
		if d:IsA("Decal") then table.insert(list, d) end
	end
	return hide(list)
end)

card(2, "🦴", "Korblox", Color3.fromRGB(20, 130, 140), Color3.fromRGB(10, 30, 45), function()
	local char = player.Character
	local hip = char and char:FindFirstChild("RightUpperLeg")
	if not hip then return nil end -- R15 avatar kerak
	local ok, model = pcall(function()
		local d = Instance.new("HumanoidDescription")
		d.RightLeg = 139607718
		return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	end)
	if not ok then warn(model) return nil end
	local folder = make("Folder", {Name = "Korblox"}, char)
	local hidden = {}
	for _, n in ipairs({"RightUpperLeg", "RightLowerLeg", "RightFoot"}) do
		local target, src = char:FindFirstChild(n), model:FindFirstChild(n)
		if target and src then
			local p = src:Clone()
			for _, c in ipairs(p:GetChildren()) do
				if c:IsA("JointInstance") or c:IsA("WrapTarget") then c:Destroy() end
			end
			p.CanCollide, p.Massless, p.Anchored = false, true, false
			p.CFrame = target.CFrame
			p.Parent = folder
			make("WeldConstraint", {Part0 = target, Part1 = p}, p)
			table.insert(hidden, target)
		end
	end
	model:Destroy()
	local restore = hide(hidden)
	return function()
		restore()
		folder:Destroy()
	end
end)

-- admin buyruqlari
local cmd = make("TextBox", {Size = UDim2.new(1, -20, 0, 34), Position = UDim2.new(0, 10, 0, 212),
	BackgroundColor3 = WHITE, BackgroundTransparency = 0.84, TextColor3 = WHITE, TextSize = 13,
	PlaceholderText = "speed 50 | jump 100 | tp ism", Text = ""}, main)
round(cmd)
cmd.FocusLost:Connect(function(enter)
	if not enter then return end
	local word, arg = cmd.Text:lower():match("^%s*(%S+)%s*(%S*)")
	cmd.Text = ""
	local h = humanoid()
	if not (word and h) then return end
	if word == "speed" then h.WalkSpeed = tonumber(arg) or 16
	elseif word == "jump" then h.UseJumpPower, h.JumpPower = true, tonumber(arg) or 50
	elseif word == "tp" and arg ~= "" then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and p.Character and p.Name:lower():sub(1, #arg) == arg then
				player.Character:PivotTo(p.Character:GetPivot() * CFrame.new(0, 0, 3))
				break
			end
		end
	end
end)

-- qayta tug'ilganda yoqilganlarni tiklash
player.CharacterAdded:Connect(function(char)
	if not gui.Parent then return end
	char:WaitForChild("Humanoid")
	task.wait(1)
	for _, c in ipairs(cards) do
		if c.on then
			pcall(c.undo)
			c.undo = c.apply()
		end
	end
end)

-- Qish effekti: menyu ustida yog'ayotgan qor
main.ClipsDescendants = true
make("UIGradient", {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(215, 240, 255), Color3.fromRGB(110, 150, 210))}, main)
title.Text = "❄ AMIROV ADMIN ❄"
for i = 1, 28 do
	local size = math.random(3, 6)
	local flake = make("Frame", {Size = UDim2.new(0, size, 0, size), BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 5}, main)
	round(flake, 6)
	task.spawn(function()
		task.wait(math.random() * 3)
		while gui.Parent do
			local x, time = math.random() * 0.94 + 0.02, 2.5 + math.random() * 2.5
			flake.Position = UDim2.new(x, 0, 0, -8)
			game:GetService("TweenService"):Create(flake, TweenInfo.new(time, Enum.EasingStyle.Linear),
				{Position = UDim2.new(x, math.random(-20, 20), 1, 8)}):Play()
			task.wait(time)
		end
	end)
end

-- Qishki tugmalar
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RED, SNOW = Color3.fromRGB(200, 30, 45), Color3.fromRGB(245, 250, 255)

main.Size = UDim2.new(0, 230, 0, 310)
local list = make("ScrollingFrame", {Size = UDim2.new(1, -20, 0, 52), Position = UDim2.new(0, 10, 0, 252),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X,
	CanvasSize = UDim2.new()}, main)
make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}, list)

local function extra(text, start)
	local b = make("TextButton", {Size = UDim2.new(0, 74, 0, 44), BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.8, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 13, Text = text}, list)
	round(b, 12)
	local c = {on = false, apply = start}
	b.Activated:Connect(function()
		if c.on then
			if c.undo then c.undo() c.undo = nil end
			c.on = false
		else
			c.undo = start()
			c.on = c.undo ~= nil
		end
		b.BackgroundColor3 = c.on and BLUE or WHITE
		b.BackgroundTransparency = c.on and 0.2 or 0.8
	end)
	table.insert(cards, c)
end

local function part(size, color, cf, parent, anchored, shape)
	local p = make("Part", {Size = size, Color = color, Material = Enum.Material.SmoothPlastic,
		CanCollide = false, CanQuery = false, Massless = true, Anchored = anchored}, nil)
	if shape then p.Shape = shape end
	p.CFrame = cf
	p.Parent = parent
	return p
end
local function hrp()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

extra("🎅 Qalpoq", function()
	local head = player.Character and player.Character:FindFirstChild("Head")
	if not head then return nil end
	local folder = make("Folder", {Name = "SantaHat"}, player.Character)
	local function add(size, offset, color, material)
		local p = part(size, color, head.CFrame * offset, nil, false, Enum.PartType.Ball)
		p.Shape = Enum.PartType.Block
		make("SpecialMesh", {MeshType = Enum.MeshType.Sphere}, p)
		p.Material = material
		make("WeldConstraint", {Part0 = head, Part1 = p}, p)
		p.Parent = folder
	end
	-- momiq oq hoshiya
	for i = 0, 27 do
		local a = i / 28 * math.pi * 2
		add(Vector3.new(0.42, 0.42, 0.42), CFrame.new(math.cos(a) * 0.62, 0.52, math.sin(a) * 0.62), SNOW, Enum.Material.Fabric)
	end
	-- yon tomonga egilib osiladigan qizil uchi
	local function bend(t)
		local u = 1 - t
		return Vector3.new(0, 0.55, 0) * u * u + Vector3.new(0.2, 2.1, 0) * 2 * u * t + Vector3.new(1.35, 0.55, 0) * t * t
	end
	for i = 0, 16 do
		local t = i / 16
		local w = 1.3 - 1.02 * t
		add(Vector3.new(w, w * 0.85, w), CFrame.new(bend(t)), Color3.fromRGB(165, 8, 12), Enum.Material.Fabric)
	end
	add(Vector3.new(0.55, 0.55, 0.55), CFrame.new(1.4, 0.35, 0), SNOW, Enum.Material.Fabric)
	return function() folder:Destroy() end
end)

extra("🎄 Archa", function()
	local r = hrp()
	if not r then return nil end
	local tree = make("Folder", {Name = "AmirovArcha"}, workspace)
	local base = CFrame.new((r.CFrame * CFrame.new(0, 0, -9)).Position - Vector3.new(0, 3, 0))
	local function disc(h, width, y, color)
		part(Vector3.new(h, width, width), color, base * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)),
			tree, true, Enum.PartType.Cylinder)
	end
	disc(2, 1.2, 1, Color3.fromRGB(110, 70, 40))
	for i = 0, 9 do
		disc(0.75, 6.5 - i * 0.6, 2.3 + i * 0.7, Color3.fromRGB(25, 125, 60))
	end
	local colors = {RED, Color3.fromRGB(255, 200, 40), BLUE}
	for i = 0, 17 do
		local a, radius = i * 1.3, 3.25 - i * 0.16
		local ball = part(Vector3.new(0.45, 0.45, 0.45), colors[i % 3 + 1],
			base * CFrame.new(math.cos(a) * radius, 2.4 + i * 0.36, math.sin(a) * radius), tree, true, Enum.PartType.Ball)
		ball.Material = Enum.Material.Neon
	end
	local star = part(Vector3.new(0.9, 0.9, 0.9), Color3.fromRGB(255, 225, 60), base * CFrame.new(0, 9.4, 0), tree, true, Enum.PartType.Ball)
	star.Material = Enum.Material.Neon
	local function neon(size, color, offset, shape)
		local q = part(size, color, base * offset, tree, true, shape)
		q.Material = Enum.Material.Neon
		return q
	end
	-- oltin marjon (spiral)
	local gold = Color3.fromRGB(255, 195, 40)
	for i = 0, 110 do
		local t = i / 110
		local a, radius = t * math.pi * 10, 3.4 - 2.9 * t
		neon(Vector3.new(0.22, 0.22, 0.22), gold, CFrame.new(math.cos(a) * radius, 2.1 + t * 6.5, math.sin(a) * radius), Enum.PartType.Ball)
	end
	-- miltillovchi chiroqlar
	local lights = {}
	for i = 0, 35 do
		local t = i / 36
		local a, radius = i * 2.4, 3.35 - 2.8 * t
		table.insert(lights, neon(Vector3.new(0.18, 0.18, 0.18), SNOW,
			CFrame.new(math.cos(a) * radius, 2.6 + t * 6.3, math.sin(a) * radius), Enum.PartType.Ball))
	end
	task.spawn(function()
		local step = 0
		while tree.Parent do
			step += 1
			for i, l in ipairs(lights) do
				l.Color = Color3.fromHSV((i * 0.17 + step * 0.13) % 1, 0.7, 1)
			end
			task.wait(0.4)
		end
	end)
	-- yulduz nurlari
	for i = 0, 2 do
		neon(Vector3.new(0.25, 2, 0.25), gold, CFrame.new(0, 9.4, 0) * CFrame.Angles(0, 0, math.rad(i * 60)))
	end
	-- sovg'alar va qor
	disc(0.15, 9, 0.08, SNOW)
	local gifts = {RED, BLUE, Color3.fromRGB(40, 160, 80), Color3.fromRGB(150, 70, 200), RED}
	for i, color in ipairs(gifts) do
		local a = i / #gifts * math.pi * 2
		local size = 0.9 + (i % 3) * 0.25
		local at = CFrame.new(math.cos(a) * 3.2, size / 2 + 0.15, math.sin(a) * 3.2) * CFrame.Angles(0, a, 0)
		part(Vector3.new(size, size, size), color, base * at, tree, true)
		part(Vector3.new(size + 0.04, size + 0.04, 0.18), gold, base * at, tree, true)
		part(Vector3.new(0.18, size + 0.04, size + 0.04), gold, base * at, tree, true)
	end
	return function() tree:Destroy() end
end)

extra("🌈 Nik", function()
	local head = player.Character and player.Character:FindFirstChild("Head")
	local h = humanoid()
	if not (head and h) then return nil end
	local old = h.DisplayDistanceType
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local tag = make("BillboardGui", {Size = UDim2.new(0, 200, 0, 30), StudsOffset = Vector3.new(0, 3, 0), Adornee = head}, head)
	local label = make("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack,
		TextSize = 20, TextStrokeTransparency = 0.4, Text = player.DisplayName .. " " .. CHECK}, tag)
	local conn = RunService.RenderStepped:Connect(function()
		label.TextColor3 = Color3.fromHSV(os.clock() % 4 / 4, 0.7, 1)
	end)
	return function()
		conn:Disconnect()
		tag:Destroy()
		h.DisplayDistanceType = old
	end
end)

-- Intro
gui.Enabled = false
local intro = make("ScreenGui", {Name = "AmirovAdminIntro", IgnoreGuiInset = true, DisplayOrder = 100}, root)
local bg = make("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(4, 10, 28), Active = true}, intro)
for _ = 1, 40 do
	local size = math.random(3, 7)
	local f = make("Frame", {Size = UDim2.new(0, size, 0, size), Position = UDim2.new(math.random(), 0, -math.random() * 0.5, 0),
		BackgroundColor3 = WHITE, BorderSizePixel = 0}, bg)
	round(f, 7)
	TweenService:Create(f, TweenInfo.new(3 + math.random() * 2, Enum.EasingStyle.Linear),
		{Position = UDim2.new(f.Position.X.Scale, 0, 1.1, 0)}):Play()
end
local logo = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.45, 0),
	Size = UDim2.new(0, 400, 0, 50), BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamBlack,
	TextSize = 34, Text = ""}, bg)
local sub = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.6, 0),
	Size = UDim2.new(0, 400, 0, 30), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 210, 255),
	Font = Enum.Font.GothamBold, TextSize = 18, TextTransparency = 1, Text = "❄ Yangi yil muborak! ❄"}, bg)
task.spawn(function()
	local name = "AMIROV ADMIN"
	for i = 1, #name do
		logo.Text = name:sub(1, i)
		task.wait(0.09)
	end
	TweenService:Create(sub, TweenInfo.new(0.6), {TextTransparency = 0}):Play()
	task.wait(1.8)
	intro:Destroy()
	gui.Enabled = true
end)
