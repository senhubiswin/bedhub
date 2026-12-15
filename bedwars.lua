-- SEN HUB | BEDWARS LITE (Delta mobile)
local okAll, errAll = pcall(function()
local G = (getgenv and getgenv()) or _G
if G.SENHUB then pcall(G.SENHUB) end
local function svc(n) local s = game:GetService(n) return (cloneref and cloneref(s)) or s end
local Players, RS, UIS, WS = svc("Players"), svc("RunService"), svc("UserInputService"), svc("Workspace")
local lp = Players.LocalPlayer

local cfg = {
    aim = false, aimStr = 0.25, fov = 150, head = true,
    click = false, cmin = 80, cmax = 120, chold = false,
    esp = false, bed = false,
    speed = false, spv = 20, jump = false, jpv = 50,
    scale = (UIS.TouchEnabled and not UIS.KeyboardEnabled) and 0.8 or 1,
}
local conns, run = {}, true
local function bind(sig, fn)
    local warned = false
    conns[#conns + 1] = sig:Connect(function(...)
        local ok, e = pcall(fn, ...)
        if not ok and not warned then warned = true warn("[SEN HUB] " .. tostring(e)) end
    end)
end
local function N(c, p, par)
    local o = Instance.new(c)
    for k, v in pairs(p) do o[k] = v end
    o.Parent = par
    return o
end

-- GUI container (testa o que o executor permite)
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "SENHUB", false, true, 50
local ctr
for _, f in ipairs({
    function() return gethui() end,
    function() return svc("CoreGui") end,
    function() return lp:WaitForChild("PlayerGui", 5) end,
}) do
    local ok, p = pcall(f)
    if ok and p and pcall(function() gui.Parent = p end) and gui.Parent then ctr = p break end
end
assert(ctr, "sem container de GUI")
local fx = N("Folder", { Name = "SENFX" }, ctr)

local function unload()
    run = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() gui:Destroy() end)
    pcall(function() fx:Destroy() end)
    G.SENHUB = nil
end
G.SENHUB = unload

