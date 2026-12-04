local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Aero = { Version = "1.0.0" }
local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Control = {}
Control.__index = Control

local C = {
    Background = Color3.fromRGB(26, 28, 29),
    Rail = Color3.fromRGB(43, 46, 48),
    Line = Color3.fromRGB(44, 47, 49),
    Text = Color3.fromRGB(237, 239, 240),
    Muted = Color3.fromRGB(153, 158, 162),
    Accent = Color3.fromRGB(96, 179, 250),
    Field = Color3.fromRGB(47, 50, 53),
    Popup = Color3.fromRGB(33, 36, 38),
}

local function new(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function round(object, radius)
    local corner = object:FindFirstChildOfClass("UICorner") or new("UICorner", {}, object)
    corner.CornerRadius = UDim.new(0, radius or 6)
    return object
end

local function stroke(object, color, thickness)
    return new("UIStroke", { Color = color or C.Line, Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object)
end

local function frame(parent, props)
    local p = { BorderSizePixel = 0, BackgroundTransparency = 1 }
    for k, v in pairs(props or {}) do p[k] = v end
    return new("Frame", p, parent)
end

local function text(parent, value, props)
    local p = { BackgroundTransparency = 1, BorderSizePixel = 0, Text = value,
        TextColor3 = C.Text, TextSize = 13, Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromScale(1, 1),
        TextTruncate = Enum.TextTruncate.AtEnd }
    for k, v in pairs(props or {}) do p[k] = v end
    return new("TextLabel", p, parent)
end

local function button(parent, value, props)
    local p = { BackgroundTransparency = 1, BorderSizePixel = 0, Text = value or "",
        TextColor3 = C.Text, TextSize = 13, Font = Enum.Font.Gotham,
        AutoButtonColor = false, Size = UDim2.fromScale(1, 1), TextTruncate = Enum.TextTruncate.AtEnd }
    for k, v in pairs(props or {}) do p[k] = v end
    return new("TextButton", p, parent)
end

local function input(parent, placeholder, props)
    local p = { BackgroundColor3 = C.Field, BorderSizePixel = 0, Text = "",
        PlaceholderText = placeholder, PlaceholderColor3 = C.Muted, TextColor3 = C.Text,
        TextSize = 12, Font = Enum.Font.Gotham, ClearTextOnFocus = false,
        Size = UDim2.fromOffset(140, 30) }
    for k, v in pairs(props or {}) do p[k] = v end
    return round(new("TextBox", p, parent), 5)
end

local function line(parent, x1, y1, x2, y2, color, width)
    local dx, dy = x2 - x1, y2 - y1
    return round(frame(parent, { BackgroundTransparency = 0, BackgroundColor3 = color or C.Text,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2),
        Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), width or 1.3),
        Rotation = math.deg(math.atan2(dy, dx)) }), 2)
end

local function ring(parent, x, y, w, h, color)
    local f = round(frame(parent, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }), 100)
    stroke(f, color or C.Text, 1.2)
    return f
end

local ICONS = {
    eye = "visible", target = "goal", user = "user-male-circle", car = "car",
    search = "search", close = "multiply", save = "save", keyboard = "keyboard",
    chevron = "chevron-down", pipette = "color-dropper", list = "list",
    dots = "ellipsis", menu = "menu",
}
local iconAssets, iconPending, iconFailures = {}, {}, {}
local function applyIcon(container, asset)
    if not container.Parent then return end
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("GuiObject") then child.Visible = false end
    end
    new("ImageLabel", { Name = "Icons8", BackgroundTransparency = 1, Image = asset,
        Size = UDim2.fromScale(1, 1), ImageColor3 = C.Text, ScaleType = Enum.ScaleType.Fit }, container)
end

local function loadIcon(container, name)
    local slug = ICONS[name]
    local customAsset = getcustomasset or getsynasset
    if not slug or type(customAsset) ~= "function" or type(writefile) ~= "function" then return end
    if iconAssets[name] then applyIcon(container, iconAssets[name]); return end
    if iconFailures[name] and os.clock() - iconFailures[name] < 30 then return end
    if iconPending[name] then table.insert(iconPending[name], container); return end
    iconPending[name] = { container }
    task.spawn(function()
        local ok, asset = pcall(function()
            local path = "aero-icons8-v1-" .. name .. ".png"
            if type(isfile) ~= "function" or not isfile(path) then
                local url = "https://img.icons8.com/ios-glyphs/60/ffffff/" .. slug .. ".png"
                local send = request or http_request or (syn and syn.request) or (http and http.request)
                local body
                if type(send) == "function" then
                    local response = send({ Url = url, Method = "GET", Headers = {
                        ["User-Agent"] = "Mozilla/5.0", Referer = "https://icons8.com/",
                    } })
                    assert(response and response.StatusCode == 200, "Icons8 request failed")
                    body = response.Body
                else body = game:HttpGet(url) end
                assert(type(body) == "string" and body:sub(1, 8) == "\137PNG\r\n\26\n", "Icons8 returned a non-PNG response")
                writefile(path, body)
            end
            return customAsset(path)
        end)
        if ok and type(asset) == "string" and asset ~= "" then
            iconAssets[name] = asset
            for _, target in ipairs(iconPending[name]) do applyIcon(target, asset) end
        else iconFailures[name] = os.clock() end
        iconPending[name] = nil
    end)
end

-- Display a vector fallback immediately; swap it for a cached Icons8 image asynchronously.
local function icon(parent, name, position)
    local f = frame(parent, { Position = position or UDim2.new(0.5, -10, 0.5, -10), Size = UDim2.fromOffset(20, 20) })
    if name == "eye" then
        ring(f, 2, 5, 16, 10); ring(f, 8, 8, 4, 4)
    elseif name == "target" then
        ring(f, 4, 4, 12, 12); ring(f, 8, 8, 4, 4)
        line(f, 10, 0, 10, 5); line(f, 10, 15, 10, 20)
        line(f, 0, 10, 5, 10); line(f, 15, 10, 20, 10)
    elseif name == "user" then
        ring(f, 7, 2, 6, 6); local body = round(frame(f, { Position = UDim2.fromOffset(5, 11), Size = UDim2.fromOffset(10, 7) }), 3); stroke(body, C.Text)
    elseif name == "car" then
        line(f, 2, 9, 18, 9); line(f, 2, 9, 2, 15); line(f, 18, 9, 18, 15)
        line(f, 2, 15, 18, 15); line(f, 5, 9, 7, 4); line(f, 7, 4, 13, 4); line(f, 13, 4, 16, 9)
        ring(f, 4, 14, 3, 3); ring(f, 13, 14, 3, 3)
    elseif name == "search" then
        ring(f, 3, 2, 10, 10); line(f, 12, 12, 17, 17)
    elseif name == "close" then
        line(f, 6, 6, 14, 14, C.Muted); line(f, 14, 6, 6, 14, C.Muted)
    elseif name == "save" then
        local b = round(frame(f, { Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(14, 14) }), 3); stroke(b, C.Text)
        line(f, 7, 4, 7, 8); line(f, 7, 8, 13, 8); line(f, 13, 8, 13, 4)
        line(f, 7, 16, 7, 12); line(f, 7, 12, 13, 12); line(f, 13, 12, 13, 16)
    elseif name == "keyboard" then
        local b = round(frame(f, { Position = UDim2.fromOffset(2, 5), Size = UDim2.fromOffset(16, 11) }), 3); stroke(b, C.Text)
        line(f, 5, 9, 15, 9); line(f, 6, 12, 14, 12)
    elseif name == "chevron" then
        line(f, 6, 8, 10, 12); line(f, 10, 12, 14, 8)
    elseif name == "pipette" then
        line(f, 5, 15, 15, 5); line(f, 3, 17, 6, 16); line(f, 10, 4, 16, 10)
    elseif name == "list" then
        for y = 5, 15, 5 do ring(f, 2, y - 1, 2, 2); line(f, 8, y, 17, y) end
    else
        for x = 4, 16, 6 do
            round(frame(f, { BackgroundTransparency = 0, BackgroundColor3 = C.Text,
                Position = UDim2.fromOffset(x, 9), Size = UDim2.fromOffset(2, 2) }), 2)
        end
    end
    loadIcon(f, name)
    return f
end

local function copy(value)
    if typeof(value) ~= "table" then return value end
    local result = {}
    for k, v in pairs(value) do result[k] = copy(v) end
    return result
end

local function finite(n)
    return type(n) == "number" and n == n and math.abs(n) < math.huge
end

local function windowName(value)
    assert(type(value) == "string", "window title must be a string")
    value = value:match("^%s*(.-)%s*$")
    local length = utf8.len(value)
    assert(length and length > 0 and length <= 64 and not value:find("%c"), "window title must contain 1–64 characters")
    return value
end

