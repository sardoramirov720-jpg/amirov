local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer

local root_gui = (gethui and gethui()) or player:WaitForChild("PlayerGui")
for _, n in ipairs({"FlyClickGui", "DeltaMenu"}) do
	local old = root_gui:FindFirstChild(n)
	if old then old:Destroy() end
end

local gui = Instance.new("ScreenGui")
gui.Name = "DeltaMenu"
gui.ResetOnSpawn = false
gui.Parent = root_gui

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o) make("UICorner", {CornerRadius = UDim.new(0, 16)}, o) end

local DARK, CARD = Color3.fromRGB(28, 32, 46), Color3.fromRGB(255, 255, 255)
local ACCENT, WHITE = Color3.fromRGB(10, 132, 255), Color3.new(1, 1, 1)

local main = make("Frame", {Size = UDim2.new(0, 220, 0, 300), Position = UDim2.new(0, 10, 0, 60),
	BackgroundColor3 = DARK}, gui)
round(main)


local title = make("TextLabel", {Size = UDim2.new(1, -40, 0, 36), Position = UDim2.new(0, 10, 0, 0),
	BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left, Text = "Menu | FPS: ..", Active = true}, main)
local mini = make("TextButton", {Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -34, 0, 4),
	BackgroundColor3 = ACCENT, TextColor3 = WHITE, TextSize = 18, Text = "-"}, main)
round(mini)

local list = make("ScrollingFrame", {Size = UDim2.new(1, -12, 1, -92), Position = UDim2.new(0, 6, 0, 40),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, main)
make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, list)

local order = 0
local function button(text, callback)
	order += 1
	local b = make("TextButton", {Size = UDim2.new(1, -8, 0, 34), BackgroundColor3 = CARD,
		TextColor3 = WHITE, Font = Enum.Font.GothamMedium, TextSize = 14, Text = text,
		TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = order}, list)
	round(b)
	b.Activated:Connect(function() callback(b) end)
	return b
end
local function paint(b, name, on)
	b.Text = name .. (on and ": ON" or ": OFF")
	b.BackgroundColor3 = on and ACCENT or CARD
	b.BackgroundTransparency = on and 0.2 or 0.84
end

-- menyuni yig'ish va surish
local bubble = make("TextButton", {Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 10, 0, 60),
	BackgroundColor3 = DARK, TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 22,
	Text = "A", Visible = false}, gui)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, bubble)
local TweenService = game:GetService("TweenService")
local scale = make("UIScale", {}, main)
local function openMenu()
	bubble.Visible, main.Visible = false, true
	scale.Scale = 0.3
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Scale = 1}):Play()
end
mini.Activated:Connect(function()
	bubble.Position = main.Position
	main.Visible, bubble.Visible = false, true
end)
-- tugmachani surish yoki bosib ochish
bubble.InputBegan:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	local from, pos, moved = i.Position, bubble.Position, false
	local move = UIS.InputChanged:Connect(function(m)
		if m == i or m.UserInputType == Enum.UserInputType.MouseMovement then
			local d = m.Position - from
			if d.Magnitude > 8 then moved = true end
			if moved then
				bubble.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X, pos.Y.Scale, pos.Y.Offset + d.Y)
			end
		end
	end)
	local done
	done = i.Changed:Connect(function()
		if i.UserInputState == Enum.UserInputState.End then
			move:Disconnect()
			done:Disconnect()
			if moved then main.Position = bubble.Position else openMenu() end
		end
	end)
end)
local dragStart, startPos
title.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		dragStart, startPos = i.Position, main.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then dragStart = nil end
		end)
	end
