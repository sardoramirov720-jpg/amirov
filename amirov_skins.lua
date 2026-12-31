local Players = game:GetService("Players")
local Market = game:GetService("MarketplaceService")
local player = Players.LocalPlayer
local WHITE, BLUE, CARD = Color3.new(1, 1, 1), Color3.fromRGB(10, 132, 255), Color3.fromRGB(55, 62, 85)

local env = (getgenv and getgenv()) or _G
if env.AmirovClear then pcall(env.AmirovClear) end
local root = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local old = root:FindFirstChild("AmirovSkins")
if old then old:Destroy() end

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o) make("UICorner", {CornerRadius = UDim.new(0, 14)}, o) end

local gui = make("ScreenGui", {Name = "AmirovSkins", ResetOnSpawn = false}, root)
local main = make("Frame", {Size = UDim2.new(0, 240, 0, 260), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.55, 0),
	BackgroundColor3 = Color3.fromRGB(24, 28, 42), BackgroundTransparency = 0.2, Active = true, Draggable = true}, gui)
round(main)
local status = make("TextLabel", {Size = UDim2.new(1, -46, 0, 34), Position = UDim2.new(0, 10, 0, 0),
	BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "AMIROV SKINS"}, main)
local mini = make("TextButton", {Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -34, 0, 3),
	BackgroundColor3 = BLUE, TextColor3 = WHITE, Text = "-", TextSize = 18}, main)
round(mini)
local bubble = make("TextButton", {Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 10, 0, 60),
	BackgroundColor3 = BLUE, TextColor3 = WHITE, Text = "A", TextSize = 22, Visible = false}, gui)
round(bubble)
mini.Activated:Connect(function() main.Visible, bubble.Visible = false, true end)
bubble.Activated:Connect(function() main.Visible, bubble.Visible = true, false end)

local box = make("TextBox", {Size = UDim2.new(1, -16, 0, 32), Position = UDim2.new(0, 8, 0, 38),
	BackgroundColor3 = CARD, TextColor3 = WHITE, PlaceholderText = "Buyum ID yoki havola",
	Text = "", TextSize = 13, ClearTextOnFocus = false}, main)
