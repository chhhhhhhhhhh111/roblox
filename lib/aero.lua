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

-- Vector icons keep the interface independent of image asset permissions.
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
    local x = math.clamp(p.X / scale + anchor.AbsoluteSize.X / scale - width, 68, self.Width - width - 10)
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
        self._drag = { Input = event, Update = update }
        update(event.Position)
    end)
end

function Window:SetVisible(visible)
    if self.Destroyed then return end
    self.Root.Visible = visible == true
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
    self._drag, self._capture = nil, nil
    if self.Gui and not self._guiDestroying then self.Gui:Destroy() end
    if Aero._windows[self.Id] == self then Aero._windows[self.Id] = nil end
end

function Window:Notify(message)
    if self.Destroyed then return end
    self._noticeSerial = (self._noticeSerial or 0) + 1
    local serial = self._noticeSerial
    self.Notice.Text, self.Notice.Visible = tostring(message), true
    task.delay(3, function()
        if not self.Destroyed and serial == self._noticeSerial then self.Notice.Visible = false end
    end)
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
    self.Title.Text = tab.Name
    if self.TitleIcon then self.TitleIcon:Destroy() end
    self.TitleIcon = icon(self.Header, tab.Icon, UDim2.fromOffset(22, 27))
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
    icon(tab.Indicator, tab.Icon)
    tab.Page = new("ScrollingFrame", { Name = tab.Name, BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(80, 82), Size = UDim2.new(1, -94, 1, -98), CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Field,
        Visible = false, ScrollingDirection = Enum.ScrollingDirection.Y }, self.Panel)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, tab.Page)
    new("UIPadding", { PaddingRight = UDim.new(0, 9), PaddingBottom = UDim.new(0, 6) }, tab.Page)
    self:_connect(railButton.Activated, function() self:SelectTab(tab) end)
    self:_connect(railButton.MouseEnter, function() self:Notify(tab.Name) end)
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
        Name = options.Name or kind, Callback = options.Callback, Visible = true }, Control)
    ctrl.Gui = frame(self.Page, { Name = ctrl.Name, Size = UDim2.new(1, 0, 0, height or 56), LayoutOrder = #self.Rows + 1 })
    ctrl.Search = ctrl.Name:lower()
    frame(ctrl.Gui, { BackgroundTransparency = 0, BackgroundColor3 = C.Line,
        Position = UDim2.new(0, 36, 1, -1), Size = UDim2.new(1, -36, 0, 1) })
    ctrl.Label = text(ctrl.Gui, ctrl.Name, { Position = UDim2.fromOffset(36, 0), Size = UDim2.new(0.5, -36, 1, 0) })
    ctrl.Right = frame(ctrl.Gui, { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1) })
    w.Controls[id] = ctrl
    table.insert(w._order, ctrl)
    table.insert(self.Rows, ctrl)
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
    local box = round(frame(hit, { BackgroundColor3 = w.Accent, Position = UDim2.new(0, 1, 0.5, -9), Size = UDim2.fromOffset(18, 18) }), 5)
    local border = stroke(box, C.Field)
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
    return ctrl
end

function Tab:AddSlider(options)
    options = options or {}
    local ctrl = self:_row(options, "Slider")
    local w = self.Window
    local min, max, step = options.Min or 0, options.Max or 100, options.Step or 1
    assert(finite(min) and finite(max) and max > min and finite(step) and step > 0, "invalid slider range")
    local valueBox = input(ctrl.Right, "", { BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0.5, -15),
        Size = UDim2.new(1, -174, 0, 30), TextXAlignment = Enum.TextXAlignment.Right })
    local hit = button(ctrl.Right, "", { Position = UDim2.new(1, -156, 0.5, -16), Size = UDim2.fromOffset(156, 32) })
    local track = round(frame(hit, { Position = UDim2.new(0, 0, 0.5, -2), Size = UDim2.new(1, 0, 0, 4),
        BackgroundTransparency = 0, BackgroundColor3 = C.Field }), 10)
    local fill = round(frame(track, { BackgroundTransparency = 0, BackgroundColor3 = w.Accent, Size = UDim2.fromScale(0, 1) }), 10)
    local knob = round(frame(track, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromScale(0, 0.5), BackgroundTransparency = 0, BackgroundColor3 = w.Accent }), 20)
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
    w:_connect(hit.Activated, function()
        local popup = w:_openPopup(ctrl.Right, 240, math.min(238, #items * 32 + 12), ctrl)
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
            local b = round(button(scroll, "   " .. item, { Size = UDim2.new(1, -4, 0, 32), LayoutOrder = index,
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
    function ctrl:_render() hit.Text = keyName(self.Value) end
    -- Changing a held binding must release its old action first.
    local baseSet = ctrl.Set
    function ctrl:Set(v, silent)
        local normalized = self:_normalize(v)
        if self._down then self._down = false; call(self._trigger, false, self.Value) end
        return baseSet(self, normalized, silent)
    end
    w:_connect(hit.Activated, function()
        w:_cancelCapture()
        w._capture = ctrl
        hit.Text = "press a key..."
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
    end
    local hit = button(ctrl.Right, "", { TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12 })
    local swatch = round(frame(hit, { Position = UDim2.new(0, 6, 0.5, -7), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 0 }), 100)
    icon(hit, "pipette", UDim2.new(0, 28, 0.5, -10))
    function ctrl:_normalize(v) return colorValue(v) end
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
        local popup = w:_openPopup(hit, 256, 270, ctrl)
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
        if value ~= nil then values[ctrl.Flag] = value end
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
            if value ~= nil and ctrl._normalize then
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

Aero._windows = {}

function Aero:CreateWindow(options)
    options = options or {}
    local id = options.Id or "AeroUI"
    if self._windows[id] then self._windows[id]:Destroy() end
    local w = setmetatable({ Id = id, Width = options.Width or 620, Height = options.Height or 450,
        Accent = options.Accent or C.Accent, ConfigFile = options.ConfigFile or "aero-config.json",
        ToggleKey = normalizeKey(options.ToggleKey or Enum.KeyCode.Insert),
        Tabs = {}, Controls = {}, Flags = {}, _connections = {}, _keys = {}, _order = {},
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
    w.Root = frame(w.Gui, { Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5),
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
    w.Title = text(w.Header, options.Title or "Visuals", { Position = UDim2.fromOffset(60, 0),
        Size = UDim2.new(1, -355, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 17 })
    w.Search = input(w.Header, "Search", { Position = UDim2.new(1, -292, 0, 20), Size = UDim2.fromOffset(180, 38),
        TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12 })
    round(w.Search, 100)
    new("UIPadding", { PaddingLeft = UDim.new(0, 40), PaddingRight = UDim.new(0, 12) }, w.Search)
    icon(w.Header, "search", UDim2.new(1, -280, 0, 29))
    local save = round(button(w.Header, "", { BackgroundTransparency = 0, BackgroundColor3 = C.Field,
        Position = UDim2.new(1, -102, 0, 20), Size = UDim2.fromOffset(38, 38) }), 100)
    icon(save, "save")
    local close = button(w.Header, "", { Position = UDim2.new(1, -51, 0, 20), Size = UDim2.fromOffset(36, 38) })
    icon(close, "close")
    w.Overlay = frame(w.Root, { Name = "Overlay", Size = UDim2.fromScale(1, 1), ZIndex = 50 })
    w.Notice = round(text(w.Root, "", { Position = UDim2.new(0, 60, 1, 12), Size = UDim2.new(1, -60, 0, 32),
        BackgroundTransparency = 0, BackgroundColor3 = C.Popup, TextXAlignment = Enum.TextXAlignment.Center,
        TextSize = 12, Visible = false, ZIndex = 100 }), 6)
    w:_connect(w.Gui.Destroying, function() w._guiDestroying = true; w:Destroy() end)
    w:_connect(w.Search:GetPropertyChangedSignal("Text"), function() w:_filter() end)
    w:_connect(close.Activated, function() w:SetVisible(false) end)
    w:_connect(save.Activated, function()
        local ok, err = w:SaveConfig()
        w:Notify(ok and "Configuration saved" or err)
    end)
    w:_bindDrag(drag, function(p)
        local active = w._drag
        if not active.Start then active.Start, active.Position = p, w.Root.Position end
        local delta = p - active.Start
        local start = active.Position
        local screen = w.Gui.AbsoluteSize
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
            if ctrl.Mode == "Hold" and ctrl.Value == key and ctrl._down then
                ctrl._down = false; call(ctrl._trigger, false, key)
            end
        end
    end)
    w:_connect(UIS.WindowFocusReleased, function() w._drag = nil; w:_releaseKeys(); w:_cancelCapture() end)
    local function fit()
        local size = w.Gui.AbsoluteSize
        w.Scale.Scale = math.max(0.1, math.min(options.Scale or 1, (size.X - 24) / w.Width, (size.Y - 48) / w.Height))
        w.Root.Position = UDim2.fromScale(0.5, 0.5)
        w:_closePopup()
    end
    w:_connect(w.Gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
    fit()
    self._windows[id] = w
    return w
end

return Aero