end)
UIS.InputChanged:Connect(function(i)
	if dragStart and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
		local d = i.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

-- FPS
local frames, last = 0, os.clock()
RunService.RenderStepped:Connect(function()
	frames += 1
	local now = os.clock()
	if now - last >= 1 then
		title.Text = "Menu | FPS: " .. math.floor(frames / (now - last) + 0.5)
		frames, last = 0, now
	end
end)

local function humanoid()
	return player.Character and player.Character:FindFirstChildOfClass("Humanoid")
end
local function hrp()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end

-- Fly
local flyConn, bv, bg
local flyBtn
local function stopFly()
	if flyConn then flyConn:Disconnect() flyConn = nil end
	if bv then bv:Destroy() bv = nil end
	if bg then bg:Destroy() bg = nil end
	local h = humanoid()
	if h then h.PlatformStand = false end
	paint(flyBtn, "Fly", false)
end
flyBtn = button("Fly: OFF", function(b)
	if flyConn then stopFly() return end
	local r, h = hrp(), humanoid()
	if not (r and h) then return end
	h.PlatformStand = true
	bv = make("BodyVelocity", {MaxForce = Vector3.one * 1e9, Velocity = Vector3.zero}, r)
	bg = make("BodyGyro", {MaxTorque = Vector3.one * 1e9, P = 1e4}, r)
	flyConn = RunService.RenderStepped:Connect(function()
		local cf = workspace.CurrentCamera.CFrame
		local flat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		if flat.Magnitude > 0 then
			bv.Velocity = (cf.LookVector * h.MoveDirection:Dot(flat.Unit)
				+ cf.RightVector * h.MoveDirection:Dot(cf.RightVector)) * 60
		end
		bg.CFrame = cf
	end)
	paint(b, "Fly", true)
end)

-- Noclip
local noclip, changed = false, {}
local noclipBtn = button("Noclip: OFF", function(b)
	noclip = not noclip
	paint(b, "Noclip", noclip)
	if not noclip then
		for part in pairs(changed) do part.CanCollide = true end
		changed = {}
	end
end)
RunService.Stepped:Connect(function()
	if noclip and gui.Parent and player.Character then
		for _, p in ipairs(player.Character:GetDescendants()) do
			if p:IsA("BasePart") and p.CanCollide then
				changed[p] = true
				p.CanCollide = false
			end
		end
	end
end)

-- Cheksiz sakrash
local infJump = false
button("Cheksiz sakrash: OFF", function(b)
	infJump = not infJump
	paint(b, "Cheksiz sakrash", infJump)
end)
UIS.JumpRequest:Connect(function()
	local h = humanoid()
	if infJump and gui.Parent and h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

local speedBtn = button("Speed: 16", function(b)
	local h = humanoid()
	if not h then return end
	h.WalkSpeed = h.WalkSpeed >= 80 and 16 or 80
	b.Text = "Speed: " .. h.WalkSpeed
end)

local index = 0
button("Teleport: keyingi o'yinchi", function(b)
	local others = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			table.insert(others, p)
		end
	end
	if #others == 0 or not hrp() then return end
	index = index % #others + 1
	local t = others[index]
	player.Character:PivotTo(t.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
	b.Text = "TP: " .. t.DisplayName
end)

-- Gear rasmlari (executor faylga yozib yuklaydi)
local ICONS = {
	["Speed Coil"] = [[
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]],
	["Gravity Coil"] = [[
iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAYFBMVEWglfNrYeRuZOZuZOV5b+mEeev///9aWq2qqv//AP+qVf8/
P79/f38+Pvh/P79/AH9/P/+Ee+yPhvAAAH8A///b0P8AAABwZuzPxf7Fu/1nXeR+fv6yqPgAAP9VVf5vZek9B5HqAAAAIHRSTlP8
HZ5f9voBAwMBAwQCBQQCBLuvAgH/APr+/vsC/QEDz/6wW/EAAAmOSURBVHja7VoNc9u4DiSpD9tJ2vt470mRKJL//18esABotVc5
lu2kM2/suWkvdmougd0FQMoNv/nlngCeAJ4AngCeAJ4AngCeAP7vAJzSKf0+ADli8cP33P8OADHTH977iB/ilwOg5ZtQRnqF0HgO
x9cCyIMP4/kVCEL8SgBxaMZx7pxbFufcOANC6r8MQOb1R/eur8m1BKFBXr4AwCnFntZvp/eJt++WCRDGsfgP03A/gBeRHrGP1neF
lg1z6xhCNzOCnD4VADZI0mvG2WFJejEZRobgRqQhfiIAll4D6Y0dLTiPjWc0QSEs9Bdx8fBpAER62DYFYAml0Q8AoV0oJx8Rwd1N
/ZmVR9ybOAC0XbLjlyQQWBVOiPApACD91qRHAFR6B7jgISAsiiA+HABJT9cX6blpQsA5CLwakR/OMAmC+McjASSRnh8hvW6ex5n2
6mi7Syc5p48JoC/kjYhBOG2p8RYAB5Ve4BA7sX7m4Ep6ABiZoq1kIWwlwd1CvVeTnkg/MJaFl6E/35eWl/tvBILc2C81w58PAhBF
Y3XbTDsf+H/5PcfSIwSv2HFMnAVCQJ9sENHtTv8AfUnVM+l5xUJJ4SCciS88WPiz4vv0AACZ1meHqdLjWPiBA02LoCMw+0FPlEFV
B6CHfCcAajfZeljcJj3aLaSHFHAsmmo/wZhI/6JjpM0vG8WrAaT4fRDpkbCWv+aWpEeh5YBzEEhuUwnUDvpqP0EKIRC4/zk/9Pdw
gKOXIb2RM9qOBcF2LD1mHcGamI9+UNoBwauwlv7R3982dHgdAAq914aTv5xqfsMFmKU3I+LEi+m9oyWPWRGgNA7fEDtPH2yVg6sA
cG0pajhMqEC0Y+aL9meuux2/PxZqAoGgLHAkkx6Fv7/DilOMIj2pehKAQSJAdFfpEQuJBCmRUXKiJpEeaJAu1GN3lfWEdu6q9CZm
XfG+MACaAFR6i5AgivSqAx9RuW7vB0h6xyH8JD0uOWMQ8ylVeiBBOloRoF8kB/Yf9cUXAbwdID2RPnn8DOkBwtmJ/Umlx1ovUqni
oPDojePtTalJr4j05MV5X94hMzF5lR7qEP/E0kuepefUDW4EwPX8LD1mW5Xe2C1r6UVpDem9btSYUxUywfp0W1d8Wklvxl5W0kPL
S98O6b1F2rVHcBY0PxzzoyQOSci3AIgyav4gvWzSKwG7nwCAgCUQvzrw9+p/Tuwo7weQUixwmCq9mVXtFYAXBAuoAbfhpLcTiC8L
RoE0jRaTnQB8EGktGPWY91L1mIRtQD/ORXliFnKSY0R0Jmk9soUAWWn2zwVZOETe1nLCaa9r6ZHh9RD/otKLHDLUyeksPSoBgStn
dzkEbsv7eNZ1s9Bwem9bgsDdnmp/8IqgSk87heksPYSJWXBxNHJbE48avRdf76r0wDsqc1GJD6XRAhaCyd6gbbyWUfjLJWIPAA3A
36h6jQJA3aVOgJfkJhsImIkqvaPQHkmQEPTJN+1HLHC/rL6+7tQniQA3INxZTZ1UoDQMWhARc2oYjPbTWXrcQHYGeAcAtjFY7uj7
yHbksGb5WXr5UMbuLD30q4skQXiXe2XBuM0CtzX0EoASYm90KAHO1GIBCk2MlSoivZiAm7zgHALwQmeHvBcAAS+kcDT2Eo2hSq+T
mFbp6eilddtNk00BKTbBiRLTnhQMmvfA5502dPgE6bWyQ8Q0Gu9abJmULydFNQSYChb5/bQHgDBfhkxEsUqv4CyMd0hmYzVPuq+Y
svGQecf+aHS+UBA+isAQT7xmlV4DJtq4W0Ogb2gj8mOMAH/XdFwBNPqd+A5dUaRXiX/eMq+YehnEeDYLp1wdhUnQ35AC27SxMPGA
wKqcbNyNbyy9SdyHCJMrTaQjNkFtjaabKoD2Szj1w4qFnMZjz9GpWY9CESUm7Eg6WNgfO7AP5SILNyMg2o9SmVHUgvF6XmU9S9EF
MbkHx/jO5gBh4Byv8NHBZkH6NYCzE1Y4SwjYBIaUH6Q3mvQwlsAc+I1WTg5yuWxFWwAs6smkZDmoIdAkvFoZXpTq1p0xAj64LIHQ
t2VPCtbFiA2VxK8lBVPHH2FluC9D1HG4Si9DehKDElRDZasi/7Ic95nSPnEFelHLH5nXAddBUbeshV6sSo9FAJiVQQgxNOM0CTLc
dUp2VBYKdy0jhQNK2+jNcLXwV+nRMhnS86XQTzg56FC/RhsSr+6I1iQ4e1FphPgaApn9qv9JTjjUMQT2X+la5exwlxUPWgDO064M
GU6/KEecfLna+/xLehq/EaMsDkti3teUvklTOoYsh21F7Q09Shy0/bMkJekETHqxAqB3O0zSu9tysXwM36lWgNrxxpX0Gk7uN+kg
GAEL7qD2a7NdM/Q7AVir0UoOaseLrKecDrFYawKT19ZHYsDjS5hgpNk39PKUo72T0bHy7rUf1k3/CEHlVWvSJJbeCdqvh3YOtcwS
f8tsWHWA75cyW93nXPhhT76WXRzMkPRwMMm/eIgxXr4225qOe9iflaC19JiHSWqOSI/HJB6mWfuYZyfc2Y3bbdh147l4URu4NR/S
m7exQ47/rOYs0hjgiGIlPdd9NJZ/BABBb3kj4Txtd9KTB35MADHpZGTlu8F/Sa8Z7rs9V+ktNlQcVu0epBdVeovcE/nCzG+D3qCX
6/Z/AUA6mRtqCKzdq9Lrvc2C5A6h9rEe0nu9cv0Lh1RH6XV4w7FO2zYV9Cy9iPaQ/ytyRcdoD+uLpbsAxGpGWsmq9EaRHtXM0uGg
iKTXsvRgjN8+lt6V54RZTxtDo3z6hfQ6ll43SdWT3nzXMzQXAViT7+yA4SfpeeveZ5He0urQ+igA1X3qXGMXNiq97wpgt/SuPivO
Zx5y0s1xpyo9Zb5Jz19L/WsBiBtp2YcSTivp0cLtX5R4krxI7z9yRfNAAMbDevhnszJa0NkOkRs7hYvDowFUJYz6IETEaOjggCQ9
Z834PuntACDEJ0cuchdKNAys/Vr1eDzJt+z82hsTqzlyG/vnS2pKi8YIV+UT9JA+E4D6nzyG0OBIeCW9dvtS+mEAjAYotXw3W7hP
KSa9cIv09gFIfdKbSByXFzsxik3gfvO+/V91bRdx+MW3ky609aEBpXx/5/pX3ht6vZ3kSwPwgYbdQybp3bv8lVe39kzOSnrD/Uvv
ubyOwxueFlxMeltHTp8FYMBpE54Y6657Su/RADDd+LP0DsOXA8BjsjrqPXD9Xc+QvEXrFoffA2AYTo+R3u0APuH1BPAE8ATwBPAE
8ATwBPAE8ATwD856OJaRVPJUAAAAAElFTkSuQmCC]],
	["Teleport"] = [[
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]],
	["AK-47"] = [[
iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAYFBMVEWuXh1bW12vXyiwXyejXCxFR09SS0v8egH/AAA9PT1+eQZI
R06qVVV/Hx+/Pz//qlX//wAnJ2Q9RlJ7VDv///8AAP8/T08+RlI/R1HFay0AAABGSFCuXie2YilUVFRGRlEjFdRUAAAAIHRSTlMQ
FKpT5aXiAwEEBGkDAwQDAQj0/gEBEEG5/wD+/v0EQpb/CBYAAAOMSURBVHja7Zlrd6MgEIYHNd5i0qTbvVHR//8vFzAocotUas6e
M/Otp4R5mHkdGAD6YgMEQAAEQAAEQAAEQAAEQAAEQAAEQAAEQAAEQAAEQAAEQID/C2BQts8p4TOQ/zICDRknI82+CIgpvgJAPpWR
Pe5pyWcoKXkdwInPcIoAeAivGTQA/pfPSHKARQMzQHNkBGbpjeMMMAYseQSWwG+ysqygsu04gM8/zyT1ABg2ArSRAEWRuUwLwQNg
Ux2AK6U/IwGYy/qWKBuIrANk+CXqWQCghk4y5JEAvW3sh3ssoYMPoL2K/1SQ8QXFRsAF8O4cO3oA2msrly688+kOBhBpl95l6oQd
CDCnPeuV9zQAfeGrWeBOO9Nn2Q/Al1M9OQ8YaV9ZCoAehou9b80AnZn2bwCgdTACRtoPBaipnfZdAM5KGIrADQqv8xVAuVhoO8wd
BhAQ4RvNwgD8IxbfcamtKADwHn0qBpoHAQph5/H3gsnmz9oIxYkfXghcwLYwAAQBxIrFdrokimXq96Ox/OiWRQBwFfYsCJDl/Byh
UbJ8aOU5tbmbIaCERAPQ2yWgQu4ehFC1PC2abuh5ZwgkgF+FbHLPU6iP4RmofAc2ddSKAvCpULlv5T61kgCsDng7QvAAcKmQu8+V
e3qhKwlom9jOEMiJXCp8rL5r1TiXBOZD9tdDMK3EUiFjhXB/nf34JMCXO+4KAVCHCrn7fOXekICeAfrRlHtCAFaAlftO3zzWEgAt
Ao4vMSoECmCeX7k3h3kk4Gyd4lMwq3AqeqZ7SwJgt1pfDcFjqkmFk/u6czUpPgnsDQEsK5zct659y5TAhT4LQRMJIHIsvrsWPKM0
CRRQm+3uaPVcH0McQC3Kvdhx3GZI4M155bAOAb1HX9NBG+hTQxLg8bZCcCIbhTjPVVf+QUIC6szKmON4Saxi9FnetxFsu6SqAVTH
woru5rj2sW8xSrJJidtvyaa+xaoCXh2K7r9JB9BeJUPR/82dv7ELsmx+m4QRoJ08wGaeDmNwEZyf6yDqovLW1f5/3l0E6jIu3YNF
5f9BY1UD7TLskBcT4iQgBz7ZDA6C8okO0r6YEFLaXwI59NHKIODV6MgUyJKoE5zuTytB6ggMelE+08R1IJJgpBv61PTPdoog+Wa0
/WFHbkynJuV2HEtwFun/jqfbiK9heCnAfXtjgM/3CIAACIAACIAACIAACPBygH+FFmCRwzek7AAAAABJRU5ErkJggg==]],
	["Radio"] = [[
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]],
}
local function decode(data)
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local out, buf, bits = {}, 0, 0
	for c in data:gmatch("[%w%+/]") do
		buf = buf * 64 + chars:find(c, 1, true) - 1
		bits += 6
		if bits >= 8 then
			bits -= 8
			table.insert(out, string.char(math.floor(buf / 2 ^ bits)))
			buf = buf % 2 ^ bits
		end
	end
	return table.concat(out)
end
local function icon(name)
	local ok, asset = pcall(function()
		local file = "amirov4_" .. name:gsub(" ", "_") .. ".png"
		writefile(file, decode(ICONS[name]))
		return getcustomasset(file)
	end)
	return ok and asset or ""
end

local function weld(handle, size, offset, color, shape)
	local p = make("Part", {Size = size, Color = color, Material = Enum.Material.Metal,
		CanCollide = false, Massless = true}, nil)
	if shape then p.Shape = shape end
	p.CFrame = handle.CFrame * offset
	make("WeldConstraint", {Part0 = handle, Part1 = p}, p)
	p.Parent = handle.Parent
end
local function boombox(handle)
	local gold, black = Color3.fromRGB(212, 170, 60), Color3.fromRGB(30, 25, 20)
	handle.Size, handle.Color, handle.Material = Vector3.new(1.8, 0.15, 0.2), gold, Enum.Material.Metal
	for _, x in ipairs({-0.82, 0.82}) do
		weld(handle, Vector3.new(0.16, 0.5, 0.2), CFrame.new(x, -0.3, 0), gold)
	end
	weld(handle, Vector3.new(2.8, 1.4, 0.7), CFrame.new(0, -1.2, 0), gold)
	for _, z in ipairs({-0.37, 0.37}) do
		weld(handle, Vector3.new(2.6, 0.3, 0.06), CFrame.new(0, -0.7, z), black)
		weld(handle, Vector3.new(0.4, 0.8, 0.06), CFrame.new(0, -1.35, z), black)
		for _, x in ipairs({-0.8, 0.8}) do
			local at = CFrame.new(x, -1.35, z)
			weld(handle, Vector3.new(0.08, 0.9, 0.9), at * CFrame.Angles(0, math.rad(90), 0), black, Enum.PartType.Cylinder)
			for _, a in ipairs({45, -45}) do
				weld(handle, Vector3.new(0.8, 0.1, 0.12), at * CFrame.Angles(0, 0, math.rad(a)), gold)
			end
		end
	end
end

-- Gearlar (lokal)
local function spring(handle, color)
	handle.Transparency = 1
	local function point(i)
		local a = i / 14 * math.pi * 2
		return Vector3.new(math.cos(a) * 0.7, math.sin(a) * 0.7, -0.4 + i / 70 * 2.2)
	end
	for i = 0, 69 do
		local p1, p2 = point(i), point(i + 1)
		weld(handle, Vector3.new(0.13, 0.13, (p2 - p1).Magnitude + 0.05), CFrame.lookAt((p1 + p2) / 2, p2), color)
	end
end

-- radio yelkada turadi, qo'l ko'tariladi
local function shoulderRadio()
	local char = player.Character
	local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	if not torso then return nil end
	local folder = make("Folder", {Name = "Boombox"}, char)
	local base = make("Part", {CanCollide = false, Massless = true}, nil)
	base.CFrame = torso.CFrame * CFrame.new(1.35, 2.8, 0) * CFrame.Angles(0, math.rad(90), 0)
	base.Parent = folder
	boombox(base)
	make("WeldConstraint", {Part0 = torso, Part1 = base}, base)
	local function joint(n)
		local j = char:FindFirstChild(n, true)
		return j and j:IsA("Motor6D") and j or nil
	end
	local pose = RunService.Stepped:Connect(function()
		local r15, elbow, r6 = joint("RightShoulder"), joint("RightElbow"), joint("Right Shoulder")
		if r15 then r15.Transform = CFrame.Angles(math.rad(80), 0, math.rad(10)) end
		if elbow then elbow.Transform = CFrame.Angles(math.rad(100), 0, 0) end
		if r6 then r6.Transform = CFrame.Angles(0, 0, math.rad(155)) end
	end)
	return function()
		pose:Disconnect()
		folder:Destroy()
	end
end

local function teleporter(handle)
	handle.Transparency = 1
	local dark, cyan = Color3.fromRGB(35, 40, 55), Color3.fromRGB(0, 200, 255)
	weld(handle, Vector3.new(0.35, 0.35, 1.2), CFrame.new(0, 0, -0.1), dark)
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		weld(handle, Vector3.new(0.18, 0.3, 0.18), CFrame.new(math.cos(a) * 0.55, math.sin(a) * 0.55, -1.2)
			* CFrame.Angles(0, 0, a), cyan)
	end
	weld(handle, Vector3.new(0.4, 0.4, 0.4), CFrame.new(0, 0, -1.2), cyan, Enum.PartType.Ball)
end

local function rifle(tool, handle)
	local metal, wood = Color3.fromRGB(55, 57, 62), Color3.fromRGB(140, 75, 35)
	handle.Size, handle.Color, handle.Material = Vector3.new(0.25, 0.7, 0.3), wood, Enum.Material.Wood
	local function at(size, y, z, color, angle)
		weld(handle, size, CFrame.new(0, y, z) * CFrame.Angles(math.rad(angle or 0), 0, 0), color)
	end
	at(Vector3.new(0.35, 0.45, 1.8), 0.5, -0.3, metal)
	at(Vector3.new(0.3, 0.45, 1.2), 0.3, 1.15, wood, 12)
	at(Vector3.new(0.38, 0.4, 0.8), 0.5, -1.6, wood)
	at(Vector3.new(0.14, 0.14, 1.2), 0.55, -2.5, metal)
	at(Vector3.new(0.08, 0.3, 0.1), 0.75, -3.0, metal)
	at(Vector3.new(0.28, 0.6, 0.4), 0.05, -0.75, metal, 15)
	at(Vector3.new(0.28, 0.55, 0.4), -0.4, -0.95, metal, 35)

	-- o'q faqat effekt: hech kimga zarar bermaydi
	local shot = make("Sound", {SoundId = "rbxasset://sounds/clickfast.wav", Volume = 2, PlaybackSpeed = 0.6}, handle)
	local ammo, firing, busy = 30, false, false
	local hud = make("TextLabel", {Size = UDim2.new(0, 110, 0, 30), Position = UDim2.new(1, -130, 0.45, 0),
		BackgroundColor3 = DARK, TextColor3 = WHITE, TextSize = 16, Text = "AK: 30/30", Visible = false}, gui)
	round(hud)
	local mouse = player:GetMouse()
	local function flash(size, cf, color)
		local p = make("Part", {Size = size, CFrame = cf, Color = color, Material = Enum.Material.Neon,
			Anchored = true, CanCollide = false, CanQuery = false}, workspace)
		game:GetService("Debris"):AddItem(p, 0.06)
	end
	tool.Equipped:Connect(function() hud.Visible = true end)
	tool.Unequipped:Connect(function() hud.Visible = false firing = false end)
	tool.Deactivated:Connect(function() firing = false end)
	tool.Activated:Connect(function()
		firing = true
		if busy then return end
		busy = true
		repeat
			local muzzle = (handle.CFrame * CFrame.new(0, 0.55, -3.1)).Position
			local target = mouse.Hit.Position
			local dist = (target - muzzle).Magnitude
			flash(Vector3.new(0.08, 0.08, dist), CFrame.lookAt(muzzle:Lerp(target, 0.5), target), Color3.fromRGB(255, 220, 90))
			flash(Vector3.new(0.5, 0.5, 0.5), CFrame.new(muzzle), Color3.fromRGB(255, 150, 30))
			shot:Play()
			ammo -= 1
			hud.Text = "AK: " .. ammo .. "/30"
			if ammo <= 0 then
				hud.Text = "Qayta o'qlash..."
				task.wait(2)
				ammo = 30
				hud.Text = "AK: 30/30"
			end
			task.wait(0.1)
		until not firing or handle.Parent ~= tool
		busy = false
	end)
end

local function gear(name, color, size, onEquip, onUnequip, onUse)
	local bp = player:FindFirstChildOfClass("Backpack")
	local char = player.Character
	if not bp or bp:FindFirstChild(name) or (char and char:FindFirstChild(name)) then return end
	local tool = make("Tool", {Name = name}, nil)
	tool.TextureId = icon(name)
	if name == "Radio" then
		tool.RequiresHandle = false
		local remove
		tool.Equipped:Connect(function() remove = shoulderRadio() end)
		tool.Unequipped:Connect(function()
			if remove then remove() remove = nil end
		end)
	else
		local handle = make("Part", {Name = "Handle", Size = size, Color = color, Material = Enum.Material.Neon,
			CanCollide = false, Massless = true}, tool)
		if name:find("Coil") then spring(handle, color) end
		if name == "Teleport" then teleporter(handle) end
		if name == "AK-47" then rifle(tool, handle) end
	end
	if onEquip then tool.Equipped:Connect(onEquip) end
	if onUnequip then tool.Unequipped:Connect(onUnequip) end
	if onUse then tool.Activated:Connect(onUse) end
	tool.Parent = bp
end

button("🎒 Gearlarni olish", function(b)
	local oldSpeed, oldJump
	gear("Speed Coil", Color3.fromRGB(20, 200, 120), Vector3.new(1, 1, 1), function()
		local h = humanoid()
		if h then oldSpeed = h.WalkSpeed h.WalkSpeed = 60 end
	end, function()
		local h = humanoid()
		if h and oldSpeed then h.WalkSpeed = oldSpeed end
	end)
	gear("Gravity Coil", Color3.fromRGB(110, 100, 230), Vector3.new(1, 1, 1), function()
		local h = humanoid()
		if h then
			oldJump = {h.UseJumpPower, h.JumpPower}
			h.UseJumpPower, h.JumpPower = true, 120
		end
	end, function()
		local h = humanoid()
		if h and oldJump then h.UseJumpPower, h.JumpPower = table.unpack(oldJump) end
	end)
	gear("Teleport", Color3.fromRGB(180, 0, 255), Vector3.new(0.4, 0.4, 3), nil, nil, function()
		local r = hrp()
		if r then player.Character:PivotTo(r.CFrame + r.CFrame.LookVector * 25) end
	end)
	gear("AK-47", Color3.fromRGB(140, 75, 35), Vector3.new(0.25, 0.7, 0.3))
	b.Text = "✅ Gearlar inventarda"
end)

player.CharacterAdded:Connect(function()
	stopFly()
	changed = {}
	speedBtn.Text = "Speed: 16"
end)

-- Pastki yozuv: avatar + muallif
local footer = make("Frame", {Size = UDim2.new(1, -12, 0, 40), Position = UDim2.new(0, 6, 1, -46),
	BackgroundColor3 = CARD}, main)
round(footer)
local avatar = make("ImageLabel", {Size = UDim2.new(0, 34, 0, 34), Position = UDim2.new(0, 4, 0, 3),
	BackgroundColor3 = ACCENT}, footer)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, avatar)
make("TextLabel", {Size = UDim2.new(1, -48, 1, 0), Position = UDim2.new(0, 46, 0, 0),
	BackgroundTransparency = 1, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left, Text = "made by AMIROV"}, footer)
task.spawn(function()
	local ok, img = pcall(Players.GetUserThumbnailAsync, Players, player.UserId,
		Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	if ok then avatar.Image = img end
end)
list:GetPropertyChangedSignal("Visible"):Connect(function() footer.Visible = list.Visible end)

-- Radio (ovozni faqat siz eshitasiz)
local sound = make("Sound", {Volume = 1, Looped = true}, game:GetService("SoundService"))
local radio = make("Frame", {Size = UDim2.new(0, 250, 0, 150), Position = UDim2.new(0.5, -125, 0.5, -75),
	BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.3, Visible = false}, gui)
round(radio)
local info = make("TextLabel", {Size = UDim2.new(1, -16, 0, 72), Position = UDim2.new(0, 8, 0, 4),
	BackgroundTransparency = 1, TextColor3 = WHITE, TextSize = 13, TextWrapped = true,
	Text = "Musiqa ID raqamini yozing. To'xtatish uchun bo'sh qoldirib Play bosing."}, radio)
local box = make("TextBox", {Size = UDim2.new(1, -16, 0, 30), Position = UDim2.new(0, 8, 0, 78),
	BackgroundColor3 = DARK, TextColor3 = WHITE, PlaceholderText = "ID", Text = "", TextSize = 17}, radio)
local play = make("TextButton", {Size = UDim2.new(1, -60, 0, 30), Position = UDim2.new(0, 30, 0, 114),
	BackgroundColor3 = ACCENT, TextColor3 = WHITE, TextSize = 15, Text = "Play!"}, radio)
round(play)
play.Activated:Connect(function()
	local id = box.Text:match("%d+")
	sound:Stop()
	if not id then return end
	sound.SoundId = "rbxassetid://" .. id
	sound:Play()
	info.Text = "Yuklanmoqda..."
	task.delay(4, function()
		info.Text = sound.IsLoaded and "Ijro etilmoqda: " .. id or "Bu ID ishlamadi, boshqasini sinang."
	end)
end)

button("📻 Radio olish", function(b)
	gear("Radio", Color3.fromRGB(255, 170, 0), Vector3.new(1.5, 1, 0.5),
		function() radio.Visible = true end,
		function() radio.Visible = false end)
	b.Text = "✅ Radio inventarda"
end)
gui.Destroying:Connect(function() sound:Destroy() end)

-- Yoqib-o'chiriladigan funksiyalar
local resets = {}
local function toggle(name, start)
	local undo
	local b = button(name .. ": OFF", function(b)
		if undo then
			undo()
			undo = nil
		else
			undo = start()
		end
		paint(b, name, undo ~= nil)
	end)
	table.insert(resets, function()
		if undo then pcall(undo) undo = nil paint(b, name, false) end
	end)
end
local function prop(name, getObj, key, value)
	toggle(name, function()
		local o = getObj()
		if not o then return nil end
		local old = o[key]
		o[key] = value
		return function() o[key] = old end
	end)
end
local function effect(name, class, props)
	toggle(name, function()
		local o
		if class == "ColorCorrectionEffect" or class == "BlurEffect" then
			o = make(class, props, Lighting)
		else
			local r = hrp()
			if not r then return nil end
			o = make(class, props, r)
		end
		return function() o:Destroy() end
	end)
end
local function cam() return workspace.CurrentCamera end
local function ws() return workspace end
local function light() return Lighting end
local function me() return player end

effect("Uchqunlar", "Sparkles", {})
effect("Olov", "Fire", {})
effect("Tutun", "Smoke", {Opacity = 0.2})
effect("Neon chiroq", "PointLight", {Range = 30, Brightness = 3, Color = ACCENT})
effect("Aylanish", "BodyAngularVelocity", {MaxTorque = Vector3.new(0, 1e9, 0), AngularVelocity = Vector3.new(0, 15, 0)})

button("O'tirish", function()
	local h = humanoid()
	if h then h.Sit = true end
end)
local savedCF
button("📍 Joyni saqlash", function(b)
	local r = hrp()
	if r then savedCF = r.CFrame b.Text = "📍 Saqlandi" end
end)
button("↩ Saqlangan joyga", function()
	if savedCF and hrp() then player.Character:PivotTo(savedCF) end
end)
button("🔄 Qayta tug'ilish", function()
	local h = humanoid()
	if h then h.Health = 0 end
end)

local function resetAll()
	for _, f in ipairs(resets) do f() end
	radio.Visible = false
end
button("❌ Effektlarni o'chirish", resetAll)
player.CharacterAdded:Connect(resetAll)

-- Headless va Korblox ko'rinishi (faqat sizda ko'rinadi)
local function hide(parts)
	local old = {}
	for _, p in ipairs(parts) do
		old[p] = p.Transparency
		p.Transparency = 1
	end
	return function()
		for p, t in pairs(old) do p.Transparency = t end
	end
end
toggle("Headless", function()
	local head = player.Character and player.Character:FindFirstChild("Head")
	if not head then return nil end
	local parts = {head}
	for _, d in ipairs(head:GetDescendants()) do
		if d:IsA("Decal") then table.insert(parts, d) end
	end
	return hide(parts)
end)
local function simpleKorblox()
	local char = player.Character
	if not char then return nil end
	local parts, top = {}, nil
	for _, n in ipairs({"Right Leg", "RightUpperLeg", "RightLowerLeg", "RightFoot"}) do
		local p = char:FindFirstChild(n)
		if p then
			table.insert(parts, p)
			top = top or p
		end
	end
	if not top then return nil end
	local folder = make("Folder", {Name = "Korblox"}, char)
	local start = top.CFrame * CFrame.new(0, top.Size.Y / 2, 0)
	local function piece(size, y, color, round_)
		local p = make("Part", {Size = size, Color = color, Material = Enum.Material.SmoothPlastic,
			CanCollide = false, Massless = true}, nil)
		if round_ then
			p.Shape = Enum.PartType.Cylinder
			p.CFrame = start * CFrame.new(0, -y, 0) * CFrame.Angles(0, 0, math.rad(90))
		else
			p.CFrame = start * CFrame.new(0, -y, 0)
		end
		make("WeldConstraint", {Part0 = top, Part1 = p}, p)
		p.Parent = folder
	end
	local black, teal = Color3.fromRGB(17, 17, 19), Color3.fromRGB(45, 105, 110)
	piece(Vector3.new(0.35, 0.8, 0.8), 0.18, black, true)
	piece(Vector3.new(0.28, 0.9, 0.9), 0.48, black, true)
	-- pastga qarab ingichkalashadigan tig'
	for i = 0, 11 do
		local t = i / 11
		local w = 0.42 - 0.34 * t
		piece(Vector3.new(w, 0.11, w), 0.65 + i * 0.1, black:Lerp(teal, t * t))
	end
	local restore = hide(parts)
	return function()
		restore()
		folder:Destroy()
	end
end

toggle("Korblox", function()
	local char = player.Character
	if not char then return nil end
	local ok, model = pcall(function()
		local d = Instance.new("HumanoidDescription")
		d.RightLeg = 139607718 -- Korblox Deathspeaker Right Leg
		return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	end)
	local upper = ok and model:FindFirstChild("RightUpperLeg")
	local hip = char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg")
	if not (upper and hip) then return simpleKorblox() end
	local folder = make("Folder", {Name = "Korblox"}, char)
	local parts = {}
	local from = upper.CFrame * CFrame.new(0, upper.Size.Y / 2, 0)
	local to = hip.CFrame * CFrame.new(0, hip.Size.Y / 2, 0)
	for _, n in ipairs({"RightUpperLeg", "RightLowerLeg", "RightFoot"}) do
		local target = char:FindFirstChild(n)
		if target then table.insert(parts, target) end
		local src = model:FindFirstChild(n)
		if src then
			local p = src:Clone()
			for _, c in ipairs(p:GetChildren()) do
				if c:IsA("JointInstance") or c:IsA("WrapTarget") then c:Destroy() end
			end
			p.CanCollide, p.Massless, p.Anchored = false, true, false
			p.CFrame = target and target.CFrame or to * from:ToObjectSpace(src.CFrame)
			p.Parent = folder
			make("WeldConstraint", {Part0 = target or hip, Part1 = p}, p)
		end
	end
	if #parts == 0 then parts = {hip} end
	model:Destroy()
	local restore = hide(parts)
	return function()
		restore()
		folder:Destroy()
	end
end)

-- Username bo'yicha avatarni oldingizda chiqarish
local view = make("Frame", {Size = UDim2.new(0, 220, 0, 112), Position = UDim2.new(0.5, -110, 0, 60),
	BackgroundColor3 = DARK, Visible = false}, gui)
round(view)
local nameBox = make("TextBox", {Size = UDim2.new(1, -46, 0, 30), Position = UDim2.new(0, 6, 0, 6),
	BackgroundColor3 = CARD, TextColor3 = WHITE, PlaceholderText = "Username", Text = "",
	TextSize = 14, ClearTextOnFocus = false}, view)
local function viewButton(text, size, pos)
	local b = make("TextButton", {Size = size, Position = pos, BackgroundColor3 = ACCENT,
		TextColor3 = WHITE, Text = text, TextSize = 14}, view)
	round(b)
	return b
end
local close = viewButton("X", UDim2.new(0, 30, 0, 30), UDim2.new(1, -36, 0, 6))
local show = viewButton("Chaqirish", UDim2.new(1, -12, 0, 30), UDim2.new(0, 6, 0, 42))
local remove = viewButton("Avatarni o'chirish", UDim2.new(1, -12, 0, 30), UDim2.new(0, 6, 0, 76))
local clone
local function clearClone()
	if clone then clone:Destroy() clone = nil end
end
close.Activated:Connect(function() view.Visible = false end)
remove.Activated:Connect(clearClone)
gui.Destroying:Connect(clearClone)
show.Activated:Connect(function()
	local name = nameBox.Text:gsub("[%s@]", "")
	local r = hrp()
	if name == "" or not r then return end
	show.Text = "Qidirilmoqda..."
	local ok, model = pcall(function()
		local id = Players:GetUserIdFromNameAsync(name)
		local d = Players:GetHumanoidDescriptionFromUserId(id)
		return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
	end)
	if not ok then
		warn(model)
		show.Text = "Chiqmadi, qayta urining"
		return
	end
	clearClone()
	clone = model
	clone.Name = name
	local spot = (r.CFrame * CFrame.new(0, 0, -6)).Position
	clone:PivotTo(CFrame.lookAt(spot, Vector3.new(r.Position.X, spot.Y, r.Position.Z)))
	clone.HumanoidRootPart.Anchored = true
	clone.Parent = workspace
	show.Text = "Chaqirish"
end)
button("👤 Avatar chaqirish", function() view.Visible = true end)

print("AMIROV menu yuklandi")

-- Emote'lar (animatsiyani boshqalar ham ko'radi)
local track
local function stopEmote()
	if track then track:Stop() track = nil end
end
local function playId(id, loop)
	local h = humanoid()
	if not h then return end
	stopEmote()
	local anim = make("Animation", {AnimationId = "rbxassetid://" .. id}, nil)
	local ok, t = pcall(function() return h:LoadAnimation(anim) end)
	if ok then
		track = t
		t.Priority = Enum.AnimationPriority.Action
		t.Looped = loop
		t:Play()
	end
end
local function isR6()
	local h = humanoid()
	return h and h.RigType == Enum.HumanoidRigType.R6
end
local function playEmote(id, b, name)
	local h = humanoid()
	if not h then return end
	stopEmote()
	local ok, played, t = pcall(function() return h:PlayEmoteAndGetAnimTrackById(id) end)
	if ok and played then
		track = t
	else
		b.Text = "Bu o'yinda ishlamadi"
		task.delay(2, function() b.Text = name end)
	end
end
for _, e in ipairs({
	{"🕺 Moonwalk", 111378664166805}, {"🔥 Hakari Dance", 122147154162464},
	{"🐀 Rat Dance", 98603994713783}, {"🅻 Take The L", 124573621747512},
	{"🧵 Floss", 5917570207}, {"⭐ Popular", 71302743123422},
	{"🇧🇷 Brazil Groove", 104131847054135}, {"✨ KATSEYE Touch", 139021427684680},
	{"🟣 Gojo Floating", 103040723950430}, {"👑 Godly Aura", 76361248833307},
	{"😎 Aura Farm", 118853736905967}, {"🌪 Tornado", 82995540773684},
	{"🎸 DARE Gorillaz", 136648387080677},
}) do
	button(e[1], function(b) playEmote(e[2], b, e[1]) end)
end

-- katalogdagi istalgan emote: ID yozing
local emoteBox = make("TextBox", {Size = UDim2.new(1, -8, 0, 34), BackgroundColor3 = CARD,
	TextColor3 = WHITE, PlaceholderText = "Katalog emote ID", Text = "", TextSize = 14,
	ClearTextOnFocus = false, LayoutOrder = order + 1}, list)
order += 1
round(emoteBox)
button("▶ Emote ID ni o'ynatish", function(b)
	local h, id = humanoid(), tonumber(emoteBox.Text:match("%d+"))
	if not (h and id) then return end
	stopEmote()
	local ok, played, t = pcall(function() return h:PlayEmoteAndGetAnimTrackById(id) end)
	if ok and played then
		track = t
	else
		b.Text = "Bu emote ishlamadi"
		task.delay(2, function() b.Text = "▶ Emote ID ni o'ynatish" end)
	end
end)
button("■ Emote'ni to'xtatish", stopEmote)

-- Yurish animatsiyalari (faqat R15)
local function pack(name, ids)
	toggle(name, function()
		local char = player.Character
		local animate = char and char:FindFirstChild("Animate")
		if not animate or isR6() then return nil end
		local old = {}
		local function refresh()
			animate.Disabled = true
			local h = humanoid()
			if h then
				for _, t in ipairs(h:GetPlayingAnimationTracks()) do t:Stop() end
			end
			animate.Disabled = false
		end
		for folderName, id in pairs(ids) do
			local folder = animate:FindFirstChild(folderName)
			if folder then
				for _, a in ipairs(folder:GetChildren()) do
					if a:IsA("Animation") then
						old[a] = a.AnimationId
						a.AnimationId = "rbxassetid://" .. id
					end
				end
			end
		end
		refresh()
		return function()
			for a, id in pairs(old) do a.AnimationId = id end
			refresh()
		end
	end)
end
pack("Zombi yurish", {idle = 616158929, walk = 616168032, run = 616163682, jump = 616161997, fall = 616157476})
pack("Ninja yurish", {idle = 656117400, walk = 656121766, run = 656118852, jump = 656117878, fall = 656115606})
pack("Robot yurish", {idle = 616088211, walk = 616095330, run = 616091570, jump = 616090535, fall = 616087089})
pack("Superqahramon yurish", {idle = 616111295, walk = 616122287, run = 616117076, jump = 616115533, fall = 616108001})
pack("Stylish yurish", {idle = 616136790, walk = 616146177, run = 616140816, jump = 616139451, fall = 616134815})

-- Mashina: GAZ, TORMOZ va TUSHISH tugmalari
local stopCar
local function startCar()
	local r, h = hrp(), humanoid()
	if not (r and h) then return nil end
	local car = make("Folder", {Name = "Car"}, player.Character)
	local function part(size, offset, color, shape, material, class)
		local p = make(class or "Part", {Size = size, Color = color, Material = material or Enum.Material.SmoothPlastic,
			CanCollide = false, Massless = true}, nil)
		if shape then p.Shape = shape end
		p.CFrame = r.CFrame * offset
		make("WeldConstraint", {Part0 = r, Part1 = p}, p)
		p.Parent = car
		return p
	end
	local paintC, black = Color3.fromRGB(190, 15, 30), Color3.fromRGB(15, 15, 18)
	local silver, glass = Color3.fromRGB(200, 205, 215), Color3.fromRGB(130, 190, 240)
	local turn = CFrame.Angles(0, math.pi, 0)
	part(Vector3.new(4.6, 0.3, 8), CFrame.new(0, -2.35, 0), black)
	for _, x in ipairs({-2.15, 2.15}) do
		part(Vector3.new(0.35, 1, 3), CFrame.new(x, -1.7, 0), paintC).Reflectance = 0.25
		for _, z in ipairs({-2.7, 2.7}) do
			local side = x > 0 and 1 or -1
			part(Vector3.new(0.8, 1.8, 1.8), CFrame.new(x + side * 0.2, -2.2, z), black, Enum.PartType.Cylinder)
			part(Vector3.new(0.85, 1.1, 1.1), CFrame.new(x + side * 0.22, -2.2, z), silver, Enum.PartType.Cylinder, Enum.Material.Metal)
			part(Vector3.new(0.9, 0.35, 0.35), CFrame.new(x + side * 0.23, -2.2, z), black, Enum.PartType.Cylinder)
			part(Vector3.new(0.9, 0.35, 2.3), CFrame.new(x, -1.15, z), paintC).Reflectance = 0.25
		end
	end
	-- kapot, orqa qism, oyna, spoyler
	part(Vector3.new(4.2, 0.7, 2.4), CFrame.new(0, -1.55, -2.6), paintC).Reflectance = 0.25
	part(Vector3.new(4.4, 0.7, 1), CFrame.new(0, -1.75, -4.2), paintC, nil, nil, "WedgePart")
	part(Vector3.new(4.2, 0.9, 1.8), CFrame.new(0, -1.45, 2.9), paintC).Reflectance = 0.25
	part(Vector3.new(3.8, 1.2, 1), CFrame.new(0, -0.6, -1.9), glass, nil, Enum.Material.Glass, "WedgePart").Transparency = 0.5
	for _, x in ipairs({-1.6, 1.6}) do
		part(Vector3.new(0.2, 0.7, 0.3), CFrame.new(x, -0.7, 3.5), black)
		part(Vector3.new(0.8, 0.3, 0.15), CFrame.new(x * 0.95, -1.5, -4.62), Color3.fromRGB(255, 250, 200), nil, Enum.Material.Neon)
		part(Vector3.new(1, 0.25, 0.15), CFrame.new(x * 0.9, -1.3, 3.82), Color3.fromRGB(255, 20, 20), nil, Enum.Material.Neon)
		part(Vector3.new(0.6, 0.4, 0.4), CFrame.new(x * 0.7, -2.1, 4) * turn * CFrame.Angles(0, math.pi / 2, 0), silver, Enum.PartType.Cylinder, Enum.Material.Metal)
	end
	part(Vector3.new(4.4, 0.18, 0.8), CFrame.new(0, -0.3, 3.6), black)
	part(Vector3.new(0.15, 0.8, 0.8), CFrame.new(0, -0.5, -1.2) * CFrame.Angles(0, math.pi / 2, 0), black, Enum.PartType.Cylinder)

	local oldAuto = h.AutoRotate
	h.AutoRotate = false
	local look = r.CFrame.LookVector
	local heading, speed = math.atan2(-look.X, -look.Z), 0
	local mover = make("BodyVelocity", {MaxForce = Vector3.new(1e5, 0, 1e5), Velocity = Vector3.zero}, r)
	local gyro = make("BodyGyro", {MaxTorque = Vector3.new(1e6, 1e6, 1e6), P = 2e4, CFrame = CFrame.Angles(0, heading, 0)}, r)

	local gas, brake = false, false
	local panel = make("Folder", {Name = "CarButtons"}, gui)
	local function pedal(text, pos, color)
		local b = make("TextButton", {Size = UDim2.new(0, 80, 0, 50), Position = pos, BackgroundColor3 = color,
			TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 15, Text = text}, panel)
		round(b)
		return b
	end
	local function hold(b, set)
		b.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				set(true)
				i.Changed:Connect(function()
					if i.UserInputState == Enum.UserInputState.End then set(false) end
				end)
			end
		end)
	end
	hold(pedal("GAZ", UDim2.new(1, -100, 0.35, 0), Color3.fromRGB(30, 160, 70)), function(v) gas = v end)
	hold(pedal("TORMOZ", UDim2.new(1, -190, 0.35, 0), Color3.fromRGB(200, 50, 50)), function(v) brake = v end)
	pedal("TUSHISH", UDim2.new(1, -100, 0.18, 0), DARK).Activated:Connect(function() stopCar() end)

	local drive = RunService.Heartbeat:Connect(function(dt)
		if brake then
			speed = speed > 0 and math.max(speed - 120 * dt, 0) or math.max(speed - 25 * dt, -25)
		elseif gas then
			speed = math.min(speed + 45 * dt, 100)
		else
			speed = math.sign(speed) * math.max(math.abs(speed) - 20 * dt, 0)
		end
		local steer = h.MoveDirection:Dot(workspace.CurrentCamera.CFrame.RightVector)
		heading -= steer * dt * 2.2 * math.clamp(speed / 20, -1, 1)
		gyro.CFrame = CFrame.Angles(0, heading, 0)
		mover.Velocity = gyro.CFrame.LookVector * speed
	end)
	playId(isR6() and 178130996 or 2506281703, true)
	return function()
		drive:Disconnect()
		mover:Destroy()
		gyro:Destroy()
		panel:Destroy()
		car:Destroy()
		h.AutoRotate = oldAuto
		stopEmote()
	end