round(box)
local list = make("ScrollingFrame", {Size = UDim2.new(1, -16, 1, -82), Position = UDim2.new(0, 8, 0, 76),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, main)
make("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, list)

local order = 0
local function button(text, callback)
	order += 1
	local b = make("TextButton", {Size = UDim2.new(1, -8, 0, 32), BackgroundColor3 = CARD, TextColor3 = WHITE,
		Font = Enum.Font.GothamMedium, TextSize = 13, Text = text, LayoutOrder = order}, list)
	round(b)
	b.Activated:Connect(function() callback(b) end)
	return b
end

local worn = {} -- [kalit] = yechish funksiyasi
local hairSaved = {}
local wornId = {}
local HEAD = {HatAttachment = true, HairAttachment = true, FaceFrontAttachment = true,
	FaceCenterAttachment = true, NeckAttachment = true}
local function restoreHair()
	for p, t in pairs(hairSaved) do p.Transparency = t end
	hairSaved = {}
end
local function hideHair(char)
	for _, a in ipairs(char:GetChildren()) do
		local handle = a:IsA("Accessory") and a:FindFirstChild("Handle")
		local att = handle and handle:FindFirstChildOfClass("Attachment")
		if att and HEAD[att.Name] and not hairSaved[handle] then
			hairSaved[handle] = handle.Transparency
			handle.Transparency = 1
		end
	end
end
local function takeOff(key)
	if worn[key] then pcall(worn[key]) worn[key] = nil end
	wornId[key] = nil
	if key == "HatAccessory" then restoreHair() end
end

local function hide(parts)
	local saved = {}
	for _, p in ipairs(parts) do
		saved[p] = p.Transparency
		p.Transparency = 1
	end
	return function()
		for p, t in pairs(saved) do p.Transparency = t end
	end
end

local function preview(property, value)
	local d = Instance.new("HumanoidDescription")
	d[property] = value
	return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
end

local ACCESSORY = {[8] = "HatAccessory", [41] = "HairAccessory", [42] = "FaceAccessory", [43] = "NeckAccessory",
	[44] = "ShouldersAccessory", [45] = "FrontAccessory", [46] = "BackAccessory", [47] = "WaistAccessory"}

local function wearAccessory(char, id, property)
	local model = preview(property, tostring(id))
	local acc = model:FindFirstChildOfClass("Accessory")
	local handle = acc and acc:FindFirstChild("Handle")
	if not handle then model:Destroy() return nil end
	local h = handle:Clone()
	model:Destroy()
	for _, c in ipairs(h:GetChildren()) do
		if c:IsA("JointInstance") or c:IsA("WeldConstraint") then c:Destroy() end
	end
	local mine, target = h:FindFirstChildOfClass("Attachment"), nil
	if mine then
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("Attachment") and d.Name == mine.Name and d.Parent.Parent == char then target = d break end
		end
	end
	local part = target and target.Parent or char:FindFirstChild("Head")
	if not part then return nil end
	h.Anchored, h.CanCollide, h.Massless = false, false, true
	h.CFrame = target and target.WorldCFrame * mine.CFrame:Inverse() or part.CFrame * CFrame.new(0, 0.6, 0)
	h.Parent = char
	make("WeldConstraint", {Part0 = part, Part1 = h}, h)
	return function() h:Destroy() end
end

local lastError = ""
local function wearClothing(char, id, class, template)
	local source
	local ok, err = pcall(function()
		local model = preview(class, id)
		local found = model:FindFirstChildOfClass(class)
		if found and found[template] ~= "" then source = found:Clone() end
		model:Destroy()
	end)
	if not source then
		local ok2, result = pcall(function() return game:GetObjects("rbxassetid://" .. id)[1] end)
		if ok2 and result and result:IsA(class) then
			source = result
		else
			lastError = tostring((not ok and err) or (not ok2 and result) or "kiyim topilmadi")
			warn(id, lastError)
			return nil
		end
	end
	local removed = {}
	for _, o in ipairs(char:GetChildren()) do
		if o:IsA(class) or (class == "Shirt" and o:IsA("ShirtGraphic")) then
			table.insert(removed, o)
			o.Parent = nil
		end
	end
	local copy = source
	copy.Parent = char
	return function()
		copy:Destroy()
		for _, o in ipairs(removed) do o.Parent = char end
	end
end

local wearing = false
local function wear(id, name)
	local char = player.Character
	if not char or wearing then return end
	for key, value in pairs(wornId) do
		if value == id then
			takeOff(key)
			status.Text = "Yechildi"
			return
		end
	end
	wearing = true
	status.Text = "Yuklanmoqda..."
	local ok, result, slot = pcall(function()
		local kind = Market:GetProductInfo(id).AssetTypeId
		local slot = ACCESSORY[kind]
		if slot then
			takeOff(slot)
			local undo = wearAccessory(char, id, slot)
			if undo and slot == "HatAccessory" then hideHair(char) end
			return undo, slot
		end
		if kind == 11 then takeOff("shirt") return wearClothing(char, id, "Shirt", "ShirtTemplate"), "shirt" end
		if kind == 12 then takeOff("pants") return wearClothing(char, id, "Pants", "PantsTemplate"), "pants" end
		return nil
	end)
	wearing = false
	if ok and result then
		worn[slot], wornId[slot] = result, id
		status.Text = "✅ " .. (name or "Kiyildi")
	else
		if not ok then lastError = tostring(result) warn(result) end
		status.Text = "Bu buyum yuklanmadi"
	end
end

button("➕ ID dagi buyumni kiyish", function()
	local id = tonumber(box.Text:match("%d+"))
	if id then wear(id) end
end)

local function headless()
	if worn.headless then takeOff("headless") return end
	local head = player.Character and player.Character:FindFirstChild("Head")
	if not head then return end
	local parts = {head}
	for _, d in ipairs(head:GetDescendants()) do
		if d:IsA("Decal") then table.insert(parts, d) end
	end
	worn.headless = hide(parts)
end

local function korblox()
	if worn.korblox then takeOff("korblox") return end
	local char = player.Character
	if not (char and char:FindFirstChild("RightUpperLeg")) then status.Text = "R15 avatar kerak" return end
	local ok, model = pcall(preview, "RightLeg", 139607718)
	if not ok then status.Text = "Korblox yuklanmadi" return end
	local added, hidden = {}, {}
	for _, n in ipairs({"RightUpperLeg", "RightLowerLeg", "RightFoot"}) do
		local target, src = char:FindFirstChild(n), model:FindFirstChild(n)
		if target and src then
			local p = src:Clone()
			for _, c in ipairs(p:GetChildren()) do
				if c:IsA("JointInstance") or c:IsA("WrapTarget") then c:Destroy() end
			end
			p.CanCollide, p.Massless, p.Anchored, p.CFrame = false, true, false, target.CFrame
			p.Parent = char
			p.Name = "Korblox" .. n
			make("WeldConstraint", {Part0 = target, Part1 = p}, p)
			table.insert(added, p)
			table.insert(hidden, target)
		end
	end
	model:Destroy()
	local restore = hide(hidden)
	worn.korblox = function()
		restore()
		for _, p in ipairs(added) do p:Destroy() end
	end
end

local RunService = game:GetService("RunService")

local function animations(char, ids)
	local animate = char:FindFirstChild("Animate")
	if not animate then return end
	local saved = {}
	local function refresh()
		animate.Disabled = true
		local h = char:FindFirstChildOfClass("Humanoid")
		if h then
			for _, t in ipairs(h:GetPlayingAnimationTracks()) do t:Stop() end
		end
		animate.Disabled = false
	end
	for folderName, id in pairs(ids) do
		local folder = animate:FindFirstChild(folderName)
		if folder then
			for _, anim in ipairs(folder:GetChildren()) do
				if anim:IsA("Animation") then
					saved[anim] = anim.AnimationId
					anim.AnimationId = "rbxassetid://" .. id
				end
			end
		end
	end
	refresh()
	worn.anim = function()
		for anim, id in pairs(saved) do anim.AnimationId = id end
		refresh()
	end
end

local clearAll
local ANIM = {
	vampire = {idle = 1083445855, walk = 1083473930, run = 1083462077, jump = 1083455352, fall = 1083443587},
	knight = {idle = 657595757, walk = 657552124, run = 657564596, jump = 658409194, fall = 657600338},
	hero = {idle = 616111295, walk = 616122287, run = 616117076, jump = 616115533, fall = 616108001},
	ninja = {idle = 656117400, walk = 656121766, run = 656118852, jump = 656117878, fall = 656115606},
	style = {idle = 616136790, walk = 616146177, run = 616140816, jump = 616139451, fall = 616134815},
	robot = {idle = 616088211, walk = 616095330, run = 616091570, jump = 616090535, fall = 616087089},
	zombie = {idle = 616158929, walk = 616168032, run = 616163682, jump = 616161997, fall = 616157476},
}

function clearAll()
	for key in pairs(worn) do takeOff(key) end
	restoreHair()
	status.Text = "AMIROV SKINS"
end

local function label(text)
	order += 1
	make("TextLabel", {Size = UDim2.new(1, -8, 0, 20), BackgroundTransparency = 1, TextColor3 = WHITE,
		Font = Enum.Font.GothamBlack, TextSize = 12, Text = text, LayoutOrder = order}, list)
end

local function c(r, g, b) return Color3.fromRGB(r, g, b) end
-- Butun skin: kiyim, soch, aksessuar, teri rangi
local function copySkin(username)
	local char = player.Character
	if not char then return end
	status.Text = "Yuklanmoqda..."
	local ok, model, desc = pcall(function()
		local id = Players:GetUserIdFromNameAsync(username)
		local d = Players:GetHumanoidDescriptionFromUserId(id)
		return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15), d
	end)
	if not ok then
		warn(model)
		status.Text = "Bu username yuklanmadi"
		return
	end
	clearAll()
	local undo = {}
	-- o'zimizning aksessuarlarni yashirish
	for _, a in ipairs(char:GetChildren()) do
		local h = a:IsA("Accessory") and a:FindFirstChild("Handle")
		if h then
			local t = h.Transparency
			h.Transparency = 1
			table.insert(undo, function() h.Transparency = t end)
		end
	end
	-- kiyimlar
	for _, class in ipairs({"Shirt", "Pants", "ShirtGraphic", "BodyColors"}) do
		local mine = char:FindFirstChildOfClass(class)
		if mine then
			mine.Parent = nil
			table.insert(undo, function() mine.Parent = char end)
		end
		local theirs = model:FindFirstChildOfClass(class)
		if theirs then
			local copy = theirs:Clone()
			copy.Parent = char
			table.insert(undo, function() copy:Destroy() end)
		end
	end
	-- aksessuarlar
	for _, a in ipairs(model:GetChildren()) do
		local handle = a:IsA("Accessory") and a:FindFirstChild("Handle")
		if handle then
			local h = handle:Clone()
			for _, x in ipairs(h:GetChildren()) do
				if x:IsA("JointInstance") or x:IsA("WeldConstraint") then x:Destroy() end
			end
			local mine, target = h:FindFirstChildOfClass("Attachment"), nil
			if mine then
				for _, d in ipairs(char:GetDescendants()) do
					if d:IsA("Attachment") and d.Name == mine.Name and d.Parent.Parent == char then target = d break end
				end
			end
			if target then
				h.Anchored, h.CanCollide, h.Massless = false, false, true
				h.CFrame = target.WorldCFrame * mine.CFrame:Inverse()
				h.Parent = char
				make("WeldConstraint", {Part0 = target.Parent, Part1 = h}, h)
				table.insert(undo, function() h:Destroy() end)
			else
				h:Destroy()
			end
		end
	end
	model:Destroy()
	worn.skin = function()
		for _, f in ipairs(undo) do pcall(f) end
	end
	if desc.Head == 134082579 then headless() end
	if desc.RightLeg == 139607718 then korblox() end
	status.Text = "✅ " .. username
end

local nameBox = box:Clone()
order += 1
nameBox.Size, nameBox.LayoutOrder, nameBox.PlaceholderText = UDim2.new(1, -8, 0, 32), order, "Username yozing"
nameBox.Parent = list
local busy = false
local function run(username)
	if busy or username == "" then return end
	busy = true
	local ok, err = pcall(copySkin, username)
	if not ok then warn(err) status.Text = "Xato chiqdi" end
	busy = false
end
button("👕 Shu skinni kiyish", function() run((nameBox.Text:gsub("[%s@]", ""))) end)

label("— ALOHIDA —")
button("👻 Headless", headless)
button("🦴 Korblox", korblox)
for _, item in ipairs({
	{"🔥 Dominus Infernus", 31101391}, {"💜 Violet Valkyrie", 1402432199}, {"✨ Sparkle Time Fedora", 1285307},
}) do
	button(item[1], function() wear(item[2], item[1]) end)
end

label("— YURISH —")
for _, e in ipairs({{"Ninja yurish", ANIM.ninja}, {"Vampir yurish", ANIM.vampire}, {"Ritsar yurish", ANIM.knight},
	{"Superqahramon yurish", ANIM.hero}, {"Zombi yurish", ANIM.zombie}}) do
	button(e[1], function()
		takeOff("anim")
		if player.Character then animations(player.Character, e[2]) end
	end)
end

button("❌ Hammasini yechish", clearAll)
player.CharacterAdded:Connect(clearAll)

-- FULL EMO: kiyim + soch + Korblox + effektlar + animatsiya
local function emoEffects(char, color)
	local r = char:FindFirstChild("HumanoidRootPart")
	if not r then return end
	local made = {}
	local function add(class, props, parent)
		local o = make(class, props, parent or r)
		table.insert(made, o)
		return o
	end
	local purple, black = color, Color3.fromRGB(8, 4, 14)
	local feet = add("Attachment", {Position = Vector3.new(0, -2.7, 0)})
	-- oyoq ostidan ko'tariladigan qora tutun
	add("ParticleEmitter", {Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(black),
		Rate = 14, Lifetime = NumberRange.new(1.2, 2), Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(70, 70),
		Size = NumberSequence.new(1.6, 3), Transparency = NumberSequence.new(0.35, 1), RotSpeed = NumberRange.new(-30, 30)}, feet)
	-- binafsha uchqunlar
	add("ParticleEmitter", {Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(purple),
		LightEmission = 1, Rate = 12, Lifetime = NumberRange.new(1, 2), Speed = NumberRange.new(0.5, 2),
		SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(0.35, 0)})
	local top = add("Attachment", {Position = Vector3.new(0, 0.8, 0.6)})
	local low = add("Attachment", {Position = Vector3.new(0, -1.8, 0.6)})
	add("Trail", {Attachment0 = top, Attachment1 = low, Color = ColorSequence.new(purple, black), Lifetime = 0.5,
		Transparency = NumberSequence.new(0.4, 1)})
	add("PointLight", {Color = purple, Range = 10, Brightness = 1.5})
	worn.fx = function()
		for _, o in ipairs(made) do o:Destroy() end
	end
end

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
-- har bir skin: ko'ylak, shim, soch, qimmat aksessuar
local SKINS = {
	{name = "🖤 Qora Hoodie", items = {7259123616, 78631749699690, 144076760}, korblox = true, color = rgb(80, 200, 220), anim = ANIM.ninja},
	{name = "🔥 Olov Shoxli", items = {6564177190, 9790546479, 6413603632}, korblox = true, horns = true,
		color = rgb(230, 80, 20), anim = ANIM.vampire},
	{name = "💜 Binafsha Boy", items = {10323360626, 7222664585, 17163024759, 1402432199}, korblox = true,
		color = rgb(150, 60, 230), anim = ANIM.knight},
	{name = "🤍 Oq Sochli", items = {6823391442, 6699013494, 6111376717}, korblox = true,
		color = rgb(215, 225, 240), anim = ANIM.hero},
	{name = "🧟 AMIROV Zombie", items = {7067588586, 6698331518, 126854635708461}, korblox = true, headless = true,
		color = rgb(60, 220, 100), anim = ANIM.zombie},
}

-- qizil shoxlar va bosh ustidagi olov
local function horns(char)
	local head = char:FindFirstChild("Head")
	if not head then return end
	local folder = make("Folder", {Name = "AmirovHorns"}, char)
	local function piece(size, offset, color)
		local p = make("Part", {Size = size, Color = color, Material = Enum.Material.SmoothPlastic,
			CanCollide = false, CanQuery = false, Massless = true}, nil)
		p.CFrame = head.CFrame * offset
		make("WeldConstraint", {Part0 = head, Part1 = p}, p)
		p.Parent = folder
		return p
	end
	local function curve(side, t)
		local u = 1 - t
		return Vector3.new(side * 0.55, 0.45, 0) * u * u + Vector3.new(side * 2.1, 0.8, 0) * 2 * u * t
			+ Vector3.new(side * 1.3, 2.4, 0) * t * t
	end
	for _, side in ipairs({-1, 1}) do
		for i = 0, 11 do
			local from, to = curve(side, i / 12), curve(side, (i + 1) / 12)
			local width = 0.42 - i * 0.03
			piece(Vector3.new(width, width, (to - from).Magnitude + 0.08), CFrame.lookAt((from + to) / 2, to),
				Color3.fromRGB(30, 25, 28):Lerp(Color3.fromRGB(200, 15, 15), i / 11))
		end
	end
	local base = piece(Vector3.new(0.4, 0.4, 0.4), CFrame.new(0, 0.9, 0), Color3.new())
	base.Transparency = 1
	make("Fire", {Size = 3, Heat = 10, Color = Color3.fromRGB(255, 200, 30), SecondaryColor = Color3.fromRGB(255, 90, 0)}, base)
	worn.horns = function() folder:Destroy() end
end

local errorLabel = make("TextLabel", {Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1, TextColor3 = WHITE, TextSize = 11, TextWrapped = true, Text = "", LayoutOrder = -20}, list)
local emoBusy, activeSkin = false, nil
for i, skin in ipairs(SKINS) do
	local b = button(skin.name, function()
		local char = player.Character
		if emoBusy or not char then return end
		if activeSkin == skin.name and next(worn) then
			clearAll()
			activeSkin, errorLabel.Text = nil, ""
			return
		end
		emoBusy, activeSkin = true, skin.name
		clearAll()
		if skin.username then
			pcall(copySkin, skin.username)
			emoEffects(char, skin.color)
			animations(char, skin.anim)
			emoBusy = false
			return
		end
		local removed = {}
		for _, a in ipairs(char:GetChildren()) do
			if a:IsA("Accessory") then
				table.insert(removed, a)
				a.Parent = nil
			end
		end
		worn.own = function()
			for _, a in ipairs(removed) do a.Parent = char end
		end
		local failed, bad = 0, {}
		for _, id in ipairs(skin.items) do
			status.Text = "Yuklanmoqda..."
			wear(id)
			if status.Text == "Bu buyum yuklanmadi" then
				failed += 1
				table.insert(bad, id)
				warn("Yuklanmadi: " .. id)
			end
		end
		if skin.korblox then korblox() end
		if skin.headless then headless() end
		emoEffects(char, skin.color)
		if skin.horns then horns(char) end
		animations(char, skin.anim)
		status.Text = failed == 0 and "✅ " .. skin.name or "Yuklanmadi: " .. table.concat(bad, ", ")
		errorLabel.Text = failed == 0 and "" or "Sabab: " .. lastError
		emoBusy = false
	end)
	b.LayoutOrder, b.Size = i - 10, UDim2.new(1, -8, 0, 42)
	b.BackgroundColor3 = skin.color:Lerp(Color3.new(0, 0, 0), 0.5)
end

-- Muallif: Roblox username'ingizni shu yerga yozing
local OWNER = ""
local TweenService = game:GetService("TweenService")

main.Size = UDim2.new(0, 240, 0, 300)
list.Size = UDim2.new(1, -16, 1, -128)
local footer = make("Frame", {Size = UDim2.new(1, -16, 0, 42), Position = UDim2.new(0, 8, 1, -48), BackgroundColor3 = WHITE}, main)
round(footer)
local avatar = make("ImageLabel", {Size = UDim2.new(0, 34, 0, 34), Position = UDim2.new(0, 5, 0, 4), BackgroundColor3 = BLUE}, footer)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, avatar)
make("TextLabel", {Size = UDim2.new(1, -50, 1, 0), Position = UDim2.new(0, 46, 0, 0), BackgroundTransparency = 1,
	TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
	Text = "made by AMIROV"}, footer)