function Window:SetTitle(value)
    assert(not self.Destroyed, "window destroyed")
    self.Name = windowName(value)
    self.Title.Text = self.Name
    self.Launcher.Text = self.Name:sub(1, (utf8.offset(self.Name, 2) or (#self.Name + 1)) - 1):upper()
    return self
end

function Window:SetScale(value)
    assert(not self.Destroyed and finite(value) and value >= 0.5 and value <= 2, "scale must be between 0.5 and 2")
    self._requestedScale = value
    self._fit()
    return self
end

function Window:SetSize(width, height)
    assert(not self.Destroyed and finite(width) and finite(height), "size must contain finite numbers")
    assert(width >= (self.IsMobile and 280 or 580) and height >= (self.IsMobile and 320 or 350), "window size is too small")
    if self.IsMobile then self._mobileWidth, self._mobileHeight = width, height
    else self._baseWidth, self._baseHeight = width, height end
    self._fit()
    return self
end

function Window:_accent(object, property, resolve)
    local properties = self._accentTargets[object] or {}
    properties[property] = resolve or true
    self._accentTargets[object] = properties
    object[property] = resolve and resolve() or self.Accent
    return object
end

function Window:SetAccent(color)
    assert(not self.Destroyed and typeof(color) == "Color3", "accent must be a Color3")
    assert(finite(color.R) and finite(color.G) and finite(color.B), "accent must contain finite channels")
    self.Accent = Color3.new(math.clamp(color.R, 0, 1), math.clamp(color.G, 0, 1), math.clamp(color.B, 0, 1))
    for object, properties in pairs(self._accentTargets) do
        if object.Parent then
            for property, resolve in pairs(properties) do
                object[property] = type(resolve) == "function" and resolve() or self.Accent
            end
        else self._accentTargets[object] = nil end
    end
    if self._popupControl and self._popupControl._refresh then self._popupControl._refresh() end
    local picker = self._configUI and self._configUI.Accent
    if picker then
        local current = picker.Value.Color
        if current.R ~= self.Accent.R or current.G ~= self.Accent.G or current.B ~= self.Accent.B then
            picker:Set({ Color = self.Accent, Alpha = 1 }, true)
        end
    end
    return self
end

function Window:_resizeFromPointer(active, pointer)
    local scale, bounds = active.Scale, active.Bounds
    local dx, dy = pointer.X - active.Start.X, pointer.Y - active.Start.Y
    local screen = self.Viewport.AbsoluteSize
    local minWidth = math.min((self.IsMobile and 280 or 580) * scale, bounds.Right - bounds.Left)
    local minHeight = math.min((self.IsMobile and 320 or 350) * scale, bounds.Bottom - bounds.Top)
    local left, top, right, bottom = bounds.Left, bounds.Top, bounds.Right, bounds.Bottom
    if active.X == -1 then left = math.clamp(left + dx, 0, math.max(0, right - minWidth))
    elseif active.X == 1 then right = math.clamp(right + dx, math.min(screen.X, left + minWidth), screen.X) end
    if active.Y == -1 then top = math.clamp(top + dy, 0, math.max(0, bottom - minHeight))
    elseif active.Y == 1 then bottom = math.clamp(bottom + dy, math.min(screen.Y, top + minHeight), screen.Y) end
    local width, height = (right - left) / scale, (bottom - top) / scale
    if self.IsMobile then self._mobileWidth, self._mobileHeight = width, height
    else self._baseWidth, self._baseHeight = width, height end
    self._fit("resize")
    self.Root.Position = UDim2.fromOffset((left + right) / 2, (top + bottom) / 2)
end

function Window:_createResizeHandles()
    self.ResizeHandles = {}
    local specs = {
        { "Left", -1, 0 }, { "Right", 1, 0 }, { "Top", 0, -1 }, { "Bottom", 0, 1 },
        { "TopLeft", -1, -1 }, { "TopRight", 1, -1 },
        { "BottomLeft", -1, 1 }, { "BottomRight", 1, 1 },
    }
    for _, spec in ipairs(specs) do
        local name, x, y = spec[1], spec[2], spec[3]
        local hit = button(self.Root, "", { Name = "Resize" .. name, ZIndex = x ~= 0 and y ~= 0 and 90 or 80 })
        self.ResizeHandles[name] = hit
        self:_bindDrag(hit, function(pointer)
            local active = self._drag
            if not active.Start then
                self:_closePopup()
                self:_cancelCapture()
                local p = self.Root.AbsolutePosition - self.Viewport.AbsolutePosition
                local size = self.Root.AbsoluteSize
                active.Start, active.Scale, active.X, active.Y = pointer, self.Scale.Scale, x, y
                active.Bounds = { Left = p.X, Top = p.Y, Right = p.X + size.X, Bottom = p.Y + size.Y }
            end
            self:_resizeFromPointer(active, pointer)
        end)
    end
    local grip = self.ResizeHandles.BottomRight
    for offset = 0, 6, 6 do line(grip, 8 + offset, 21, 21, 8 + offset, C.Muted, 1.4) end
end

function Window:_layoutResizeHandles()
    if not self.ResizeHandles then return end
    local thickness = (self.IsMobile and 12 or 6) / self.Scale.Scale
    local corner = (self.IsMobile and 28 or 24) / self.Scale.Scale
    for name, hit in pairs(self.ResizeHandles) do
        local left, right = name:find("Left") ~= nil, name:find("Right") ~= nil
        local top, bottom = name:find("Top") ~= nil, name:find("Bottom") ~= nil
        if (left or right) and (top or bottom) then
            hit.Position = UDim2.new(right and 1 or 0, right and -corner or 0, bottom and 1 or 0, bottom and -corner or 0)
            hit.Size = UDim2.fromOffset(corner, corner)
        elseif left or right then
            hit.Position = UDim2.new(right and 1 or 0, right and -thickness or 0, 0, corner)
            hit.Size = UDim2.new(0, thickness, 1, -corner * 2)
        else
            hit.Position = UDim2.new(0, corner, bottom and 1 or 0, bottom and -thickness or 0)
            hit.Size = UDim2.new(1, -corner * 2, 0, thickness)
        end
    end
end

local function call(callback, ...)
    if not callback then return end
    local ok, err = pcall(callback, ...)
    if not ok then warn("[Aero callback] " .. tostring(err)) end
end

local function keyName(key)
    local names = { MouseButton1 = "Mouse 1", MouseButton2 = "Mouse 2", MouseButton3 = "Mouse 3", Unknown = "None" }
    return names[key.Name] or key.Name
end

local function normalizeKey(key)
    if key == nil or key == "None" then return Enum.KeyCode.Unknown end
    if type(key) == "string" then
        local kind, name = key:match("^(%w+)%.(%w+)$")
        local ok, result = pcall(function()
            if kind == "UserInputType" then return Enum.UserInputType[name] end
            return Enum.KeyCode[name or key]
        end)
        assert(ok and result, "invalid key: " .. key)
        key = result
    end
    assert(typeof(key) == "EnumItem", "expected KeyCode or mouse button")
    assert(key.EnumType == Enum.KeyCode or (key.EnumType == Enum.UserInputType
        and (key == Enum.UserInputType.MouseButton1 or key == Enum.UserInputType.MouseButton2
            or key == Enum.UserInputType.MouseButton3)), "unsupported input binding")
    return key
end

function Window:_connect(signal, callback)
    local connection = signal:Connect(function(...)
        if not self.Destroyed then callback(...) end
    end)
    table.insert(self._connections, connection)
    return connection
end

function Window:_tween(object, props)
    if self.Destroyed then return end
    local previous = self._tweens[object]
    if previous then previous:Cancel() end
    local tween = TweenService:Create(object, TweenInfo.new(0.13, Enum.EasingStyle.Quad), props)
    self._tweens[object] = tween
    tween:Play()
end

function Window:_inside(object, position)
    if not object or not object.Visible then return false end
    local p, s = object.AbsolutePosition, object.AbsoluteSize
    return position.X >= p.X and position.Y >= p.Y and position.X <= p.X + s.X and position.Y <= p.Y + s.Y
end

function Window:_closePopup()
    local popup = self._popup
    if self._popupControl then self._popupControl._refresh = nil end
    if self._drag and self._drag.Popup == popup and popup then self._drag = nil end
    if popup then popup:Destroy() end
    self._popup, self._popupAnchor, self._popupControl = nil, nil, nil
end

function Window:_openPopup(anchor, width, height, control)
    local same = self._popupControl == control
    self:_closePopup()
    if same then return nil end
    local p = anchor.AbsolutePosition - self.Root.AbsolutePosition
    local scale = self.Scale.Scale
    width = math.min(width, self.Width - 16)
    local x = math.clamp(p.X / scale + anchor.AbsoluteSize.X / scale - width, 8, self.Width - width - 8)
    local y = p.Y / scale + anchor.AbsoluteSize.Y / scale + 5
    if y + height > self.Height - 8 then y = math.max(8, p.Y / scale - height - 5) end
    local popup = round(frame(self.Overlay, { Name = "Popup", BackgroundTransparency = 0,
        BackgroundColor3 = C.Popup, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, height),
        Active = true, ZIndex = 50 }), 8)
    stroke(popup, C.Line)
    self._popup, self._popupAnchor, self._popupControl = popup, anchor, control
    return popup
end

function Window:_bindDrag(object, update)
    self:_connect(object.InputBegan, function(event)
        if event.UserInputType ~= Enum.UserInputType.MouseButton1 and event.UserInputType ~= Enum.UserInputType.Touch then return end
        if self._drag then return end
        self._drag = { Input = event, Update = update }
        update(event.Position)
    end)
end

function Window:SetVisible(visible)
    if self.Destroyed then return end
    self.Root.Visible = visible == true
    if self.Launcher then self.Launcher.TextColor3 = self.Root.Visible and self.Accent or C.Text end
    self._drag = nil
    self:_closePopup()
    self:_cancelCapture()
    if not visible then self:_releaseKeys() end
end

function Window:_cancelCapture()
    if self._capture then
        self._capture:_render()
        self._capture = nil
    end
end

function Window:_releaseKeys()
    for _, ctrl in ipairs(self._keys) do
        ctrl._touchInput = nil
        if ctrl._down then
            ctrl._down = false
            call(ctrl._trigger, false, ctrl.Value)
        end
    end
end

function Window:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self:_releaseKeys()
    for _, connection in ipairs(self._connections) do connection:Disconnect() end
    for _, tween in pairs(self._tweens) do tween:Cancel() end
    self._connections, self._tweens = {}, {}
    self._accentTargets = {}
    self._drag, self._capture = nil, nil
    self:_closePopup()
    self._notices = {}
    if self.Gui and not self._guiDestroying then self.Gui:Destroy() end
    if Aero._windows[self.Id] == self then Aero._windows[self.Id] = nil end
end

function Window:_layoutToasts()
    local offset = 0
    for i = #self._notices, 1, -1 do
        local notice = self._notices[i]
        self:_tween(notice.Gui, { Position = UDim2.new(1, 0, 1, -offset) })
        offset = offset + 88
    end
end

function Window:_dismissNotice(notice)
    local index = table.find(self._notices, notice)
    if not index then return end
    table.remove(self._notices, index)
    local tween = self._tweens[notice.Gui]
    if tween then tween:Cancel(); self._tweens[notice.Gui] = nil end
    notice.Gui:Destroy()
    self:_layoutToasts()
end

function Window:Notify(message)
    if self.Destroyed then return end
    local options = type(message) == "table" and message or { Content = tostring(message) }
    local duration = finite(options.Duration) and math.clamp(options.Duration, 1, 30) or 4
    local maxCount = math.clamp(math.floor((self.Viewport.AbsoluteSize.Y - 24) / 88), 1, 4)
    while #self._notices >= maxCount do self:_dismissNotice(self._notices[1]) end
    local gui = round(frame(self.ToastHost, { Name = "Notification", AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 340, 1, 0), Size = UDim2.new(1, 0, 0, 78),
        BackgroundTransparency = 0, BackgroundColor3 = C.Popup, ClipsDescendants = true }), 8)
    stroke(gui, C.Line)
    self:_accent(frame(gui, { BackgroundTransparency = 0, Size = UDim2.new(0, 3, 1, 0) }), "BackgroundColor3")
    text(gui, options.Title or self.Name, { Position = UDim2.fromOffset(16, 9), Size = UDim2.new(1, -52, 0, 20),
        Font = Enum.Font.GothamMedium, TextSize = 13 })
    text(gui, tostring(options.Content or ""), { Position = UDim2.fromOffset(16, 32), Size = UDim2.new(1, -30, 0, 36),
        TextColor3 = C.Muted, TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
        TextYAlignment = Enum.TextYAlignment.Top })
    local close = button(gui, "", { Position = UDim2.new(1, -36, 0, 2), Size = UDim2.fromOffset(32, 32) })
    icon(close, "close")
    local notice = { Gui = gui }
    table.insert(self._notices, notice)
    close.Activated:Connect(function() if not self.Destroyed then self:_dismissNotice(notice) end end)
    self:_layoutToasts()
    task.delay(duration, function() if not self.Destroyed then self:_dismissNotice(notice) end end)
    return notice
end

function Window:_layoutRow(ctrl)
    if ctrl._attached then return end
    local mobile = self.IsMobile
    local toggle = ctrl.Kind == "Toggle"
    local height = mobile and (toggle and (ctrl._color and 84 or 56) or (ctrl.Kind == "Label" and 44 or 84)) or ctrl._height
    ctrl.Gui.Size = UDim2.new(1, 0, 0, height)
    if mobile then
        if toggle then
            ctrl.Label.Position = UDim2.fromOffset(40, 0)
            ctrl.Label.Size = UDim2.new(1, -48, 0, ctrl._color and 40 or 56)
            ctrl.Right.Position = UDim2.fromOffset(36, ctrl._color and 40 or 0)
            ctrl.Right.Size = UDim2.new(1, -44, 0, 40)
            if ctrl._hit then ctrl._hit.Size = UDim2.new(1, 0, 0, ctrl._color and 40 or 56) end
        else
            ctrl.Label.Position = UDim2.fromOffset(8, 0)
            ctrl.Label.Size = UDim2.new(1, -16, 0, ctrl.Kind == "Label" and 44 or 30)
            ctrl.Right.Position = UDim2.fromOffset(8, 30)
            ctrl.Right.Size = UDim2.new(1, -16, 0, 44)
        end
    else
        ctrl.Label.Position = UDim2.fromOffset(toggle and 40 or 36, 0)
        ctrl.Label.Size = UDim2.new(ctrl.Kind == "Label" and 1 or 0.5, -36, 1, 0)
        ctrl.Right.Position, ctrl.Right.Size = UDim2.fromScale(0.5, 0), UDim2.fromScale(0.5, 1)
        if ctrl._hit then ctrl._hit.Size = UDim2.fromScale(0.5, 1) end
    end
    if ctrl._separator then
        ctrl._separator.Position = UDim2.new(0, mobile and 8 or 36, 1, -1)
        ctrl._separator.Size = UDim2.new(1, mobile and -16 or -36, 0, 1)
    end
    if ctrl._render then ctrl:_render() end
end

function Window:_filter()
    local query = self.Search.Text:lower()
    for _, tab in ipairs(self.Tabs) do
        for _, row in ipairs(tab.Rows) do
            row.Gui.Visible = row.Visible and (query == "" or row.Search:find(query, 1, true) ~= nil)
        end
    end
    self:_closePopup()
end

function Window:SelectTab(tab)
    assert(tab.Window == self, "tab belongs to another window")
    self:_closePopup()
    self:_cancelCapture()
    self.ActiveTab = tab
    self.Subtitle.Text = tab.Name
    if self.TitleIcon then self.TitleIcon:Destroy() end
    self.TitleIcon = icon(self.Header, tab.Icon, UDim2.fromOffset(self.IsMobile and 14 or 22, self.IsMobile and 18 or 27))
    for _, other in ipairs(self.Tabs) do
        other.Page.Visible = other == tab
        self:_tween(other.Indicator, { BackgroundTransparency = other == tab and 0 or 1 })
    end
end

function Window:AddTab(options)
    if type(options) == "string" then options = { Name = options } end
    options = options or {}
    assert(not self.Destroyed, "window destroyed")
    local tab = setmetatable({ Window = self, Name = options.Name or "Tab", Icon = options.Icon or "dots", Rows = {} }, Tab)
    local railButton = button(self.TabList, "", { Size = UDim2.fromOffset(58, 50), LayoutOrder = #self.Tabs + 1 })
    tab.Indicator = round(frame(railButton, { Position = UDim2.new(0.5, -19, 0.5, -19),
        Size = UDim2.fromOffset(38, 38), BackgroundColor3 = self.Accent, BackgroundTransparency = 1 }), 100)
    self:_accent(tab.Indicator, "BackgroundColor3")
    icon(tab.Indicator, tab.Icon)
    tab.Page = new("ScrollingFrame", { Name = tab.Name, BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(80, self.IsMobile and 108 or 82),
        Size = UDim2.new(1, -94, 1, self.IsMobile and -136 or -110), CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Field,
        Visible = false, ScrollingDirection = Enum.ScrollingDirection.Y }, self.Panel)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, tab.Page)
    new("UIPadding", { PaddingRight = UDim.new(0, 9), PaddingBottom = UDim.new(0, 6) }, tab.Page)
    self:_connect(railButton.Activated, function() self:SelectTab(tab) end)
    self:_connect(tab.Page:GetPropertyChangedSignal("CanvasPosition"), function() self:_closePopup() end)
    table.insert(self.Tabs, tab)
    if not self.ActiveTab then self:SelectTab(tab) end
    return tab
end

function Tab:_row(options, kind, height)
    options = options or {}
    local w = self.Window
    assert(not w.Destroyed, "window destroyed")
    local id = options.Flag or (self.Name .. "/" .. (options.Name or kind))
    assert(not w.Controls[id], "duplicate control flag: " .. id)
    local ctrl = setmetatable({ Window = w, Tab = self, Kind = kind, Flag = id,
        Name = options.Name or kind, Callback = options.Callback, Visible = true,
        Persistent = options.Save ~= false, _height = height or 56 }, Control)
    ctrl.Gui = frame(self.Page, { Name = ctrl.Name, Size = UDim2.new(1, 0, 0, height or 56), LayoutOrder = #self.Rows + 1 })
    ctrl.Search = ctrl.Name:lower()
    ctrl._separator = frame(ctrl.Gui, { BackgroundTransparency = 0, BackgroundColor3 = C.Line,
        Position = UDim2.new(0, 36, 1, -1), Size = UDim2.new(1, -36, 0, 1) })
    ctrl.Label = text(ctrl.Gui, ctrl.Name, { Position = UDim2.fromOffset(36, 0), Size = UDim2.new(0.5, -36, 1, 0) })
    ctrl.Right = frame(ctrl.Gui, { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1) })
    w.Controls[id] = ctrl
    table.insert(w._order, ctrl)
    table.insert(self.Rows, ctrl)
    w:_layoutRow(ctrl)
    w:_filter()
    return ctrl
end

function Control:Get()
    return copy(self.Value)
end

function Control:Set(value, silent)
    assert(not self.Window.Destroyed, "window destroyed")
    value = self:_normalize(value)
    self.Value = copy(value)
    self.Window.Flags[self.Flag] = copy(value)
    self:_render()
    if not silent then
        if self.Kind == "ColorPicker" then call(self.Callback, value.Color, value.Alpha)
        else call(self.Callback, copy(value)) end
    end
    return self
end

function Control:SetVisible(visible)
    self.Visible = visible == true
    self.Window:_filter()
    return self
end

function Tab:AddToggle(options)
    options = options or {}
    local ctrl = self:_row(options, "Toggle")
    local w = self.Window
    ctrl.Label.Position = UDim2.fromOffset(40, 0)
    local hit = button(ctrl.Gui, "", { Size = UDim2.fromScale(0.5, 1) })
    ctrl._hit = hit
    local box = round(frame(hit, { BackgroundColor3 = w.Accent, Position = UDim2.new(0, 1, 0.5, -9), Size = UDim2.fromOffset(18, 18) }), 5)
    local border = stroke(box, C.Field)
    w:_accent(box, "BackgroundColor3")
    w:_accent(border, "Color", function() return ctrl.Value and w.Accent or C.Field end)
    local check = frame(box, { Size = UDim2.fromScale(1, 1) })
    line(check, 5, 9, 8, 12, C.Background, 1.6); line(check, 8, 12, 13, 6, C.Background, 1.6)
    function ctrl:_normalize(v) assert(type(v) == "boolean", "toggle expects boolean"); return v end
    function ctrl:_render()
        w:_tween(box, { BackgroundTransparency = self.Value and 0 or 1 })
        border.Color = self.Value and w.Accent or C.Field
        check.Visible = self.Value
    end
    w:_connect(hit.Activated, function() ctrl:Set(not ctrl.Value) end)
    ctrl:Set(options.Default == true, true)
    w:_layoutRow(ctrl)
    return ctrl
end

function Tab:AddSlider(options)
    options = options or {}
    local ctrl = self:_row(options, "Slider")
    local w = self.Window
    local min, max, step = options.Min or 0, options.Max or 100, options.Step or 1
    assert(finite(min) and finite(max) and max > min and finite(step) and step > 0, "invalid slider range")
    local valueBox = input(ctrl.Right, "", { BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0.5, -15),
        Size = UDim2.new(0.29, 0, 0, 36), TextXAlignment = Enum.TextXAlignment.Right })
    local hit = button(ctrl.Right, "", { Position = UDim2.new(0.36, 0, 0.5, -22), Size = UDim2.new(0.64, 0, 0, 44) })
    local track = round(frame(hit, { Position = UDim2.new(0, 0, 0.5, -2), Size = UDim2.new(1, 0, 0, 4),
        BackgroundTransparency = 0, BackgroundColor3 = C.Field }), 10)
    local fill = round(frame(track, { BackgroundTransparency = 0, BackgroundColor3 = w.Accent, Size = UDim2.fromScale(0, 1) }), 10)
    local knob = round(frame(track, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromScale(0, 0.5), BackgroundTransparency = 0, BackgroundColor3 = w.Accent }), 20)
    w:_accent(fill, "BackgroundColor3")
    w:_accent(knob, "BackgroundColor3")
    round(frame(knob, { BackgroundTransparency = 0, BackgroundColor3 = C.Background,
        Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(4, 4) }), 10)
    function ctrl:_normalize(v)
        assert(finite(v), "slider expects a finite number")
        return math.clamp(min + math.floor((math.clamp(v, min, max) - min) / step + 0.5) * step, min, max)
    end
    function ctrl:_render()
        local ratio = (self.Value - min) / (max - min)
        fill.Size, knob.Position = UDim2.fromScale(ratio, 1), UDim2.fromScale(ratio, 0.5)
        valueBox.Text = string.format("%.6g", self.Value) .. (options.Suffix or "")
    end
    w:_bindDrag(hit, function(p)
        local ratio = math.clamp((p.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
        local value = ctrl:_normalize(min + (max - min) * ratio)
        if value ~= ctrl.Value then ctrl:Set(value) end
    end)
    w:_connect(valueBox.FocusLost, function()
        local raw = valueBox.Text
        if options.Suffix and options.Suffix ~= "" and raw:sub(-#options.Suffix) == options.Suffix then
            raw = raw:sub(1, -#options.Suffix - 1)
        end
        local value = tonumber(raw)
        if finite(value) then ctrl:Set(value) else ctrl:_render() end
    end)
    ctrl:Set(options.Default or min, true)
    return ctrl
end

function Tab:AddDropdown(options)
    options = options or {}
    local ctrl = self:_row(options, "Dropdown")
    local w, items = self.Window, copy(options.Options or {})
    local seen = {}
    for _, item in ipairs(items) do
        assert(type(item) == "string" and not seen[item], "dropdown options must be unique strings")
        seen[item] = true
    end
    local hit = button(ctrl.Right, "", { TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.new(1, -26, 1, 0) })
    icon(ctrl.Right, "chevron", UDim2.new(1, -22, 0.5, -10))
    function ctrl:_normalize(v)
        if options.Multi then
            assert(type(v) == "table", "multi dropdown expects array")
            local selected, result = {}, {}
            for _, item in ipairs(v) do assert(seen[item], "unknown dropdown option"); selected[item] = true end
            for _, item in ipairs(items) do if selected[item] then table.insert(result, item) end end
            return result
        end
        assert(v == "" or seen[v], "unknown dropdown option")
        return v
    end
    function ctrl:_render()
        local label = options.Multi and table.concat(self.Value, ", ") or self.Value
        hit.Text = label ~= "" and label or "None"
        if self._refresh then self._refresh() end
    end
    function ctrl:SetOptions(values)
        local nextItems, nextSeen = copy(values), {}
        assert(type(nextItems) == "table", "dropdown options must be an array")
        for _, item in ipairs(nextItems) do
            assert(type(item) == "string" and not nextSeen[item], "dropdown options must be unique strings")
            nextSeen[item] = true
        end
        if w._popupControl == self then w:_closePopup() end
        items, seen = nextItems, nextSeen
        local selected
        if options.Multi then
            selected = {}
            for _, item in ipairs(self.Value) do if seen[item] then table.insert(selected, item) end end
        else selected = seen[self.Value] and self.Value or "" end
        self:Set(selected, true)
        return self
    end
    w:_connect(hit.Activated, function()
        local popup = w:_openPopup(ctrl.Right, 240, math.min(276, #items * (w.IsMobile and 44 or 32) + 12), ctrl)
        ctrl._refresh = nil
        if not popup then return end
        local scroll = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Field }, popup)
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
        local buttons = {}
        local function refresh()
            if not popup.Parent then return end
            for item, b in pairs(buttons) do
                local selected = options.Multi and table.find(ctrl.Value, item) ~= nil or ctrl.Value == item
                b.TextColor3 = selected and w.Accent or C.Text
                b.BackgroundTransparency = selected and 0 or 1
            end
        end
        ctrl._refresh = refresh
        for index, item in ipairs(items) do
            local b = round(button(scroll, "   " .. item, { Size = UDim2.new(1, -4, 0, w.IsMobile and 44 or 32), LayoutOrder = index,
                TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = C.Field }), 4)
            buttons[item] = b
            -- Popup-local signals die with the popup, not with the window.
            b.Activated:Connect(function()
                if w.Destroyed then return end
                if options.Multi then
                    local selected = ctrl:Get()
                    local at = table.find(selected, item)
                    if at then table.remove(selected, at) else table.insert(selected, item) end
                    ctrl:Set(selected)
                else ctrl:Set(item); w:_closePopup() end
            end)
        end
        refresh()
    end)
    ctrl:Set(options.Default or (options.Multi and {} or items[1] or ""), true)
    return ctrl
end

function Tab:AddKeybind(options)
    options = options or {}
    local ctrl = self:_row(options, "Keybind")
    local w = self.Window
    ctrl.Mode = options.Mode or "Press"
    assert(ctrl.Mode == "Press" or ctrl.Mode == "Hold" or ctrl.Mode == "Toggle", "invalid keybind mode")
    ctrl._trigger, ctrl.Callback = options.Callback, options.Changed
    local hit = button(ctrl.Right, "", { TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.new(1, 0, 1, 0) })
    icon(ctrl.Right, "keyboard", UDim2.new(0, 0, 0.5, -10))
    function ctrl:_normalize(v) return normalizeKey(v) end
    function ctrl:_render()
        hit.Text = w.IsMobile and (self.Mode == "Hold" and "Hold to activate" or "Tap to activate") or keyName(self.Value)
    end
    -- Changing a held binding must release its old action first.
    local baseSet = ctrl.Set
    function ctrl:Set(v, silent)
        local normalized = self:_normalize(v)
        if self._down then self._down = false; call(self._trigger, false, self.Value) end
        self._touchInput = nil
        return baseSet(self, normalized, silent)
    end
    w:_connect(hit.Activated, function()
        if w.IsMobile then
            if ctrl.Mode == "Toggle" then ctrl._down = not ctrl._down; call(ctrl._trigger, ctrl._down, ctrl.Value)
            elseif ctrl.Mode == "Press" then call(ctrl._trigger, true, ctrl.Value) end
            return
        end
        w:_cancelCapture()
        w._capture = ctrl
        hit.Text = "press a key..."
    end)
    w:_connect(hit.InputBegan, function(event)
        if w.IsMobile and ctrl.Mode == "Hold" and event.UserInputType == Enum.UserInputType.Touch and not ctrl._down then
            ctrl._down, ctrl._touchInput = true, event
            call(ctrl._trigger, true, ctrl.Value)
        end
    end)
    table.insert(w._keys, ctrl)
    ctrl:Set(options.Default or Enum.KeyCode.Unknown, true)
    return ctrl
end

local function colorValue(v, alpha)
    if typeof(v) == "Color3" then v = { Color = v, Alpha = alpha or 1 } end
    assert(type(v) == "table" and typeof(v.Color) == "Color3" and finite(v.Alpha), "expected {Color = Color3, Alpha = number}")
    local color = v.Color
    assert(finite(color.R) and finite(color.G) and finite(color.B), "invalid color")
    return { Color = Color3.new(math.clamp(color.R, 0, 1), math.clamp(color.G, 0, 1), math.clamp(color.B, 0, 1)),
        Alpha = math.clamp(v.Alpha, 0, 1) }
end

local function addColorPicker(tab, options, owner)
    options = options or {}
    local ctrl = tab:_row(options, "ColorPicker")
    local w = tab.Window
    if owner then
        ctrl.Gui:Destroy()
        ctrl.Gui, ctrl.Right, ctrl.Label = owner.Gui, owner.Right, owner.Label
        table.remove(tab.Rows)
        owner.Search = owner.Search .. " " .. ctrl.Name:lower()
        ctrl._attached = true
        ctrl._separator = nil
    end
    local hit = button(ctrl.Right, "", { TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12 })
    local swatch = round(frame(hit, { Position = UDim2.new(0, 6, 0.5, -7), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 0 }), 100)
    icon(hit, "pipette", UDim2.new(0, 28, 0.5, -10))
    function ctrl:_normalize(v)
        local value = colorValue(v)
        if options.Opacity == false then value.Alpha = 1 end
        return value
    end
    function ctrl:_render()
        swatch.BackgroundColor3 = self.Value.Color
        swatch.BackgroundTransparency = 1 - self.Value.Alpha
        hit.Text = self.Value.Color:ToHex():upper() .. "  " .. math.floor(self.Value.Alpha * 100 + 0.5) .. "%"
        if self._refresh then self._refresh() end
    end
    if owner then
        function ctrl:SetVisible(v) owner:SetVisible(v); return self end
    end
    w:_connect(hit.Activated, function()
        local popup = w:_openPopup(hit, 256, options.Opacity == false and 248 or 270, ctrl)
        ctrl._refresh = nil
        if not popup then return end
        text(popup, options.Name or "Color", { Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -28, 0, 30), TextSize = 12 })
        local sv = button(popup, "", { Position = UDim2.fromOffset(14, 38), Size = UDim2.fromOffset(228, 136),
            BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHSV(0, 1, 1) })
        local white = frame(sv, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1) })
        new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, white)
        local black = frame(sv, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = Color3.new() })
        new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, black)
        local cursor = ring(sv, 0, 0, 8, 8)
        cursor.AnchorPoint = Vector2.new(0.5, 0.5)
        local hue = round(button(popup, "", { Position = UDim2.fromOffset(14, 187), Size = UDim2.fromOffset(228, 12),
            BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1) }), 4)
        local keys = {}
        for i = 0, 6 do table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))) end
        new("UIGradient", { Color = ColorSequence.new(keys) }, hue)
        local hueMark = frame(hue, { Size = UDim2.fromOffset(3, 16), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 0, BackgroundColor3 = C.Text })
        local alpha = round(button(popup, "", { Position = UDim2.fromOffset(14, 211), Size = UDim2.fromOffset(228, 10),
            BackgroundTransparency = 0, BackgroundColor3 = C.Text }), 4)
        local alphaGradient = new("UIGradient", { Color = ColorSequence.new(C.Field, C.Text) }, alpha)
        local alphaMark = frame(alpha, { Size = UDim2.fromOffset(3, 14), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 0, BackgroundColor3 = C.Text })
        local hex = input(popup, "RRGGBB", { Position = UDim2.fromOffset(14, 234), Size = UDim2.fromOffset(144, 25) })
        local opacity = input(popup, "100%", { Position = UDim2.fromOffset(166, 234), Size = UDim2.fromOffset(76, 25) })
        if options.Opacity == false then
            alpha.Visible, opacity.Visible = false, false
            hex.Position, hex.Size = UDim2.fromOffset(14, 211), UDim2.fromOffset(228, 25)
        end
        local h, s, v = ctrl.Value.Color:ToHSV()
        ctrl._refresh = function()
            if not popup.Parent then return end
            local nh, ns, nv = ctrl.Value.Color:ToHSV()
            -- Preserve hue at zero saturation/value so the picker never jumps to red.
            if ns > 0 and nv > 0 then h = nh end
            if nv > 0 then s = ns end
            v = nv
            sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            cursor.Position = UDim2.fromScale(s, 1 - v)
            hueMark.Position = UDim2.fromScale(h, 0.5)
            alphaMark.Position = UDim2.fromScale(ctrl.Value.Alpha, 0.5)
            alphaGradient.Color = ColorSequence.new(C.Field, ctrl.Value.Color)
            hex.Text = "#" .. ctrl.Value.Color:ToHex():upper()
            opacity.Text = math.floor(ctrl.Value.Alpha * 100 + 0.5) .. "%"
        end
        local function bind(object, update)
            -- Avoid retaining destroyed popup instances in the window connection list.
            object.InputBegan:Connect(function(event)
                if w.Destroyed then return end
                if event.UserInputType == Enum.UserInputType.MouseButton1 or event.UserInputType == Enum.UserInputType.Touch then
                    w._drag = { Input = event, Update = update, Popup = popup }
                    update(event.Position)
                end
            end)
        end
        local function ratio(object, p)
            local offset = p - Vector3.new(object.AbsolutePosition.X, object.AbsolutePosition.Y, 0)
            return math.clamp(offset.X / math.max(1, object.AbsoluteSize.X), 0, 1),
                math.clamp(offset.Y / math.max(1, object.AbsoluteSize.Y), 0, 1)
        end
        bind(sv, function(p)
            local x, y = ratio(sv, p)
            ctrl:Set({ Color = Color3.fromHSV(h, x, 1 - y), Alpha = ctrl.Value.Alpha })
        end)
        bind(hue, function(p)
            h = ratio(hue, p)
            ctrl:Set({ Color = Color3.fromHSV(h, s, v), Alpha = ctrl.Value.Alpha })
        end)
        bind(alpha, function(p) ctrl:Set({ Color = ctrl.Value.Color, Alpha = ratio(alpha, p) }) end)
        hex.FocusLost:Connect(function()
            if w.Destroyed then return end
            local raw = hex.Text:gsub("#", "")
            if raw:match("^%x%x%x%x%x%x$") then
                ctrl:Set({ Color = Color3.fromHex(raw), Alpha = ctrl.Value.Alpha })
            else ctrl:_render() end
        end)
        opacity.FocusLost:Connect(function()
            if w.Destroyed then return end
            local n = tonumber((opacity.Text:gsub("%%", "")))
            if finite(n) then ctrl:Set({ Color = ctrl.Value.Color, Alpha = n / 100 }) else ctrl:_render() end
        end)
        ctrl._refresh()
    end)
    ctrl:Set(colorValue(options.Default or w.Accent, options.Alpha), true)
    if owner then owner._color = ctrl; w:_layoutRow(owner) end
    return ctrl
