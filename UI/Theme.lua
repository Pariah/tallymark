-- Tallymark's look: the Ledger theme from Xlibris (options window) plus the board's own colours, fonts and glyphs. The
-- accent is the player's pick (TM.Accent); the TOC's amber is only the default.
-- Media/ holds Tabler outline icons (MIT) rasterised to white TGAs and the tally mark.
local ADDON, TM = ...

local T = Xlibris.Theme(ADDON)
TM.Theme = T

T.BG = { 0.067, 0.071, 0.082 }     -- board window
T.SIDEBAR = { 0.051, 0.055, 0.063 } -- board drop menus
T.CARD = { 1, 1, 1, 0.028 }         -- board rows
T.DISC = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask" -- a white disc
T.TALLY, T.TALLY_BIG = T.LOGO, T.LOGO_BIG -- the logo mark, and the header watermark

T.C.boneFill = T.Hex("CFC8BA")
T.C.borderStrong = { 1, 1, 1, 0.30 }

--------------------------------------------------------------------------------
-- Board fonts (Board > Display > Font)
--------------------------------------------------------------------------------
T.FONTS = {
    manrope = { "Manrope", T.UI.semibold },
    plexmono = { "IBM Plex Mono", T.UI.mono },
    arialn = { "Arial Narrow", "Fonts\\ARIALN.TTF" },
    friz = { "Friz Quadrata", "Fonts\\FRIZQT__.TTF" },
    morpheus = { "Morpheus", "Fonts\\MORPHEUS.TTF" },
    skurri = { "Skurri", "Fonts\\SKURRI.TTF" },
}
T.FONT_ORDER = { "manrope", "plexmono", "arialn", "friz", "morpheus", "skurri" }
T.FONT_VALUES = {}
for k, f in pairs(T.FONTS) do T.FONT_VALUES[k] = f[1] end

T.ACCENTS = {
    amber = { "Amber", 0.93, 0.64, 0.28 },
    ember = { "Ember", 0.94, 0.38, 0.30 },
    teal = { "Teal", 0.25, 0.78, 0.80 },
    violet = { "Violet", 0.62, 0.50, 0.95 },
    lime = { "Lime", 0.62, 0.86, 0.32 },
    bone = { "Bone", 0.86, 0.83, 0.76 },
}
T.ACCENT_ORDER = { "amber", "ember", "teal", "violet", "lime", "bone" }
T.ACCENT_VALUES = {}
for k, a in pairs(T.ACCENTS) do T.ACCENT_VALUES[k] = a[1] end

function T.FontPath()
    local key = TM.db and TM.db.settings.board.font
    local f = T.FONTS[key] or T.FONTS.manrope
    return f[2]
end

-- Arial Narrow sits small; the others are nudged down to match it.
local SIZE_SCALE = { manrope = 0.98, plexmono = 0.94, arialn = 1.08, friz = 0.92, morpheus = 1.0, skurri = 0.95 }

function T.SetFont(fs, size)
    local key = TM.db and TM.db.settings.board.font or "manrope"
    fs:SetFont(T.FontPath(), math.floor(size * (SIZE_SCALE[key] or 1) + 0.5), "")
end