task.spawn(function()
	local ok, image = pcall(function()
		local id = OWNER ~= "" and Players:GetUserIdFromNameAsync(OWNER) or player.UserId
		return Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)
	if ok then avatar.Image = image end
end)

-- Liquid glass: shaffof qatlam, yaltiroq hoshiya, harakatlanuvchi aks
local shines = {}
local function glass(o)
	if not (o:IsA("Frame") or o:IsA("TextButton") or o:IsA("TextBox")) or o.BackgroundTransparency >= 1 then return end
	local panel = o == main
	o.BackgroundTransparency = panel and 0.45 or (o.BackgroundColor3 == CARD or o.BackgroundColor3 == WHITE) and 0.82 or 0.4
	if o.BackgroundColor3 == CARD then o.BackgroundColor3 = WHITE end
	local corner = o:FindFirstChildOfClass("UICorner")
	if corner and o ~= avatar then corner.CornerRadius = UDim.new(0, panel and 28 or 18) end
	local line = make("UIStroke", {Color = WHITE, Thickness = panel and 1.8 or 1.2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
	local shine = make("UIGradient", {Rotation = 45, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.45, 0.85),
		NumberSequenceKeypoint.new(0.6, 0.85), NumberSequenceKeypoint.new(1, 0.25)})}, line)
	table.insert(shines, shine)
	if o:IsA("Frame") then
		make("UIGradient", {Rotation = 100, Color = ColorSequence.new(WHITE, Color3.fromRGB(150, 180, 235))}, o)
	end