end
local carBtn
stopCar = function() end
local carUndo
carBtn = button("🚗 Mashina: OFF", function()
	if carUndo then stopCar() return end
	carUndo = startCar()
	paint(carBtn, "🚗 Mashina", carUndo ~= nil)
end)
stopCar = function()
	if carUndo then pcall(carUndo) carUndo = nil paint(carBtn, "🚗 Mashina", false) end
end
table.insert(resets, stopCar)

-- Liquid glass bezagi
local function glass(o)
	if not o:IsA("GuiObject") or o:IsA("ScrollingFrame") or o.BackgroundTransparency >= 1 then return end
	local c = o.BackgroundColor3
	if o.BackgroundTransparency == 0 then
		o.BackgroundTransparency = c == CARD and 0.84 or c == DARK and 0.3 or 0.2
	end
	if o:IsA("GuiButton") then o.AutoButtonColor = true end
	local line = make("UIStroke", {Color = WHITE, Thickness = 1.2, Transparency = 0.55,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
	make("UIGradient", {Rotation = 60, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.75),
		NumberSequenceKeypoint.new(1, 0.15)})}, line)
	if o:IsA("Frame") then
		make("UIGradient", {Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(170, 185, 215))}, o)
	end
end
for _, o in ipairs(gui:GetDescendants()) do glass(o) end
gui.DescendantAdded:Connect(function(o) task.defer(glass, o) end)