function T.Font(parent, size, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    T.SetFont(fs, size)
    fs:SetTextColor(1, 1, 1, 0.92)
    T.TextShadow(fs, 0.5) -- one screen pixel down-right, kept there through scale changes
    fs:SetWordWrap(false)
    return fs
end

function T.Fill(frame, r, g, b, a, layer, sub)
    local tex = frame:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
    tex:SetColorTexture(r, g, b, a or 1)
    return tex
end

-- A 1-pixel rule along one edge of frame.
function T.Line(frame, edge, r, g, b, a, layer)
    local tex = frame:CreateTexture(nil, layer or "BORDER")
    tex:SetColorTexture(r, g, b, a)
    if edge == "TOP" or edge == "BOTTOM" then
        tex:SetPoint(edge .. "LEFT")
        tex:SetPoint(edge .. "RIGHT")
        T.Hairline(tex)
    else
        tex:SetPoint("TOP" .. edge)
        tex:SetPoint("BOTTOM" .. edge)
        T.Hairline(tex, true)
    end
    return tex
end

function T.Border(frame, r, g, b, a)
    local lines = {}
    for i, edge in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do lines[i] = T.Line(frame, edge, r, g, b, a) end
    return lines
end

--------------------------------------------------------------------------------
-- Glyphs: small icons built from rotated line textures, so they take any colour and stay crisp at any scale.
--------------------------------------------------------------------------------
local function Bar(host, len, thick, cx, cy, deg)
    local t = host:CreateTexture(nil, "ARTWORK")
    t:SetColorTexture(1, 1, 1, 1)
    t:SetSize(len, thick)
    t:SetPoint("CENTER", host, "CENTER", cx, cy)
    if deg ~= 0 then t:SetRotation(math.rad(deg)) end
    host.bars[#host.bars + 1] = t
    return t
end

local DIR = { down = 0, right = 90, up = 180, left = -90 }

local function PlaceChevron(g, dir)
    local th = math.rad(DIR[dir] or 0)
    local h = g.size * 0.22
    local arms = { { -h, 0, -45 }, { h, 0, 45 } }
    for i, a in ipairs(arms) do
        local x, y = a[1], a[2]
        local rx, ry = x * math.cos(th) - y * math.sin(th), x * math.sin(th) + y * math.cos(th)
        local bar = g.bars[i]
        bar:ClearAllPoints()
        bar:SetPoint("CENTER", g, "CENTER", rx, ry)
        bar:SetRotation(math.rad(a[3] + (DIR[dir] or 0)))
    end
    g.dir = dir
end

-- kind: "close" (x), "menu" (three lines), "plus", "chevron" (dir: down|up|left|right), "dot".
function T.Glyph(parent, kind, size, dir)
    local g = CreateFrame("Frame", nil, parent)
    g:SetSize(size, size)
    g.size, g.bars = size, {}
    local thick = math.max(size / 9, 1.4)
    if kind == "close" then
        Bar(g, size * 1.1, thick, 0, 0, 45)
        Bar(g, size * 1.1, thick, 0, 0, -45)
    elseif kind == "menu" then
        for i = -1, 1 do Bar(g, size * 0.9, thick, 0, i * size * 0.3, 0) end
    elseif kind == "plus" then
        Bar(g, size * 0.8, thick, 0, 0, 0)
        Bar(g, size * 0.8, thick, 0, 0, 90)
    elseif kind == "chevron" then
        Bar(g, size * 0.62, thick, 0, 0, 0)
        Bar(g, size * 0.62, thick, 0, 0, 0)
        PlaceChevron(g, dir or "down")
        g.SetDir = PlaceChevron
    elseif kind == "dot" then
        local t = g:CreateTexture(nil, "ARTWORK")
        t:SetTexture(T.DISC)
        t:SetAllPoints()
        g.bars[1] = t
    end
    function g:SetColor(r, gg, b, a)
        for _, bar in ipairs(self.bars) do bar:SetVertexColor(r, gg, b, a or 1) end
    end
    g:SetColor(1, 1, 1, 0.55)
    return g
end

-- A glyph button that brightens on hover. tip: string or function(tooltip).
function T.GlyphButton(parent, kind, size, tip, onClick, dir)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(size + 8, size + 8)
    b.glyph = T.Glyph(b, kind, size, dir)
    b.glyph:SetPoint("CENTER")
    b.glyph:EnableMouse(false)
    b.alpha = 0.55
    b:SetScript("OnEnter", function(self)
        local r, g, bl = TM.Accent()
        self.glyph:SetColor(r, g, bl, 1)
        if tip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            if type(tip) == "function" then tip(GameTooltip) else GameTooltip:SetText(tip, 1, 1, 1) end
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function(self)
        self.glyph:SetColor(1, 1, 1, self.alpha)
        GameTooltip:Hide()
    end)
    b:SetScript("OnClick", onClick)
    return b
end