end
for _, o in ipairs(gui:GetDescendants()) do glass(o) end
for _, shine in ipairs(shines) do
	TweenService:Create(shine, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 405}):Play()
end

-- Intro
gui.Enabled = false
local intro = make("ScreenGui", {Name = "AmirovClothesIntro", IgnoreGuiInset = true, DisplayOrder = 100}, root)
local bg = make("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), Active = true}, intro)
local pane = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 0, 0, 110), BackgroundColor3 = WHITE, BackgroundTransparency = 0.9}, bg)
make("UICorner", {CornerRadius = UDim.new(0, 30)}, pane)
make("UIStroke", {Color = WHITE, Transparency = 0.4, Thickness = 1.5}, pane)
TweenService:Create(pane, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Size = UDim2.new(0, 400, 0, 110)}):Play()
local logo = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 390, 0, 60), BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamBlack,
	TextSize = 32, Text = ""}, bg)
task.spawn(function()
	task.wait(0.4)
	local text = "AMIROV CLOTHES"
	for i = 1, #text do
		logo.Text = text:sub(1, i)
		task.wait(0.08)
	end
	task.wait(1.4)
	intro:Destroy()
	gui.Enabled = true
end)

-- xato sababini aniq ko'rsatadigan oyna
local alert = make("TextButton", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.65, 0, 0, 70),
	Size = UDim2.new(0, 300, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(60, 20, 25),
	TextColor3 = WHITE, TextSize = 12, TextWrapped = true, Text = "", Visible = false}, gui)
round(alert)
alert.Activated:Connect(function() alert.Visible = false end)
errorLabel:GetPropertyChangedSignal("Text"):Connect(function()
	alert.Visible = errorLabel.Text ~= ""
	alert.Text = errorLabel.Text .. "\n(yopish uchun bosing)"
end)
env.AmirovClear = clearAll
