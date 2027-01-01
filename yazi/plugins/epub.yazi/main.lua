local epub = require("preview-epub")
local M = { peek = epub.peek, seek = epub.seek }

-- Render only the first page on demand. Fall back to Calibre without MuPDF.
function M:preload(job)
	local cache = ya.file_cache(job)
	if not cache or fs.cha(cache) then
		return
	end

	-- stylua: ignore
	local output = Command("mutool"):arg({
		"draw", "-q", "-F", "png", "-o", "-",
		"-w", rt.preview.max_width, "-h", rt.preview.max_height,
		tostring(job.file.path), "1",
	}):stdout(Command.PIPED):output()
	if not output then
		return epub:preload(job)
	elseif not output.status.success then
		return Err("MuPDF could not render the first page")
	elseif not fs.write(cache, output.stdout) then
		return Err("Failed to cache EPUB preview")
	end
end

return M