-- Intro: AMIROV SCRIPTS
gui.Enabled = false
local intro = make("ScreenGui", {Name = "AmirovIntro", IgnoreGuiInset = true, DisplayOrder = 100, ResetOnSpawn = false}, root_gui)
local bg = make("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), Active = true}, intro)
local function tween(o, t, props, style)
	TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad), props):Play()
end
for i = 1, 30 do
	local d = math.random(2, 5)
	local dot = make("Frame", {Size = UDim2.new(0, d, 0, d), Position = UDim2.new(math.random(), 0, 1 + math.random() * 0.3, 0),
		BackgroundColor3 = WHITE, BackgroundTransparency = 0.4, BorderSizePixel = 0}, bg)
	tween(dot, 2 + math.random() * 2, {Position = UDim2.new(dot.Position.X.Scale, 0, -0.1, 0)}, Enum.EasingStyle.Linear)
end
local card = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 0, 0, 100), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92}, bg)
round(card)
make("UIStroke", {Color = WHITE, Transparency = 0.6}, card)
tween(card, 0.6, {Size = UDim2.new(0, 380, 0, 100)}, Enum.EasingStyle.Back)
local logo = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 360, 0, 60), BackgroundTransparency = 1, TextColor3 = WHITE,
	Font = Enum.Font.GothamBlack, TextSize = 34, Text = ""}, bg)