end

function Tab:AddColorPicker(options) return addColorPicker(self, options) end
function Control:AddColorPicker(options)
    assert(self.Kind == "Toggle" and not self._color, "one color picker per toggle")
    self._color = addColorPicker(self.Tab, options, self)
    return self._color
end

function Tab:AddTextbox(options)
    options = options or {}
    local ctrl = self:_row(options, "Textbox")
    local box = input(ctrl.Right, options.Placeholder or "Type...", { Position = UDim2.new(0, 0, 0.5, -15), Size = UDim2.new(1, 0, 0, 30) })
    function ctrl:_normalize(v) assert(type(v) == "string", "textbox expects string"); return v:sub(1, options.MaxLength or 512) end
    function ctrl:_render() box.Text = self.Value end
    self.Window:_connect(box.FocusLost, function() ctrl:Set(box.Text) end)
    ctrl:Set(options.Default or "", true)
    return ctrl
end

function Tab:AddButton(options)
    options = options or {}
    local ctrl = self:_row(options, "Button")
    local hit = round(button(ctrl.Right, options.Text or "Run", { BackgroundTransparency = 0, BackgroundColor3 = C.Field,
        Position = UDim2.new(1, -120, 0.5, -15), Size = UDim2.fromOffset(120, 30) }), 5)
    self.Window:_connect(hit.Activated, function() call(options.Callback) end)
    return ctrl
