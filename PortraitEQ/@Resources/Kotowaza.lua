local TOTAL = 30
local idx = 1

function Initialize()
    local t = os.date("*t")
    idx = ((t.yday - 1) % TOTAL) + 1
    ApplyCurrent()
end

function Update()
    return idx
end

function ApplyCurrent()
    local i = tostring(idx)
    SKIN:Bang("!SetOption", "MeterKanji",   "Text", "#K"  .. i .. "#")
    SKIN:Bang("!SetOption", "MeterKMean",   "Text", "#KM" .. i .. "#")
    SKIN:Bang("!SetOption", "MeterJP",      "Text", "#JP" .. i .. "#")
    SKIN:Bang("!SetOption", "MeterRomaji",  "Text", "#R"  .. i .. "#")
    SKIN:Bang("!SetOption", "MeterEnglish", "Text", "#EN" .. i .. "#")
    SKIN:Bang("!SetOption", "MeterCount",   "Text", string.format("%02d / %02d", idx, TOTAL))
    SKIN:Bang("!UpdateMeter", "*")
    SKIN:Bang("!Redraw")
end

function NextProverb()
    idx = (idx % TOTAL) + 1
    ApplyCurrent()
end

function PrevProverb()
    idx = ((idx - 2) % TOTAL) + 1
    ApplyCurrent()
end