local shine = make("UIGradient", {Offset = Vector2.new(-1, 0), Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.5, ACCENT), ColorSequenceKeypoint.new(1, WHITE)})}, logo)
local bar = make("Frame", {Position = UDim2.new(0.5, -120, 0.5, 66), Size = UDim2.new(0, 0, 0, 3),
	BackgroundColor3 = WHITE, BorderSizePixel = 0}, bg)
tween(bar, 2.8, {Size = UDim2.new(0, 240, 0, 3)})
task.spawn(function()
	task.wait(0.5)
	local text = "AMIROV SCRIPTS"
	for i = 1, #text do
		logo.Text = text:sub(1, i)
		task.wait(0.08)
	end
	tween(shine, 1, {Offset = Vector2.new(1, 0)})
	task.wait(1.2)
	for _, o in ipairs(bg:GetDescendants()) do
		if o:IsA("TextLabel") then tween(o, 0.5, {TextTransparency = 1})
		elseif o:IsA("Frame") then tween(o, 0.5, {BackgroundTransparency = 1})
		elseif o:IsA("UIStroke") then tween(o, 0.5, {Transparency = 1}) end
	end
	tween(bg, 0.6, {BackgroundTransparency = 1})
	task.wait(0.65)
	intro:Destroy()
	gui.Enabled = true
	openMenu()
end)