-- utilidades
local function hrp(m) return m and m:FindFirstChild("HumanoidRootPart") end
local function hum(m) return m and m:FindFirstChildOfClass("Humanoid") end
local function foes()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do
        local c = p.Character
        local h = hum(c)
        if p ~= lp and h and h.Health > 0 and hrp(c) and (lp.Neutral or not lp.Team or p.Team ~= lp.Team) then t[#t + 1] = p end
    end
    return t
end

-- janela
local BLUE, WHITE, DIM = Color3.fromRGB(0, 170, 255), Color3.new(1, 1, 1), Color3.fromRGB(135, 145, 170)
local BG, ROW, OFFC = Color3.fromRGB(14, 16, 22), Color3.fromRGB(27, 31, 43), Color3.fromRGB(55, 60, 76)
local function corner(o, r) N("UICorner", { CornerRadius = UDim.new(0, r or 7) }, o) end
local win = N("Frame", { Size = UDim2.fromOffset(330, 250), Position = UDim2.new(0.5, -165, 0.5, -125), BackgroundColor3 = BG, BorderSizePixel = 0 }, gui)
corner(win, 10)
N("UIStroke", { Color = BLUE, Thickness = 1.5 }, win)
local sc = N("UIScale", { Scale = cfg.scale }, win)
local bar = N("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = ROW, BorderSizePixel = 0 }, win)
corner(bar, 10)
N("TextLabel", { Text = "SEN HUB  |  BEDWARS", Font = Enum.Font.GothamBlack, TextSize = 14, TextColor3 = BLUE, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -50, 1, 0) }, bar)
local xb = N("TextButton", { Text = "x", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = WHITE, BackgroundColor3 = BG,
    Size = UDim2.fromOffset(24, 22), Position = UDim2.new(1, -30, 0, 4), BorderSizePixel = 0 }, bar)
corner(xb, 6)
xb.MouseButton1Click:Connect(unload)

local fab = N("TextButton", { Text = "S", Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = WHITE, BackgroundColor3 = BG,
    Size = UDim2.fromOffset(40, 40), Position = UDim2.new(0, 10, 0.4, 0), BorderSizePixel = 0 }, gui)
N("UICorner", { CornerRadius = UDim.new(1, 0) }, fab)
N("UIStroke", { Color = BLUE, Thickness = 1.5 }, fab)
fab.MouseButton1Click:Connect(function() win.Visible = not win.Visible end)

-- arrastar (mouse e toque)
local drag, ds, dp
local function isPtr(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
bind(bar.InputBegan, function(i) if isPtr(i) then drag, ds, dp = true, i.Position, win.Position end end)
bind(UIS.InputChanged, function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = (i.Position - ds) / sc.Scale
        win.Position = UDim2.new(dp.X.Scale, dp.X.Offset + d.X, dp.Y.Scale, dp.Y.Offset + d.Y)
    end
end)
bind(UIS.InputEnded, function(i) if isPtr(i) then drag = false end end)

-- componentes
local pages, tabs, ord = {}, {}, 0
local function nx() ord = ord + 1 return ord end
local function show(f, b)
    for _, v in ipairs(pages) do v.Visible = v == f end
    for _, v in ipairs(tabs) do v.TextColor3 = v == b and WHITE or DIM end
end
local function page(name, idx)
    local f = N("ScrollingFrame", { Position = UDim2.fromOffset(6, 64), Size = UDim2.new(1, -12, 1, -70), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false }, win)
    N("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, f)
    local b = N("TextButton", { Text = name, Size = UDim2.new(0.2, -3, 0, 26), Position = UDim2.new((idx - 1) * 0.2, 2, 0, 34), Font = Enum.Font.GothamMedium,
        TextSize = 12, TextColor3 = DIM, BackgroundColor3 = ROW, BorderSizePixel = 0 }, win)
    corner(b)
    b.MouseButton1Click:Connect(function() show(f, b) end)
    pages[#pages + 1], tabs[#tabs + 1] = f, b
    return f
end
local function row(p, t)
    local r = N("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = ROW, BorderSizePixel = 0, LayoutOrder = nx() }, p)
    corner(r)
    N("TextLabel", { Text = t, Size = UDim2.new(1, -90, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = WHITE }, r)
    return r
end
local function tog(p, t, k)
    local b = N("TextButton", { Size = UDim2.fromOffset(46, 20), Position = UDim2.new(1, -54, 0.5, -10), Text = "", BorderSizePixel = 0, AutoButtonColor = false }, row(p, t))
    corner(b, 10)
    local function upd() b.BackgroundColor3 = cfg[k] and BLUE or OFFC end
    upd()
    b.MouseButton1Click:Connect(function() cfg[k] = not cfg[k] upd() end)
end
local function num(p, t, k, lo, hi, cb)
    local b = N("TextBox", { Size = UDim2.fromOffset(66, 22), Position = UDim2.new(1, -74, 0.5, -11), Text = tostring(cfg[k]), ClearTextOnFocus = false,
        BackgroundColor3 = BG, TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 12, BorderSizePixel = 0 }, row(p, t))
    corner(b, 6)
    b.FocusLost:Connect(function()
        local n = tonumber(b.Text)
        if n then cfg[k] = math.clamp(n, lo, hi) if cb then cb() end end
        b.Text = tostring(cfg[k])
    end)
end
local function btn(p, t, cb)
    local b = N("TextButton", { Text = t, Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = ROW, TextColor3 = WHITE, Font = Enum.Font.GothamMedium,
        TextSize = 12, BorderSizePixel = 0, LayoutOrder = nx() }, p)
    corner(b)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
end

local pC, pV, pM, pT, pS = page("Combat", 1), page("Visuals", 2), page("Move", 3), page("TP", 4), page("Config", 5)

-- COMBAT: aim assist
local circle = N("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false }, gui)
N("UICorner", { CornerRadius = UDim.new(1, 0) }, circle)
N("UIStroke", { Color = BLUE, Thickness = 1.2 }, circle)
bind(RS.RenderStepped, function()
    circle.Visible = cfg.aim
    local cam = WS.CurrentCamera
    if not cfg.aim or not cam then return end
    circle.Size = UDim2.fromOffset(cfg.fov * 2, cfg.fov * 2)
    local c, best, bd = cam.ViewportSize / 2, nil, nil
    for _, p in ipairs(foes()) do
        local part = (cfg.head and p.Character:FindFirstChild("Head")) or hrp(p.Character)
        if part then
            local sp = cam:WorldToViewportPoint(part.Position)
            if sp.Z > 0 then
                local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
                if d <= cfg.fov and (not bd or d < bd) then best, bd = part, d end
            end
        end
    end
    if best then cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, best.Position), cfg.aimStr) end
end)
tog(pC, "Aim Assist", "aim")
num(pC, "Intensidade (0.05-1)", "aimStr", 0.05, 1)
num(pC, "FOV (px)", "fov", 30, 500)
tog(pC, "Mirar na cabeca", "head")

-- COMBAT: auto clicker
local holding = false
bind(UIS.InputBegan, function(i, gp) if not gp and isPtr(i) then holding = true end end)
bind(UIS.InputEnded, function(i) if isPtr(i) then holding = false end end)
task.spawn(function()
    while run do
        local wait = 0.05
        if cfg.click and (not cfg.chold or holding) then
            pcall(function()
                local tool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
                if tool then tool:Activate() end
            end)
            local lo, hi = math.floor(math.min(cfg.cmin, cfg.cmax)), math.floor(math.max(cfg.cmin, cfg.cmax))
            wait = math.random(lo, hi) / 1000
        end
        task.wait(wait)
    end
end)
tog(pC, "Auto Clicker", "click")
num(pC, "Intervalo min (ms)", "cmin", 30, 2000)
num(pC, "Intervalo max (ms)", "cmax", 30, 2000)
tog(pC, "So enquanto pressionado", "chold")

-- VISUALS: player ESP (Highlight, sem custo por frame) + bed ESP
local marks = {}
local function unmark(p) local m = marks[p] if m then m.hl:Destroy() m.bb:Destroy() marks[p] = nil end end
task.spawn(function()
    while run do
        pcall(function()
            local want = {}
            if cfg.esp then
                local me = hrp(lp.Character)
                for _, p in ipairs(foes()) do
                    want[p] = true
                    local c = p.Character
                    local m = marks[p]
                    if m and m.char ~= c then unmark(p) m = nil end
                    if not m then
                        local hl = N("Highlight", { FillColor = Color3.fromRGB(255, 70, 90), FillTransparency = 0.55, OutlineColor = WHITE,
                            DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = c }, fx)
                        local bb = N("BillboardGui", { Size = UDim2.fromOffset(130, 24), StudsOffset = Vector3.new(0, 3.2, 0), AlwaysOnTop = true, Adornee = hrp(c) }, fx)
                        local t = N("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextColor3 = WHITE, TextStrokeTransparency = 0.4,
                            Font = Enum.Font.GothamBold, TextSize = 12 }, bb)
                        m = { hl = hl, bb = bb, t = t, char = c }
                        marks[p] = m
                    end
                    local h = hum(c)
                    local d = me and math.floor((hrp(c).Position - me.Position).Magnitude) or 0
                    m.t.Text = p.Name .. " [" .. d .. "m] " .. (h and math.floor(h.Health) or 0) .. "hp"
                end
            end
            for p in pairs(marks) do if not want[p] then unmark(p) end end
        end)
        task.wait(0.125)
    end
end)

local beds, bedHl = {}, {}
local function addBed(o)
    if not (o:IsA("Model") or o:IsA("BasePart")) then return end
    local n = o.Name:lower()
    if (n == "bed" or n:find("^bed[%s_%d]")) and not beds[o] and not (o.Parent and beds[o.Parent]) then beds[o] = true end
end
bind(WS.DescendantAdded, addBed)
task.spawn(function()
    for i, o in ipairs(WS:GetDescendants()) do
        if not run then return end
        pcall(addBed, o)
        if i % 2000 == 0 then task.wait() end
    end
end)
task.spawn(function()
    while run do
        pcall(function()
            for o in pairs(beds) do
                if not o.Parent then
                    beds[o] = nil
                    if bedHl[o] then bedHl[o]:Destroy() bedHl[o] = nil end
                elseif cfg.bed and not bedHl[o] then
                    bedHl[o] = N("Highlight", { FillColor = BLUE, FillTransparency = 0.4, OutlineColor = WHITE,
                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = o }, fx)
                end
            end
            if not cfg.bed then for o, h in pairs(bedHl) do h:Destroy() bedHl[o] = nil end end
        end)
        task.wait(0.5)
    end
end)
tog(pV, "Player ESP", "esp")
tog(pV, "Bed ESP", "bed")

-- MOVEMENT (por velocity, sem mexer em WalkSpeed)
local lastJ = false
bind(RS.Heartbeat, function()
    local ch = lp.Character
    local r, h = hrp(ch), hum(ch)
    if not r or not h or h.Health <= 0 then return end
    local v = r.AssemblyLinearVelocity
    if cfg.speed and h.MoveDirection.Magnitude > 0 then
        local d = h.MoveDirection.Unit * cfg.spv
        r.AssemblyLinearVelocity = Vector3.new(d.X, v.Y, d.Z)
    end
    local j = h:GetState() == Enum.HumanoidStateType.Jumping
    if cfg.jump and j and not lastJ then
        local c = r.AssemblyLinearVelocity
        r.AssemblyLinearVelocity = Vector3.new(c.X, cfg.jpv, c.Z)
    end
    lastJ = j
end)
tog(pM, "Velocidade", "speed")
num(pM, "Valor (studs/s)", "spv", 1, 60)
tog(pM, "Pulo customizado", "jump")
num(pM, "Altura do pulo", "jpv", 10, 120)

-- TELEPORT
local saved, prev
local function go(cf)
    local r = hrp(lp.Character)
    if r and cf then prev = r.CFrame r.AssemblyLinearVelocity = Vector3.zero r.CFrame = cf end
end
btn(pT, "Salvar posicao atual", function() local r = hrp(lp.Character) if r then saved = r.CFrame end end)
btn(pT, "Ir para posicao salva", function() go(saved) end)
btn(pT, "Voltar ao local anterior", function() local r = hrp(lp.Character) local p = prev if r and p then go(p) end end)
btn(pT, "Ir para cama mais proxima", function()
    local r, best, bd = hrp(lp.Character), nil, nil
    if not r then return end
    for o in pairs(beds) do
        local part = o.Parent and (o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart", true))
        if part then
            local d = (part.Position - r.Position).Magnitude
            if not bd or d < bd then best, bd = part, d end
        end
    end
    if best then go(CFrame.new(best.Position + Vector3.new(0, 4, 0))) end
end)

-- CONFIG
num(pS, "Escala (0.5-1.5)", "scale", 0.5, 1.5, function() sc.Scale = cfg.scale end)
btn(pS, "Descarregar SEN HUB", unload)

show(pages[1], tabs[1])
win.Visible = true
pcall(function() svc("StarterGui"):SetCore("SendNotification", { Title = "SEN HUB", Text = "carregado", Duration = 4 }) end)
end)
if not okAll then
    warn("[SEN HUB] erro: " .. tostring(errAll))
    pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = "SEN HUB erro", Text = tostring(errAll):sub(1, 140), Duration = 12 }) end)
end
