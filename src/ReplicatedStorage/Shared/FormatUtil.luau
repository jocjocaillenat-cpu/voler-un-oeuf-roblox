local FormatUtil = {}
local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi" }
function FormatUtil.Number(n: number): string
	n = tonumber(n) or 0
	if n < 1000 then return tostring(math.floor(n)) end
	local idx = 1
	while n >= 1000 and idx < #SUFFIXES do n /= 1000; idx += 1 end
	return string.format("%.2f%s", n, SUFFIXES[idx])
end
function FormatUtil.Timer(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end
return FormatUtil
