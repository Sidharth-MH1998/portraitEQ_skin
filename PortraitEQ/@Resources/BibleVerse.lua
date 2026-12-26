local TOTAL = 30
local AUTO_MINUTES = 30
local idx = 1
local prevIdx = 1
local ticks = 0

function Initialize()
    math.randomseed(os.time() + math.floor(os.clock() * 1000))
    -- Warm up RNG
    math.random(); math.random(); math.random()
    idx = math.random(1, TOTAL)
    prevIdx = idx
    ticks = 0
    ApplyCurrent()
end

function Update()
    ticks = ticks + 1
    if ticks >= AUTO_MINUTES then
        ticks = 0
        RandomVerse()
    end
    return idx
end

function ApplyCurrent()
    local i = tostring(idx)
    SKIN:Bang("!SetOption", "MeterThemeLbl", "Text", "#T" .. i .. "#")
    SKIN:Bang("!SetOption", "MeterVerse",    "Text", "#V" .. i .. "#")
    SKIN:Bang("!SetOption", "MeterRef",      "Text", "#R" .. i .. "#")
    SKIN:Bang("!SetOption", "MeterNote",     "Text", "#N" .. i .. "#")
    SKIN:Bang("!SetOption", "MeterCount",    "Text", string.format("%02d / %02d", idx, TOTAL))
    SKIN:Bang("!UpdateMeter", "*")
    SKIN:Bang("!Redraw")
end

function RandomVerse()
    prevIdx = idx
    local n = idx
    while n == idx do
        n = math.random(1, TOTAL)
    end
    idx = n
    ticks = 0
    ApplyCurrent()
end

function NextVerse()
    RandomVerse()
end

function PrevVerse()
    local tmp = idx
    idx = prevIdx
    prevIdx = tmp
    ticks = 0
    ApplyCurrent()
end