end

function Tab:AddLabel(value)
    local ctrl = self:_row({ Name = value, Flag = self.Name .. "/label/" .. tostring(#self.Rows + 1) }, "Label", 40)
    ctrl.Label.TextColor3 = C.Muted
    ctrl.Label.Size = UDim2.new(1, -36, 1, 0)
    return ctrl
end

function Window:GetConfig()
    local values = {}
    for _, ctrl in ipairs(self._order) do
        local value = ctrl:Get()
        if ctrl.Kind == "ColorPicker" then value = { Hex = value.Color:ToHex(), Alpha = value.Alpha }
        elseif ctrl.Kind == "Keybind" then
            value = (value.EnumType == Enum.KeyCode and "KeyCode." or "UserInputType.") .. value.Name
        end
        if value ~= nil and ctrl.Persistent then values[ctrl.Flag] = value end
    end
    return HttpService:JSONEncode({ Version = 1, Values = values })
end

function Window:LoadConfig(json, silent)
    local ok, err = pcall(function()
        assert(not self.Destroyed, "window destroyed")
        local data = HttpService:JSONDecode(json)
        assert(type(data) == "table" and data.Version == 1 and type(data.Values) == "table", "invalid config")
        local staged = {}
        for _, ctrl in ipairs(self._order) do
            local value = data.Values[ctrl.Flag]
            if value ~= nil and ctrl._normalize and ctrl.Persistent then
                if ctrl.Kind == "ColorPicker" then
                    assert(type(value) == "table" and type(value.Hex) == "string" and value.Hex:match("^%x%x%x%x%x%x$"), "invalid config color")
                    value = { Color = Color3.fromHex(value.Hex), Alpha = value.Alpha }
                end
                table.insert(staged, { ctrl, ctrl:_normalize(value) })
            end
        end
        -- Validate the entire config before changing any control.
        for _, entry in ipairs(staged) do entry[1]:Set(entry[2], true) end
        if not silent then
            for _, entry in ipairs(staged) do
                local ctrl, value = entry[1], entry[2]
                if self.Destroyed then break end
                if ctrl.Kind == "ColorPicker" then call(ctrl.Callback, value.Color, value.Alpha)
                else call(ctrl.Callback, copy(value)) end
            end
        end
    end)
    if ok then return true end
    return false, tostring(err)
end

function Window:SaveConfig(path)
    if type(writefile) ~= "function" then return false, "writefile is unavailable" end
    local ok, err = pcall(function() writefile(path or self.ConfigFile, self:GetConfig()) end)
    if ok then return true end
    return false, tostring(err)
end

function Window:LoadConfigFile(path, silent)
    if type(readfile) ~= "function" then return false, "readfile is unavailable" end
    local ok, result = pcall(readfile, path or self.ConfigFile)
    if not ok then return false, tostring(result) end
    return self:LoadConfig(result, silent)
end

local function profileName(name)
    assert(type(name) == "string", "profile name must be a string")
    name = name:match("^%s*(.-)%s*$")
    assert(#name > 0 and #name <= 96, "profile name must contain 1–96 bytes")
    assert(name:sub(1, 1) ~= "." and not name:find('[<>:"/\\|?*%c]')
        and not name:find("[%. ]$"), "invalid characters in profile name")
    local base = name:match("^([^%.]+)"):upper()
    assert(base ~= "CON" and base ~= "PRN" and base ~= "AUX" and base ~= "NUL"
        and not base:match("^COM[1-9]$") and not base:match("^LPT[1-9]$"), "reserved profile name")
    return name
end

local function configFolder(path)
    assert(type(path) == "string" and #path > 0, "invalid config folder")
    path = path:gsub("\\", "/"):gsub("/+$", "")
    assert(#path > 0 and path:sub(1, 1) ~= "/" and not path:find("//", 1, true), "config folder must be relative")
    for part in path:gmatch("[^/]+") do profileName(part) end
    return path
end

function Window:_profilePath(name)
    return self.ConfigFolder .. "/" .. profileName(name) .. ".json"
end

function Window:_ensureProfileFolder()
    assert(type(isfolder) == "function" and type(makefolder) == "function", "executor folder APIs are unavailable")
    local current = ""
    for part in self.ConfigFolder:gmatch("[^/]+") do
        current = current == "" and part or current .. "/" .. part
        if not isfolder(current) then makefolder(current) end
    end
end

function Window:ListProfiles()
    local ok, result = pcall(function()
        assert(type(listfiles) == "function" and type(isfolder) == "function", "executor listfiles/isfolder are unavailable")
        if not isfolder(self.ConfigFolder) then return {} end
        local names, seen = {}, {}
        for _, path in ipairs(listfiles(self.ConfigFolder)) do
            local normalized = path:gsub("\\", "/")
            local name = normalized:match("([^/]+)%.[jJ][sS][oO][nN]$")
            local valid = name and pcall(profileName, name)
            if valid and not seen[name:lower()] and (type(isfile) ~= "function" or isfile(path)) then
                table.insert(names, name)
                seen[name:lower()] = true
            end
        end
        table.sort(names, function(a, b) return a:lower() < b:lower() end)
        return names
    end)
    if ok then return result end
    return {}, tostring(result)
end

function Window:RefreshProfiles()
    local names, err = self:ListProfiles()
    if self._configUI then
        self._configUI.List:SetOptions(names)
        local selected = table.find(names, self.SelectedProfile) and self.SelectedProfile or ""
        self.SelectedProfile = selected ~= "" and selected or nil
        self._configUI.List:Set(selected, true)
        self._configUI.Status.Label.Text = err or (#names .. " saved profiles • " .. (selected ~= "" and selected or "none selected"))
    end
    return names, err
end

function Window:CreateProfile(name)
    local ok, err = pcall(function()
        assert(not self.Destroyed, "window destroyed")
        name = profileName(name)
        self:_ensureProfileFolder()
        assert(type(isfile) == "function", "executor isfile is unavailable")
        local path = self:_profilePath(name)
        assert(not isfile(path), "profile already exists")
        local saved, failure = self:SaveConfig(path)
        assert(saved, failure)
        self.SelectedProfile = name
        self:RefreshProfiles()
    end)
    if ok then return true end
    return false, tostring(err)
end

function Window:SaveProfile(name)
    local ok, err = pcall(function()
        assert(not self.Destroyed, "window destroyed")
        name = profileName(name or self.SelectedProfile)
        local path = self:_profilePath(name)
        assert(type(isfile) == "function" and isfile(path), "select an existing profile or create one first")
        local saved, failure = self:SaveConfig(path)
        assert(saved, failure)
        self.SelectedProfile = name
        self:RefreshProfiles()
    end)
    if ok then return true end
    return false, tostring(err)
end

function Window:LoadProfile(name, silent)
    local ok, err = pcall(function()
        assert(not self.Destroyed, "window destroyed")
        name = profileName(name or self.SelectedProfile)
        local loaded, failure = self:LoadConfigFile(self:_profilePath(name), silent)
        assert(loaded, failure)
        if self.Destroyed then return end
        self.SelectedProfile = name
        self:RefreshProfiles()
    end)
    if ok then return true end
    return false, tostring(err)
end

function Window:DeleteProfile(name)
    local ok, err = pcall(function()
        assert(not self.Destroyed, "window destroyed")
        name = profileName(name or self.SelectedProfile)
        local path = self:_profilePath(name)
        assert(type(isfile) == "function" and isfile(path), "profile not found")
        assert(type(delfile) == "function", "executor delfile is unavailable")
        delfile(path)
        if self.SelectedProfile == name then self.SelectedProfile = nil end
        self:RefreshProfiles()
    end)
    if ok then return true end
    return false, tostring(err)
end

function Window:AddConfigTab(options)
    if self._configUI then return self._configUI.Tab end
    options = options or {}
    local tab = self:AddTab({ Name = options.Name or "Config", Icon = "list" })
    local accent = tab:AddColorPicker({ Name = "Accent color", Flag = "__aero.ui.accent",
        Default = self.Accent, Opacity = false })
    local renderAccent = accent._render
    function accent:_render()
        renderAccent(self)
        self.Window:SetAccent(self.Value.Color)
    end
    local nameBox = tab:AddTextbox({ Name = "New profile name", Flag = "__aero.profile.name", Save = false,
        Placeholder = "My configuration", MaxLength = 96 })
    local selected = tab:AddDropdown({ Name = "Saved profiles", Flag = "__aero.profile.selected", Save = false,
        Options = {}, Default = "", Callback = function(name)
            self.SelectedProfile = name ~= "" and name or nil
            self._deleteConfirmation = nil
        end })
    local function report(ok, err, success) self:Notify(ok and success or err) end
    tab:AddButton({ Name = "Create profile", Text = "Create", Callback = function()
        local ok, err = self:CreateProfile(nameBox:Get()); report(ok, err, "Profile created")
    end })
    tab:AddButton({ Name = "Save selected", Text = "Save", Callback = function()
        local ok, err = self:SaveProfile(); report(ok, err, "Profile saved")
    end })
    tab:AddButton({ Name = "Load selected", Text = "Load", Callback = function()
        local ok, err = self:LoadProfile(); report(ok, err, "Profile loaded")
    end })
    tab:AddButton({ Name = "Delete selected", Text = "Delete", Callback = function()
        if not self.SelectedProfile then self:Notify("Select a profile first"); return end
        local confirmation = self._deleteConfirmation
        if not confirmation or confirmation.Name ~= self.SelectedProfile or os.clock() > confirmation.Expires then
            self._deleteConfirmation = { Name = self.SelectedProfile, Expires = os.clock() + 4 }
            self:Notify("Press Delete again within 4 seconds: " .. self.SelectedProfile)
            return
        end
        self._deleteConfirmation = nil
        local ok, err = self:DeleteProfile(); report(ok, err, "Profile deleted")
    end })
    tab:AddButton({ Name = "Refresh profiles", Text = "Refresh", Callback = function()
        local _, err = self:RefreshProfiles(); self:Notify(err or "Profile list refreshed")
    end })
    local status = tab:AddLabel("Loading profile list...")
    self._configUI = { Tab = tab, Name = nameBox, List = selected, Status = status, Accent = accent }
    self:RefreshProfiles()
    return tab
end

Aero._windows = {}

function Aero:CreateWindow(options)
    options = options or {}
    local id = options.Id or "AeroUI"
    local device = options.Device or "Auto"
    local name = windowName(options.Name or options.Title or "Aero")
    local scale = options.Scale or 1
    assert(finite(scale) and scale >= 0.5 and scale <= 2, "Scale must be between 0.5 and 2")
    assert(device == "Auto" or device == "PC" or device == "Phone", "Device must be Auto, PC or Phone")
    local folderId = tostring(id):gsub("[^%w_%-]", "_")
    if self._windows[id] then self._windows[id]:Destroy() end
    local w = setmetatable({ Id = id, Name = name, _requestedScale = scale, Width = options.Width or 620, Height = options.Height or 450,
        Accent = options.Accent or C.Accent, ConfigFile = options.ConfigFile or "aero-config.json",
        ConfigFolder = configFolder(options.ConfigFolder or ("Aero/configs/" .. folderId)),
        Device = device, IsMobile = false, _baseWidth = options.Width or 620, _baseHeight = options.Height or 450,
        ToggleKey = normalizeKey(options.ToggleKey or Enum.KeyCode.Insert),
        Tabs = {}, Controls = {}, Flags = {}, _connections = {}, _keys = {}, _order = {}, _notices = {},
        _accentTargets = setmetatable({}, { __mode = "k" }),
        _tweens = setmetatable({}, { __mode = "k" }) }, Window)
    assert(w.Width >= 580 and w.Height >= 350, "minimum window size is 580 x 350")
    local player = Players.LocalPlayer
    assert(player, "Aero must run on the client")
    local parent = options.Parent
    if not parent and type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok then parent = result end
    end
    parent = parent or player:WaitForChild("PlayerGui", 10)
    assert(parent, "PlayerGui unavailable")
    -- A new loadstring gets a new module table; removing the old GUI also triggers its cleanup.
    local old = parent:FindFirstChild(id)
    if old and old:IsA("ScreenGui") and old:GetAttribute("AeroUI") then old:Destroy() end
    w.Gui = new("ScreenGui", { Name = id, ResetOnSpawn = false, IgnoreGuiInset = true,
        DisplayOrder = options.DisplayOrder or 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parent)
    w.Gui:SetAttribute("AeroUI", true)
    w.Viewport = frame(w.Gui, { Name = "SafeViewport", Size = UDim2.fromScale(1, 1) })
    w.Root = frame(w.Viewport, { Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w.Width, w.Height) })
    w.Scale = new("UIScale", { Scale = 1 }, w.Root)
    -- Layered low-opacity outlines produce a soft shadow without texture downloads.
    for i = 4, 1, -1 do
        round(frame(w.Root, { BackgroundTransparency = 0.93, BackgroundColor3 = Color3.new(),
            Position = UDim2.fromOffset(-i * 4, -i * 3 + 6), Size = UDim2.new(1, i * 8, 1, i * 6), ZIndex = 0 }), 10 + i * 2)
    end
    w.Panel = round(frame(w.Root, { Name = "Panel", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 0, BackgroundColor3 = C.Background, ClipsDescendants = true }), 8)
    stroke(w.Panel, Color3.fromRGB(32, 34, 36))
    frame(w.Panel, { Size = UDim2.new(0, 60, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = C.Rail })
    w.TabList = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(1, 5), Size = UDim2.new(0, 58, 1, -10),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0 }, w.Panel)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, w.TabList)
    w.Header = frame(w.Panel, { Position = UDim2.fromOffset(60, 0), Size = UDim2.new(1, -60, 0, 74) })
    local drag = button(w.Header, "", { Size = UDim2.new(1, -295, 1, 0) })
    w.Title = text(w.Header, w.Name, { Position = UDim2.fromOffset(60, 16),
        Size = UDim2.new(1, -355, 0, 24), Font = Enum.Font.GothamMedium, TextSize = 17 })
    w.Subtitle = text(w.Header, "", { Position = UDim2.fromOffset(60, 40),
        Size = UDim2.new(1, -355, 0, 18), TextSize = 11, TextColor3 = C.Muted })
    w.Search = input(w.Header, "Search", { Position = UDim2.new(1, -292, 0, 20), Size = UDim2.fromOffset(180, 38),
        TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12 })
    round(w.Search, 100)
    new("UIPadding", { PaddingLeft = UDim.new(0, 40), PaddingRight = UDim.new(0, 12) }, w.Search)
    w.SearchIcon = icon(w.Header, "search", UDim2.new(1, -280, 0, 29))
    local save = round(button(w.Header, "", { BackgroundTransparency = 0, BackgroundColor3 = C.Field,
        Position = UDim2.new(1, -102, 0, 20), Size = UDim2.fromOffset(38, 38) }), 100)
    icon(save, "save")
    local close = button(w.Header, "", { Position = UDim2.new(1, -51, 0, 20), Size = UDim2.fromOffset(36, 38) })
    icon(close, "close")
    w.SaveButton, w.CloseButton, w.HeaderDrag = save, close, drag
    w.Overlay = frame(w.Root, { Name = "Overlay", Size = UDim2.fromScale(1, 1), ZIndex = 50 })
    w.ToastHost = frame(w.Viewport, { Name = "Notifications", AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -12, 1, -12), Size = UDim2.new(0, 320, 1, -24), ZIndex = 200 })
    w.Launcher = round(button(w.Viewport, "A", { Name = "MenuToggle", BackgroundTransparency = 0,
        BackgroundColor3 = C.Popup, Position = UDim2.fromOffset(12, 88), Size = UDim2.fromOffset(46, 46),
        TextSize = 20, Font = Enum.Font.GothamBold, TextColor3 = w.Accent, ZIndex = 150 }), 14)
    w:_accent(stroke(w.Launcher, w.Accent), "Color")
    w:_accent(w.Launcher, "TextColor3", function() return w.Root.Visible and w.Accent or C.Text end)
    w:SetTitle(w.Name)
    w:_bindDrag(w.Launcher, function(p)
        local active = w._drag
        if not active.Start then
            active.Start, active.Origin = p, w.Launcher.Position
            w._launcherMoved = false
        end
        local dx, dy = p.X - active.Start.X, p.Y - active.Start.Y
        if dx * dx + dy * dy >= 36 then w._launcherMoved = true end
        local screen = w.Viewport.AbsoluteSize
        w.Launcher.Position = UDim2.fromOffset(math.clamp(active.Origin.X.Offset + dx, 4, math.max(4, screen.X - 50)),
            math.clamp(active.Origin.Y.Offset + dy, 4, math.max(4, screen.Y - 50)))
    end)
    w:_connect(w.Launcher.Activated, function()
        if not w._launcherMoved then w:SetVisible(not w.Root.Visible) end
    end)
    w:_connect(w.Gui.Destroying, function() w._guiDestroying = true; w:Destroy() end)
    w:_connect(w.Search:GetPropertyChangedSignal("Text"), function() w:_filter() end)
    w:_connect(close.Activated, function() w:SetVisible(false) end)
    w:_connect(save.Activated, function()
        if not w.SelectedProfile then
            local tab = w:AddConfigTab()
            w:SelectTab(tab)
            w:Notify("Create or select a configuration profile")
            return
        end
        local ok, err = w:SaveProfile()
        w:Notify(ok and "Configuration saved" or err)
    end)
    w:_bindDrag(drag, function(p)
        local active = w._drag
        if not active.Start then active.Start, active.Position = p, w.Root.Position end
        local delta = p - active.Start
        local start = active.Position
        local screen = w.Viewport.AbsoluteSize
        local halfW, halfH = w.Width * w.Scale.Scale / 2, w.Height * w.Scale.Scale / 2
        local x = start.X.Scale * screen.X + start.X.Offset + delta.X
        local y = start.Y.Scale * screen.Y + start.Y.Offset + delta.Y
        w.Root.Position = UDim2.fromOffset(math.clamp(x, halfW, math.max(halfW, screen.X - halfW)),
            math.clamp(y, halfH, math.max(halfH, screen.Y - halfH)))
        w:_closePopup()
        -- Closing a popup clears _drag; retain the header drag until input ends.
        w._drag = active
    end)
    w:_connect(UIS.InputChanged, function(event)
        local active = w._drag
        if not active then return end
        if (active.Input.UserInputType == Enum.UserInputType.MouseButton1 and event.UserInputType == Enum.UserInputType.MouseMovement)
            or event == active.Input then active.Update(event.Position) end
    end)
    w:_connect(UIS.InputBegan, function(event, processed)
        local key = event.KeyCode ~= Enum.KeyCode.Unknown and event.KeyCode or event.UserInputType
        if w._capture then
            if UIS:GetFocusedTextBox() then return end
            local ctrl = w._capture
            if key == Enum.KeyCode.Escape then w:_cancelCapture(); return end
            if key == Enum.KeyCode.Backspace or key == Enum.KeyCode.Delete then
                w._capture = nil; ctrl:Set(Enum.KeyCode.Unknown); return
            end
            local ok, normalized = pcall(normalizeKey, key)
            if ok then w._capture = nil; ctrl:Set(normalized) end
            return
        end
        if w._popup and (event.UserInputType == Enum.UserInputType.MouseButton1 or event.UserInputType == Enum.UserInputType.Touch) then
            if not w:_inside(w._popup, event.Position) and not w:_inside(w._popupAnchor, event.Position) then w:_closePopup() end
        end
        if processed or UIS:GetFocusedTextBox() then return end
        if key == w.ToggleKey then w:SetVisible(not w.Root.Visible); return end
        for _, ctrl in ipairs(w._keys) do
            if ctrl.Value == key and ctrl.Value ~= Enum.KeyCode.Unknown then
                if ctrl.Mode == "Toggle" then
                    ctrl._down = not ctrl._down; call(ctrl._trigger, ctrl._down, key)
                elseif ctrl.Mode == "Hold" then
                    if not ctrl._down then ctrl._down = true; call(ctrl._trigger, true, key) end
                else call(ctrl._trigger, true, key) end
            end
        end
    end)
    w:_connect(UIS.InputEnded, function(event)
        if w._drag and (event == w._drag.Input or (event.UserInputType == Enum.UserInputType.MouseButton1
            and w._drag.Input.UserInputType == Enum.UserInputType.MouseButton1)) then w._drag = nil end
        local key = event.KeyCode ~= Enum.KeyCode.Unknown and event.KeyCode or event.UserInputType
        for _, ctrl in ipairs(w._keys) do
            if ctrl.Mode == "Hold" and (ctrl.Value == key or ctrl._touchInput == event) and ctrl._down then
                ctrl._down = false; call(ctrl._trigger, false, ctrl.Value)
                ctrl._touchInput = nil
            end
        end
    end)
    w:_connect(UIS.WindowFocusReleased, function() w._drag = nil; w:_releaseKeys(); w:_cancelCapture() end)
    w:_createResizeHandles()
    local function fit(reason)
        local resizing = reason == "resize"
        local full = w.Gui.AbsoluteSize
        local topLeft, bottomRight = Vector2.new(0, 0), Vector2.new(0, 0)
        pcall(function() topLeft, bottomRight = game:GetService("GuiService"):GetGuiInset() end)
        w.Viewport.Position = UDim2.fromOffset(topLeft.X, topLeft.Y)
        w.Viewport.Size = UDim2.new(1, -topLeft.X - bottomRight.X, 1, -topLeft.Y - bottomRight.Y)
        local size = Vector2.new(math.max(1, full.X - topLeft.X - bottomRight.X), math.max(1, full.Y - topLeft.Y - bottomRight.Y))
        local mobile = device == "Phone" or (device == "Auto" and UIS.TouchEnabled and (not UIS.KeyboardEnabled or size.X < 700))
        if mobile ~= w.IsMobile then w:_releaseKeys(); w:_cancelCapture() end
        w.IsMobile = mobile == true
        if resizing and w.IsMobile then
            w.Width, w.Height = w._mobileWidth, w._mobileHeight
        elseif w.IsMobile then
            w.Width = math.max(280, math.min(w._mobileWidth or (size.X > size.Y and 620 or 420), size.X - 24))
            w.Height = math.max(320, math.min(w._mobileHeight or options.MobileHeight or 640, size.Y - 24))
        else w.Width, w.Height = w._baseWidth, w._baseHeight end
        w.Root.Size = UDim2.fromOffset(w.Width, w.Height)
        if not resizing then
            w.Scale.Scale = math.max(0.1, math.min(w._requestedScale, (size.X - 24) / w.Width, (size.Y - 24) / w.Height))
            w.Root.Position = UDim2.fromScale(0.5, 0.5)
        end
        w:_layoutResizeHandles()
        w.Header.Size = UDim2.new(1, -60, 0, w.IsMobile and 104 or 74)
        if w.IsMobile then
            w.Title.Position, w.Title.Size = UDim2.fromOffset(46, 6), UDim2.new(1, -150, 0, 24)
            w.Subtitle.Position, w.Subtitle.Size = UDim2.fromOffset(46, 30), UDim2.new(1, -150, 0, 18)
            w.Search.Position, w.Search.Size = UDim2.fromOffset(12, 56), UDim2.new(1, -24, 0, 38)
            w.SearchIcon.Position = UDim2.fromOffset(24, 65)
            drag.Size = UDim2.new(1, -106, 0, 56)
        else
            w.Title.Position, w.Title.Size = UDim2.fromOffset(60, 16), UDim2.new(1, -355, 0, 24)
            w.Subtitle.Position, w.Subtitle.Size = UDim2.fromOffset(60, 40), UDim2.new(1, -355, 0, 18)
            w.Search.Position, w.Search.Size = UDim2.new(1, -292, 0, 20), UDim2.fromOffset(180, 38)
            w.SearchIcon.Position = UDim2.new(1, -280, 0, 29)
            drag.Size = UDim2.new(1, -295, 1, 0)
        end
        save.Position = UDim2.new(1, -102, 0, w.IsMobile and 9 or 20)
        close.Position = UDim2.new(1, -51, 0, w.IsMobile and 9 or 20)
        if w.TitleIcon then w.TitleIcon.Position = UDim2.fromOffset(w.IsMobile and 14 or 22, w.IsMobile and 18 or 27) end
        for _, tab in ipairs(w.Tabs) do
            tab.Page.Position = UDim2.fromOffset(80, w.IsMobile and 108 or 82)
            tab.Page.Size = UDim2.new(1, -94, 1, w.IsMobile and -136 or -110)
        end
        if not resizing then
            for _, ctrl in ipairs(w._order) do w:_layoutRow(ctrl) end
        end
        w.ToastHost.Size = UDim2.new(0, math.min(320, math.max(1, size.X - 24)), 1, -24)
        w.Launcher.Position = UDim2.fromOffset(math.clamp(w.Launcher.Position.X.Offset, 4, math.max(4, size.X - 50)),
            math.clamp(w.Launcher.Position.Y.Offset, 4, math.max(4, size.Y - 50)))
        while #w._notices > math.clamp(math.floor((size.Y - 24) / 88), 1, 4) do w:_dismissNotice(w._notices[1]) end
        w:_closePopup()
        if not resizing then w._drag = nil end
    end
    w._fit = fit
    w:_connect(w.Gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
    w:_connect(UIS:GetPropertyChangedSignal("TouchEnabled"), fit)
    w:_connect(UIS:GetPropertyChangedSignal("KeyboardEnabled"), fit)
    fit()
    self._windows[id] = w
    return w
end

return Aero
