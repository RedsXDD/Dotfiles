local M = {}

function M:peek(job)
	local start, cache = os.clock(), ya.file_cache(job)
	if not cache then
		return
	end

	local ok, err, bound = self:preload(job)
	if bound and bound > 0 then
		return ya.emit("peek", { bound - 1, only_if = job.file.url, upper_bound = true })
	elseif not ok or err then
		return ya.preview_widget(job, err)
	end

	ya.sleep(math.max(0, rt.preview.image_delay / 1000 + start - os.clock()))

	_, err = ya.image_show(cache, job.area)
	ya.preview_widget(job, err and ui.Text(err):area(job.area))
end

function M:seek(job)
	local h = cx.active.current.hovered
	if h and h.url == job.file.url then
		local step = ya.clamp(-1, job.units, 1)
		ya.emit("peek", { math.max(0, cx.active.preview.skip + step), only_if = job.file.url })
	end
end

function M:preload(job)
	local cache = ya.file_cache(job)
	if not cache or fs.cha(cache) then
		return true
	end

	local dvi, dvi_err = Command("dvips")
		:arg({
			"-q",
			"-l",
			job.skip + 1,
			"-o",
			"/dev/stdout",
			"-D",
			"800",
			tostring(job.file.url),
		})
		:stdout(Command.PIPED)
		:spawn()

	if not dvi or dvi_err then
		return nil, Err("Failed to preconvert `%s` to postscript, error: %s", job.file.name, dvi_err)
	end

	local gs, gs_err = Command("gs")
		:arg({
			"-q",
			"-r800",
			"-dSAFER",
			"-dBATCH",
			"-dNOPAUSE",
			"-dCompatibilityLevel=1.5",
			"-dPDFSETTINGS=/prepress",
			"-sDEVICE=pdfwrite",
			"-sOutputFile=%stdout%",
			"-",
		})
		---@diagnostic disable-next-line: param-type-mismatch
		:stdin(dvi:take_stdout())
		:stdout(Command.PIPED)
		:spawn()

	if not gs or gs_err then
		return nil, Err("Failed to preconvert `%s` to pdf, error: %s", job.file.name, gs_err)
	end

	local output, err = Command("pdftoppm")
		:arg({
			"-f",
			job.skip + 1,
			"-l",
			job.skip + 1,
			"-singlefile",
			"-jpeg",
			"-jpegopt",
			"quality=" .. rt.preview.image_quality,
			"-",
			tostring(cache),
		})
		:stdin(gs:take_stdout())
		:output()

	if not output then
		return true, Err("Failed to start `pdftoppm`, error: %s", err)
	elseif not output.status.success then
		local pages = job.skip > 0 and tonumber(output.stderr:match("the last page %((%d+)%)"))
		return true, Err("Failed to convert PDF to image, stderr: %s", output.stderr), pages
	end

	return ya.image_precache(Url(cache .. ".jpg"), cache)
end

return M
