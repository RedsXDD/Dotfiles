--- @diagnostic disable: unnecessary-if, redundant-parameter
--- vis-mason: a minimal, mason.nvim-inspired package installer for the vis editor.
---
--- Setup:
---   1. Save this file as ~/.config/vis/plugins/vis-mason/init.lua
---   2. In ~/.config/vis/visrc.lua (after `require('vis')`):
---        local mason = require('plugins/vis-mason')
---        --- optional configuration (these are the defaults):
---        --- mason.cache_dir     = (os.getenv("XDG_CACHE_HOME") or os.getenv("HOME") .. "/.cache") .. "/vis/mason"
---        --- mason.bin_path      = mason.cache_dir .. "/bin"
---        --- mason.packages_path = mason.cache_dir .. "/packages"
---        --- mason.python        = "python3"
---        --- mason.ensure_installed = { "stylua", "shellcheck" }
---
---   3. Put the bin dir on your PATH (e.g. in ~/.profile):
---        export PATH="$HOME/.cache/vis/mason/bin:$PATH"
---
--- Usage:
---   :mason-install stylua
---   :mason-install shellcheck bash-language-server yamllint
---   :mason-update                  -- every installed package
---   :mason-update stylua yamllint  -- only the named packages
---   :mason-uninstall stylua
---   :mason-purge                   -- every installed package
---   :mason-list
---
--- The package name is a directory under
--- https://github.com/mason-org/mason-registry/tree/main/packages ; it's
--- package.yaml is fetched, the release asset for your platform is selected,
--- downloaded, unpacked into <packages_path>/<name>, and the executables declared
--- in the package's `bin:` mapping are symlinked into mason.bin_path.
---
--- :mason-uninstall removes the package directory and only those symlinks in
--- mason.bin_path that still point into it (verified with readlink), so links
--- owned by other packages or by you are never touched. :mason-purge does the
--- same for every subdirectory of mason.packages_path.
---
--- :mason-update compares each package's installed version (from it's receipt)
--- with the version pinned in the registry and reinstalls only the outdated
--- ones; a missing receipt/version counts as outdated. With no arguments it
--- checks every installed package, otherwise only the ones named in argv.
---
--- mason.get_bin(prog) resolves an executable name to a full path for use
--- from visrc.lua (e.g. vis-lspc / vis-format): system PATH first, then
--- vis-mason's own installs, then mason.nvim's default bin dir. It never
--- installs anything; when the executable is not found it shows a message
--- and returns nil.
---
--- Supported sources: pkg:github (release assets), pkg:npm, pkg:pypi,
--- pkg:golang, pkg:cargo, pkg:generic (download). Requires curl or wget, plus
--- tar/gzip/unzip for archives and npm / python3 / go / cargo for the respective
--- ecosystems. Packages that need a `build:` step, and version_overrides, are
--- not supported (the version pinned in the registry is always installed).
--- Installs run synchronously, but logged commands run in a background
--- subshell: their install.log is polled and the last line is shown live via
--- vis:message (bypassing the log.log debug hook). A per-package log is
--- written to <packages_path>/<name>/install.log.
---
--- Single-return convention: no function in this file returns more than one
--- value. Fallible helpers either succeed (returning one value or nothing) or
--- raise via die(); mason.install / mason.uninstall / mason.update /
--- mason.purge catch those errors and return a single
--- { ok = boolean, msg = string } result table.
---
------------------------------------------------------------------------
--- AI ASSISTANCE DISCLOSURE / PROVENANCE
------------------------------------------------------------------------
---
--- This plugin was written with substantial help from a large language
--- model: Qwen, developed by Alibaba Group. The maintainer records the
--- model used for this work as "Qwen4-Max"; that exact version identifier
--- was supplied by the maintainer and has not been independently verified
--- by the assistant itself, so treat the version label as approximate and
--- correct it to whatever your provider reports.
---
--- IMPORTANT: only SOME of this code was reviewed by a human. Not all of it
--- was. The file should be treated as partially human-audited AI-generated
--- code, not as hand-written, fully reviewed code. If you rely on it, read
--- it yourself before trusting it with your filesystem or your network.
---
--- This disclosure is itself AI-drafted, and it has already been amended
--- once: an earlier revision failed to mention the maintainer's
--- static-analysis pass (the assertions and nil guards now described in
--- section 4). That omission was pointed out by the maintainer and is
--- corrected here. Treat the inventories below as accurate-but-incomplete:
--- they record what is known at the time of writing, not an audited
--- line-by-line attribution.
---
--- 1. What the AI produced
---   The AI authored essentially all of the initial implementation and most
---   subsequent revisions, including:
---     - the overall design (registry fetch -> package.yaml parse -> platform
---       asset selection -> download/unpack -> bin linking -> receipt);
---     - the hand-written YAML *subset* parser (block maps/sequences, compact
---       "- key:" items, flow [..]/{..}, quoted and plain scalars, | and >
---       block scalars, comment stripping, escape handling);
---     - purl parsing (pkg:type/name@version?qualifiers) and percent-decoding;
---     - the {{...}} template renderer, including the strip_prefix filter;
---     - platform detection and mason-style target matching
---       (os[_arch][_env], glibc vs musl detection via getconf/ldd);
---     - the per-ecosystem installers (github, npm, pypi, golang, cargo,
---       generic) and the archive/raw-binary unpack logic;
---     - bin delegate resolution (npm:, pypi:, golang:, cargo:, exec:) and
---       the exec: wrapper-script generation;
---     - the install receipt format and it's minimal reader;
---     - uninstall / purge / update / list, the readlink ownership guard that
---       protects symlinks owned by other packages or by the user, and the
---       receipt-less fallback scans;
---     - the live install.log mechanism (background subshell, <log>.status
---       exit-code file, byte-size change polling, \r progress-bar handling,
---       and the nested inner subshell that keeps `exit` inside a command
---       from skipping the exit-code writer);
---     - the LuaLS annotations, class definitions and doc comments
---       (later patched by hand — see sections 2 and 4);
---     - the single-return refactor (errors instead of ok/err pairs, a state
---       table for the parser cursor, parenthesised gsub calls).
---
--- 2. What the human contributed
---   The maintainer directed the work, imposed the conventions, and revised
---   parts of the code directly. Human-authored or human-driven changes
---   include, non-exhaustively:
---     - the requirement that no function return more than one value;
---     - the naming/structure pass and the later regrouping into the
---       sys / parse / shell namespaces (shell.install / shell.uninstall /
---       shell.update / shell.log);
---     - renaming mason-uninstall-all to mason-purge and adding mason-list;
---     - the mason.ensure_installed list and the vis.events.INIT hook that
---       installs missing packages at startup, plus it's later tidy-up
---       (validate first, `is_installed` naming);
---     - the log.log debugging hook (shell.log.append) wired into
---       info/message/die;
---     - the tag-deduplication helper and it's later merge into h(), with
---       every former dedup_hstring call site (run_batch, mason.purge) now
---       routed through the merged, idempotent h();
---     - the mason.get_bin() idea and it's integration with vis-lspc, plus the
---       decision to return nil + message instead of raising, after the
---       raising version broke the maintainer's real configuration;
---     - stylistic rules: string.format/":format" over long ".." chains,
---       "--- @" annotation spacing, @return above @param, descriptive names;
---     - the loop-variable copy workaround in shell.install.bin_links;
---     - the whole static-analysis pass described in section 4: redundant
---       assertions after die() guards, `(state.lines[state.i] or {})`
---       defensive indexing, `assert(...)` narrowing calls, a nil-tolerant
---       parse.trim() (with it's @param widened to string?), inline
---       --[[@as ...]] casts, and line-scoped ---@diagnostic suppressions
---       (unresolved-require on require("vis"), return-type-mismatch in
---       sys.detect_libc and parse.render).
---
--- 3. Bugs found by human use (not by the AI)
---   Several defects were only discovered because the maintainer actually
---   ran the plugin inside vis:
---     - the duplicated "|@<progname>|" prefix in failure output;
---     - the reinstall failure where a stale current_log pointed inside a
---       directory that rm -rf had just deleted, so the shell could not open
---       the >> redirection and mkdir never ran (the AI then diagnosed the
---       root cause and fixed the log lifecycle);
---     - mason.get_bin() raising via die() aborting visrc.lua startup;
---     - the merged h() returning an empty string because the escape pattern
---       was built from the whole tagged string instead of the tag alone.
---   This is direct evidence that AI-only review missed real defects, and
---   that unreviewed portions of this file may still contain others.
---
--- 4. Static-analysis-driven code (assertions, nil guards, suppressions)
---   After the annotation pass, the maintainer's language server (EmmyLuaLS)
---   reported "possible nil" and type warnings throughout the file. The root
---   cause is that die() carries `--- @noreturn` for human readers, but the
---   checker does not treat it as a control-flow terminator: it cannot infer
---   that
---       if not x then die(...) end
---   guarantees x is non-nil on the following lines. Rather than fight the
---   checker, the maintainer added, by hand and across the codebase:
---     - redundant runtime assertions immediately after die() guards, e.g.
---       `assert(file)`, `assert(text)`, `assert(parsed_source)`,
---       `assert(purl and type(purl) == "table")`. These exist for the type
---       checker; the conditions they test are already guaranteed by the
---       preceding guard;
---     - defensive indexing in the YAML parser, e.g.
---       `(state.lines[state.i] or {}).indent` and
---       `assert((state.lines[state.i] or {}).text)`, in place of direct
---       `state.lines[state.i]` indexing;
---     - a nil-tolerant parse.trim(): `(text or ""):match(...) or ""`, so a
---       nil argument yields "" instead of raising;
---     - inline casts (`--[[@as table]]`, `--[[@as integer]]`) and
---       line-scoped `---@diagnostic disable-next-line` suppressions, on top
---       of the file-level `unnecessary-if` / `redundant-parameter` disable
---       that this defensive style makes necessary.
---   Read this before "cleaning up" any of it:
---     - the constructs are intentional. Deleting them because they look
---       redundant will simply bring the warnings back;
---     - the `or {}` guards are safe ONLY because every loop condition tests
---       `state.i <= #state.lines` first and `and` short-circuits. On it's
---       own, `(t or {}).indent > n` still raises "attempt to compare nil
---       with number" — the guard satisfies the checker, it does not make
---       out-of-range indexing safe. Never drop the bounds check;
---     - nil-tolerant helpers change failure modes: a nil that used to raise
---       loudly can now silently become an empty string. Convenient for the
---       checker, marginally worse for debugging;
---     - the two `return-type-mismatch` suppressions hide genuine annotation
---       inaccuracies instead of fixing them (see section 9 for the proper
---       fixes). A clean diagnostic report here is not proof of correctness.
---   The assistant did not author or execute this pass. It is believed to be
---   behaviour-preserving, but neither party has re-verified it end-to-end
---   beyond the maintainer's own runs in vis.
---
--- 5. How the AI "verified" it's work — and the limits of that
---   The assistant had no Lua interpreter and no running vis instance
---   available. It's checks were therefore indirect:
---     - Python re-implementations of the YAML parser, purl parsing, target
---       matching and update/uninstall decision logic, compared against
---       PyYAML and against real package.yaml files fetched from the
---       mason-registry repository;
---     - real /bin/sh and real filesystem simulations of the shell protocol
---       (background subshell + status file, live tailing, symlink ownership,
---       broken links, reinstall sequences);
---     - textual/structural checks on the Lua itself: block balance, return
---       arity, format-string argument counts, identifier leftovers.
---   Consequently: the actual Lua was never executed by the assistant, and
---   vis-specific behaviour (vis:message window semantics, redraw timing,
---   command registration, event hooks, package.path resolution) was never
---   exercised by it. Those checks also predate the maintainer's later
---   edits — the assertion/nil-guard pass, the merged h(), the nil-tolerant
---   parse.trim() and the INIT tidy-up were NOT covered by them. Only the
---   maintainer's manual runs in vis constitute real end-to-end testing, and
---   those runs covered a limited set of packages and platforms. There is no
---   automated test suite shipped here.
---
--- 6. Known limitations and risks (read before use)
---     - NO INTEGRITY VERIFICATION: downloads are not checksum-verified and
---       not signature-checked. The registry is read from the moving `main`
---       branch, so package definitions and pinned versions can change
---       between runs. You are executing third-party binaries.
---     - DESTRUCTIVE OPERATIONS: installation does `rm -rf` on
---       <packages_path>/<name>, and uninstall/purge do the same. Paths are
---       built from validated package names and shell-quoted, but a bug or a
---       misconfigured mason.packages_path could delete unintended data.
---       Keep these paths inside a dedicated cache directory.
---     - SHELL SURFACE: nearly every action shells out. shell.quote() is
---       used consistently and names are validated, but this has not been
---       security-audited. Do not feed untrusted strings into the API.
---     - YAML SUBSET: the parser is deliberately partial (no anchors/aliases,
---       no full YAML spec). Unusual registry files may parse incorrectly or
---       fail loudly rather than silently; both outcomes are possible.
---     - SILENCED DIAGNOSTICS: file-level and line-level diagnostic disables,
---       plus casts and defensive guards, mean the language server is not
---       reporting everything it otherwise would. Treat a clean report as
---       weak evidence, not as validation.
---     - UNSUPPORTED: `build:` sources, version_overrides, and ecosystems
---       such as gem/composer/luarocks/nuget/opam.
---     - BLOCKING: installs block the editor; the live log is a polling
---       approximation, not true async job control.
---     - PLATFORM SCOPE: developed and exercised primarily on Linux; macOS
---       paths are implemented but far less tested, and Windows is not
---       supported.
---     - STARTUP SIDE EFFECTS: mason.ensure_installed performs network
---       installs during vis.events.INIT if packages are missing.
---
--- 7. Affiliation, upstreams and licensing
---   This project is an independent reimplementation inspired by
---   mason.nvim / mason-registry (mason-org) and is not affiliated with,
---   endorsed by, or maintained by those projects, nor by the vis editor
---   (martanne/vis). Design details (purl handling, target tuples, bin
---   delegates, asset ":subdir/" semantics) were derived by reading the
---   upstream mason.nvim sources and registry package.yaml files. Upstream
---   registry content and downloaded packages carry their own licenses;
---   nothing here relicenses them. The license of this file is whatever the
---   maintainer chooses to apply — the AI neither grants nor assigns one.
---
--- 8. No warranty
---   This software is provided "as is", without warranty of any kind,
---   express or implied, including but not limited to the warranties of
---   merchantability, fitness for a particular purpose and noninfringement.
---   Neither the maintainer nor the AI provider accepts liability for data
---   loss, broken toolchains, or anything else arising from its use. Because
---   only part of the code was human-reviewed, you should assume unknown
---   defects exist.
---
--- 9. Guidance for future maintainers
---   If you modify this file with AI assistance again, please:
---     - re-run real installs in vis after any change to shell.run,
---       current_log handling, or the status-file protocol (these have
---       already produced two subtle, order-dependent bugs);
---     - re-check symlink ownership logic before touching uninstall/purge;
---     - keep the single-return convention and the annotation style;
---     - keep the `state.i <= #state.lines` bounds checks that the `or {}`
---       guards depend on, and keep the assertions unless you also remove
---       the reason they exist;
---     - if you want to remove the assertion / `or {}` noise, fix the cause
---       rather than the symptom: annotate `libc_cached` explicitly as
---       `--- @type "glibc"|"musl"|false|nil` (it is currently inferred as
---       boolean from `= false`, which is what return-type-mismatch is
---       hiding), widen parse.render's `--- @return` to reflect that
---       non-string input passes through unchanged, and either use a
---       checker that honours noreturn or restructure the guards into a
---       shape it understands. Then delete the redundant asserts in one
---       pass and re-test in vis;
---     - update this disclosure to reflect what was and was not reviewed,
---       including any further human-only passes.

---@diagnostic disable-next-line: unresolved-require
--- HACK: Inform LuaLS that `vis` is injected at runtime
require("vis")
--- @type any
_G.vis = _G.vis
local progname = ...
local basename = progname:match("([^/\\]+)$")
local home_dir = os.getenv("HOME") or "."
local cache_dir = os.getenv("XDG_CACHE_HOME") or (home_dir .. "/.cache")

--- @class vis-mason.sys
local sys = {}

--- @class vis-mason.parse
local parse = {}

--- @class vis-mason.shell
local shell = {
    --- @class vis-mason.shell.log
    log = {},
    --- @class vis-mason.shell.install
    install = {},
    --- @class vis-mason.shell.uninstall
    uninstall = {},
    --- @class vis-mason.shell.update
    update = {},
}

------------------------------------------------------------------------
--- data types (LuaLS)
------------------------------------------------------------------------

--- One tokenized YAML line: indentation plus comment-stripped content.
--- @class vis-mason.YamlLine
--- @field indent integer number of leading spaces
--- @field text string trimmed line content

--- Mutable parser cursor over tokenized lines.
--- @class vis-mason.ParseState
--- @field lines vis-mason.YamlLine[] tokenized document
--- @field i integer 1-based index of the next line to consume

--- A "key: value" pair split out of a mapping line.
--- @class vis-mason.KeyPair
--- @field key string the (still quoted) key text
--- @field rest string everything after the colon, trimmed

--- Host platform identity used for asset selection.
--- @class vis-mason.Platform
--- @field name string lowercased OS name (linux, darwin, ...)
--- @field arch string normalized architecture (x64, arm64, ...)

--- A package url (purl) parsed from a source.id.
--- @class vis-mason.Purl
--- @field id string the original purl string
--- @field type string ecosystem (github, npm, pypi, golang, cargo, generic)
--- @field name string url-decoded package name
--- @field version? string pinned version, when present
--- @field qualifiers table<string, string> url-decoded purl qualifiers

--- A single release/download asset entry from package.yaml.
--- @class vis-mason.Asset
--- @field target? string|string[] platform target tuple(s)
--- @field file? string asset file name (may carry a ":subdir/" suffix)
--- @field bin? string executable path/template inside the unpacked asset

--- The source block of a package.yaml document.
--- @class vis-mason.Source
--- @field id string source purl, e.g. "pkg:github/owner/repo@v1.2.3"
--- @field asset? vis-mason.Asset|vis-mason.Asset[] github release asset(s)
--- @field build? any build step (unsupported by vis-mason)
--- @field download? table|table[] generic download spec(s)
--- @field git? string git URL for cargo sources

--- A parsed package.yaml document.
--- @class vis-mason.Spec
--- @field name? string package name
--- @field source vis-mason.Source install source
--- @field bin? table<string, string> executable name -> bin target/template

--- The resolved source an installer hands to bin linking.
--- @class vis-mason.ParsedSource
--- @field asset? vis-mason.Asset resolved github asset
--- @field download? { files: table<string, string> } resolved generic downloads

--- Install receipt read back from <package>/<basename>-receipt.json.
--- @class vis-mason.Receipt
--- @field version? string installed version
--- @field links string[] linked executable names

--- @class vis-mason
--- @field cache_dir string root cache directory for vis-mason
--- @field bin_path string directory holding executable symlinks
--- @field packages_path string directory holding per-package installs
--- @field python string python interpreter used for pypi installs
--- @field registry_url string base raw URL of the mason-registry packages dir
--- @field ensure_installed string[] package names to auto-install on startup
local mason = {}
mason.ensure_installed = {}
mason.cache_dir = cache_dir .. "/vis/mason"
mason.bin_path = mason.cache_dir .. "/bin"
mason.packages_path = mason.cache_dir .. "/packages"
mason.python = "python3"
mason.registry_url =
    "https://raw.githubusercontent.com/mason-org/mason-registry/main/packages"

--- Prefix msg with the plugin tag "|@<progname>| ".
--- Guarantees that the very first character after "|@<progname>| " is lowercase.
--- Guarantees "|@<progname>| " only appears once per call.
--- @return string tagged message
--- @param msg string message text (embedded tags are stripped first)
local function h(msg)
    local tag = string.format("|@%s| ", progname)
    --- Escape every Lua magic character so the tag matches literally.
    local tag_pattern = tag:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%1")
    --- Strip embedded tags from msg BEFORE prepending our own.
    msg = (msg:gsub(tag_pattern, "")) -- parens: drop gsub's match count
    return string.format("%s%s%s", tag, msg:sub(1, 1):lower(), msg:sub(2))
end

--- Show a short tagged status message and append it to the debug log.
--- @param msg string message text (without the tag)
local function info(msg)
    shell.log.append(h(msg))
    vis:info(h(msg))
end

--- Show a tagged multi-line message window and append it to the debug log.
--- @param msg string message text (without the tag)
local function message(msg)
    shell.log.append(h(msg))
    vis:message(h(msg))
    vis:redraw()
end

--- Log msg, then raise a tagged error; never returns.
--- @noreturn
--- @param msg string error text (without the tag)
local function die(msg)
    shell.log.append(h(msg))
    error(h(msg), 2)
end

--- Shortens a path for display, replacing a leading home directory with "~".
--- Plain prefix comparison: home_dir may contain Lua pattern magic (e.g. "-").
--- @return string display path with a leading "~" when under home
--- @param path string absolute path to shorten
local function display_path(path)
    if path:sub(1, #home_dir) == home_dir then
        return "~" .. path:sub(#home_dir + 1)
    end
    return path
end

------------------------------------------------------------------------
--- shell / io helpers
------------------------------------------------------------------------

--- Log file that run() appends command output to. Invariant: it must always
--- point inside an EXISTING directory. The shell opens the >> redirection
--- before executing the command, so a stale log inside a deleted directory
--- makes every run() fail with exit 2 without the command ever executing.
--- Set it only after the package dir was created; clear it before rm -rf.
--- @type string?
local current_log = nil

--- Strip leading/trailing whitespace from text.
--- @return string trimmed text without surrounding whitespace
--- @param text? string input text
function parse.trim(text) return ((text or ""):match("^%s*(.-)%s*$") or "") end

--- POSIX single-quote escaping for safe interpolation into a shell command.
--- @return string quoted shell-safe single-quoted token
--- @param text string raw value to quote
function shell.quote(text)
    return "'" .. tostring(text):gsub("'", "'\\''") .. "'"
end

--- Appends a line to <mason.cache_dir>/log.log; hooks into every internal
--- vis:message / vis:info call from this code. Mainly a debugging aid.
--- @param str string already-tagged line to append
function shell.log.append(str)
    local dir = mason.cache_dir
    os.execute(("mkdir -p %s"):format(shell.quote(dir)))
    local path = dir .. "/log.log"
    local file = io.open(path, "a")
    if file then
        file:write(str .. "\n")
        file:close()
    end
end

--- Run a command and capture it is stdout (empty string on failure to open).
--- @return string output the command's captured stdout
--- @param command string shell command to run
function shell.capture(command)
    local pipe = io.popen(command, "r")
    if not pipe then return "" end
    local output = pipe:read("*a") or ""
    pipe:close()
    return output
end

--- Live install.log watcher state: last seen log path and byte size.
--- @type { path: string?, size: number }
local tail_state = { path = nil, size = 0 }

--- If current_log changed since the last check, print it is last line with
--- vis:message directly (bypassing message(), so nothing lands in log.log)
--- and redraw so it shows up while the install is running. Does nothing
--- when there is no current_log or no new output.
function shell.log.tail()
    if not current_log then return end
    if tail_state.path ~= current_log then
        tail_state.path = current_log
        tail_state.size = 0
    end
    local bytes = tonumber(
        parse.trim(
            shell.capture(
                ("cat %s 2>/dev/null | wc -c"):format(shell.quote(current_log))
            )
        )
    ) or 0
    if bytes == tail_state.size then return end
    tail_state.size = bytes
    local last_line = shell.capture(
        ("tail -n 1 %s 2>/dev/null"):format(shell.quote(current_log))
    )
    --- progress bars rewrite a single line with \r; keep it is last segment
    last_line = parse.trim(last_line:match("[^\r]*$"))
    if last_line == "" then return end
    vis:message(h(last_line))
    vis:redraw()
end

--- Runs a shell command; returns nothing on success, raises via die() on
--- failure. Without current_log the command runs directly. With current_log
--- the command runs in a background subshell whose output is appended to the
--- log and whose exit code lands in <log>.status; the log is polled
--- (shell.log.tail) until that status file appears, giving live vis:message
--- updates while the command runs. The inner subshell isolates any `exit`
--- in the command so the exit-code writer always runs.
--- @param command string shell command to run
function shell.run(command)
    if not current_log then
        local success, reason, exit_code = os.execute(command)
        if success ~= true and success ~= 0 then
            die(
                string.format(
                    "command `%s` failed, received error: %s (%s)",
                    command,
                    tostring(reason or "error"),
                    tostring(exit_code)
                )
            )
        end
        return
    end

    local status_file = current_log .. ".status"
    os.execute(("rm -f %s"):format(shell.quote(status_file)))
    local background = string.format(
        "( ( %s ); echo $? > %s ) >> %s 2>&1 < /dev/null &",
        command,
        shell.quote(status_file),
        shell.quote(current_log)
    )
    local launched = os.execute(background)
    if launched ~= true and launched ~= 0 then
        die(string.format("command `%s` failed to start", command))
    end
    while true do
        shell.log.tail()
        local status = parse.trim(
            shell.capture(
                ("cat %s 2>/dev/null"):format(shell.quote(status_file))
            )
        )
        if status ~= "" then
            os.execute(("rm -f %s"):format(shell.quote(status_file)))
            shell.log.tail() --- flush whatever the command wrote last
            if status ~= "0" then
                die(
                    string.format(
                        "command `%s` failed (see %s), received error: exit (%s)",
                        command,
                        current_log,
                        status
                    )
                )
            end
            return
        end
        os.execute("sleep 0.2 2>/dev/null || sleep 1")
    end
end

--- @type string?
local downloader = nil

--- Detect and cache the available downloader ("curl" preferred over "wget").
--- @return string|nil tool "curl", "wget", or nil when neither is installed
function shell.get_downloader()
    if downloader then return downloader end
    if parse.trim(shell.capture("command -v curl 2>/dev/null")) ~= "" then
        downloader = "curl"
    elseif parse.trim(shell.capture("command -v wget 2>/dev/null")) ~= "" then
        downloader = "wget"
    end
    return downloader
end

--- Fetch a URL's body into a string; raises via die() if no downloader exists.
--- @return string|nil body the fetched text (nil only on the die path)
--- @param url string URL to fetch
function shell.fetch(url)
    local tool = shell.get_downloader()
    if tool == "curl" then
        return shell.capture("curl -fsSL " .. shell.quote(url))
    end
    if tool == "wget" then
        return shell.capture("wget -qO- " .. shell.quote(url))
    end
    die("neither curl nor wget is installed")
    return nil
end

--- Download a URL to a file on disk; raises via die() on failure.
--- @param url string URL to download
--- @param dest_path string destination file path
function shell.download(url, dest_path)
    local tool = shell.get_downloader()
    if tool == "curl" then
        shell.run(
            ("curl -fsSL -o %s %s"):format(
                shell.quote(dest_path),
                shell.quote(url)
            )
        )
    elseif tool == "wget" then
        shell.run(
            ("wget -qO %s %s"):format(shell.quote(dest_path), shell.quote(url))
        )
    else
        die("neither curl nor wget is installed")
    end
end

------------------------------------------------------------------------
--- YAML subset parser (enough for mason-registry package.yaml files:
--- block maps/seqs, compact "- key:" items, flow [..]/{..}, quoted and
--- plain scalars, | and > block scalars, comments)
---
--- The parser cursor lives in a state table `state = { lines, i }` so that
--- every parsing function returns exactly one value (the parsed node).
------------------------------------------------------------------------

--- Unquote a YAML scalar: resolve double/single quotes and their escapes.
--- @return string unquoted scalar text
--- @param text string possibly-quoted scalar
function parse.yaml_unquote(text)
    local quote = text:sub(1, 1)
    if quote == '"' and text:sub(-1) == '"' and #text >= 2 then
        return (
            text:sub(2, -2):gsub("\\(.)", function(char)
                if char == "n" then
                    return "\n"
                elseif char == "t" then
                    return "\t"
                else
                    return char
                end
            end)
        )
    elseif quote == "'" and text:sub(-1) == "'" and #text >= 2 then
        return (text:sub(2, -2):gsub("''", "'"))
    end
    return text
end

--- Split a flow collection body on top-level commas (respecting nesting/quotes).
--- @return string[] parts the trimmed, top-level elements
--- @param text string flow body without the surrounding brackets/braces
function parse.split_flow(text)
    local parts, buffer, depth, quote = {}, {}, 0, nil
    for index = 1, #text do
        local char = text:sub(index, index)
        if quote then
            buffer[#buffer + 1] = char
            if char == quote then quote = nil end
        elseif char == '"' or char == "'" then
            quote = char
            buffer[#buffer + 1] = char
        elseif char == "[" or char == "{" then
            depth = depth + 1
            buffer[#buffer + 1] = char
        elseif char == "]" or char == "}" then
            depth = depth - 1
            buffer[#buffer + 1] = char
        elseif char == "," and depth == 0 then
            parts[#parts + 1] = parse.trim(table.concat(buffer))
            buffer = {}
        else
            buffer[#buffer + 1] = char
        end
    end
    local tail = parse.trim(table.concat(buffer))
    if tail ~= "" then parts[#parts + 1] = tail end
    return parts
end

--- Parse a scalar or flow collection into a string, mapping, or sequence.
--- @return any node string, table<string, any>, or any[]
--- @param text? string scalar/flow text to parse
function parse.scalar(text)
    text = parse.trim(text)
    local first_char, last_char = text:sub(1, 1), text:sub(-1)
    if first_char == "[" and last_char == "]" then
        local array = {}
        for _, part in ipairs(parse.split_flow(text:sub(2, -2))) do
            array[#array + 1] = parse.scalar(part)
        end
        return array
    elseif first_char == "{" and last_char == "}" then
        local map = {}
        for _, part in ipairs(parse.split_flow(text:sub(2, -2))) do
            local key, value = part:match("^([^:]+):%s*(.*)$")
            if key then
                map[parse.yaml_unquote(parse.trim(key))] = parse.scalar(value)
            end
        end
        return map
    elseif
        (first_char == '"' or first_char == "'") and last_char == first_char
    then
        return parse.yaml_unquote(text)
    end
    return text
end

--- Split "key: value" at the first top-level colon followed by space/EOL;
--- returns a single { key = ..., rest = ... } table, or nil.
--- @return vis-mason.KeyPair|nil pair the split key/rest, or nil if not a mapping line
--- @param text string line content to split
function parse.split_key(text)
    local quote, depth = nil, 0
    for index = 1, #text do
        local char = text:sub(index, index)
        if quote then
            if char == quote then quote = nil end
        elseif char == '"' or char == "'" then
            quote = char
        elseif char == "[" or char == "{" then
            depth = depth + 1
        elseif char == "]" or char == "}" then
            depth = depth - 1
        elseif char == ":" and depth == 0 then
            local next_char = text:sub(index + 1, index + 1)
            if next_char == "" or next_char == " " or next_char == "\t" then
                return {
                    key = parse.trim(text:sub(1, index - 1)),
                    rest = parse.trim(text:sub(index + 1)),
                }
            end
        end
    end
    return nil
end

--- Whether a line begins a block-sequence item ("- ..." or a bare "-").
--- @return boolean is_item true when the line is a sequence item
--- @param text string line content to test
function parse.is_seq_item(text) return text:sub(1, 2) == "- " or text == "-" end

--- Tokenize YAML text into indented, comment-stripped, non-empty lines.
--- @return vis-mason.YamlLine[] lines the tokenized document
--- @param text string raw YAML text
function parse.tokenize_yaml(text)
    local lines = {}
    for raw_line in (text .. "\n"):gmatch("([^\n]*)\n") do
        local buffer, quote, escaped = {}, nil, false
        for index = 1, #raw_line do
            local char = raw_line:sub(index, index)
            if quote then
                buffer[#buffer + 1] = char
                if escaped then
                    escaped = false
                elseif char == "\\" and quote == '"' then
                    escaped = true
                elseif char == quote then
                    quote = nil
                end
            elseif char == '"' or char == "'" then
                quote = char
                buffer[#buffer + 1] = char
            elseif
                char == "#"
                and (
                    index == 1 or raw_line:sub(index - 1, index - 1):match("%s")
                )
            then
                break
            else
                buffer[#buffer + 1] = char
            end
        end
        local stripped = table.concat(buffer)
        local content = parse.trim(stripped)
        if content ~= "" and content ~= "---" and content ~= "..." then
            lines[#lines + 1] = {
                indent = #stripped:match("^%s*"),
                text = content,
            }
        end
    end
    return lines
end

--- Consume a | or > block scalar's indented lines into one joined string,
--- advancing the cursor past them.
--- @return string block the joined block-scalar text
--- @param state vis-mason.ParseState parser cursor (mutated)
--- @param parent_indent integer indent of the key owning the block
--- @param style string block header ("|" literal or ">" folded, plus chomping)
function parse.collect_block(state, parent_indent, style)
    local buffer, base_indent = {}, nil
    while
        state.i <= #state.lines
        and (state.lines[state.i] or {}).indent > parent_indent
    do
        local line = (state.lines[state.i] or {})
        if not base_indent then base_indent = line.indent end
        assert(line.indent)
        buffer[#buffer + 1] = ("%s%s"):format(
            string.rep(" ", (line.indent - base_indent) --[[@as integer]]),
            line.text
        )
        state.i = state.i + 1
    end
    local separator = (style:sub(1, 1) == ">") and " " or "\n"
    return table.concat(buffer, separator)
end

--- Parse a block mapping at the given indent, advancing the cursor.
--- @return table<string, any> map the parsed mapping
--- @param state vis-mason.ParseState parser cursor (mutated)
--- @param indent integer indentation level of this mapping
function parse.map(state, indent)
    local map = {}
    while
        state.i <= #state.lines
        and (state.lines[state.i] or {}).indent == indent
        and not parse.is_seq_item(assert((state.lines[state.i] or {}).text))
    do
        local pair = parse.split_key(assert((state.lines[state.i] or {}).text))
        if not pair then
            die(
                "yaml: expected 'key: value' near: "
                    .. (state.lines[state.i] or {}).text
            )
        end
        assert(pair and type(pair) == "table")
        local key = parse.yaml_unquote(pair.key)
        local rest = pair.rest
        state.i = state.i + 1
        local value
        if rest == "" then
            if
                state.i <= #state.lines
                and (state.lines[state.i] or {}).indent > indent
            then
                value = parse.block(
                    state,
                    assert((state.lines[state.i] or {}).indent)
                )
            elseif
                state.i <= #state.lines
                and (state.lines[state.i] or {}).indent == indent
                and parse.is_seq_item(assert((state.lines[state.i] or {}).text))
            then
                value = parse.seq(state, indent) -- sequence at same indent as it's key
            else
                value = nil
            end
        elseif rest:sub(1, 1) == "|" or rest:sub(1, 1) == ">" then
            value = parse.collect_block(state, indent, rest)
        else
            value = parse.scalar(rest)
        end
        map[key] = value
    end
    return map
end

--- Parse a block sequence at the given indent, advancing the cursor.
--- @return any[] array the parsed sequence
--- @param state vis-mason.ParseState parser cursor (mutated)
--- @param indent integer indentation level of this sequence
function parse.seq(state, indent)
    local array = {}
    while
        state.i <= #state.lines
        and (state.lines[state.i] or {}).indent == indent
        and parse.is_seq_item(assert((state.lines[state.i] or {}).text))
    do
        local rest =
            parse.trim(assert((state.lines[state.i] or {}).text):sub(2))
        if rest == "" then
            state.i = state.i + 1
            if
                state.i <= #state.lines
                and (state.lines[state.i] or {}).indent > indent
            then
                array[#array + 1] = parse.block(
                    state,
                    assert((state.lines[state.i] or {}).indent)
                )
            else
                array[#array + 1] = ""
            end
        elseif parse.split_key(rest) then
            --- compact "- key: value" item: rewrite as a virtual mapping line
            local item_indent = indent + 2
            state.lines[state.i] = { indent = item_indent, text = rest }
            array[#array + 1] = parse.map(state, item_indent)
        else
            array[#array + 1] = parse.scalar(rest)
            state.i = state.i + 1
        end
    end
    return array
end

--- Parse whichever block node (mapping or sequence) starts at the cursor.
--- @return any node the parsed mapping or sequence
--- @param state vis-mason.ParseState parser cursor (mutated)
--- @param indent integer indentation level of this node
function parse.block(state, indent)
    if parse.is_seq_item(assert((state.lines[state.i] or {}).text)) then
        return parse.seq(state, indent)
    end
    return parse.map(state, indent)
end

--- Parse a whole package.yaml document into a spec table; die() on malformed input.
--- @return vis-mason.Spec spec the parsed package document
--- @param text string raw package.yaml text
function parse.yaml(text)
    local state = { lines = parse.tokenize_yaml(text), i = 1 }
    if #state.lines == 0 then die("yaml: empty document") end
    local value = parse.block(state, assert((state.lines[1] or {}).indent))
    if state.i <= #state.lines then
        die(
            "yaml: unexpected content near: "
                .. (state.lines[state.i] or {}).text
        )
    end
    return value
end

------------------------------------------------------------------------
--- platform detection (mirrors mason's target tuples: os[_arch][_env])
------------------------------------------------------------------------

local sys_platform

--- Detect and cache the host OS name and normalized architecture.
--- @return vis-mason.Platform platform the cached host identity
function sys.platform()
    if not sys_platform then
        local aliases = {
            x86_64 = "x64",
            amd64 = "x64",
            i386 = "x86",
            i686 = "x86",
            aarch64 = "arm64",
            arm64 = "arm64",
            armv8l = "arm64",
            armv8b = "arm64",
            armv7l = "arm",
            armv6l = "arm",
        }
        local machine = parse.trim(shell.capture("uname -m"))
        sys_platform = {
            name = parse.trim(shell.capture("uname -s")):lower(),
            arch = aliases[machine] or machine,
        }
    end
    return sys_platform
end

local libc_cached

--- Detect and cache the Linux libc flavor via getconf/ldd (false off-Linux/unknown).
--- @return "glibc"|"musl"|false libc the detected libc, or false when unknown
function sys.detect_libc()
    ---@diagnostic disable-next-line: return-type-mismatch
    if libc_cached ~= nil then return libc_cached end
    libc_cached = false
    if sys.platform().name ~= "linux" then return libc_cached end
    local getconf_output = shell.capture("getconf GNU_LIBC_VERSION 2>/dev/null")
    if getconf_output:find("glibc", 1, true) then
        libc_cached = "glibc"
    else
        local ldd_output = shell.capture("ldd --version 2>&1")
        if ldd_output:find("musl", 1, true) then
            libc_cached = "musl"
        elseif
            ldd_output:find("glibc", 1, true)
            or ldd_output:find("GLIBC", 1, true)
            or ldd_output:find("GNU", 1, true)
        then
            libc_cached = "glibc"
        end
    end
    return libc_cached
end

--- Whether a mason target tuple (os[_arch][_env]) matches this machine.
--- @return boolean matches true when the target applies to the host
--- @param target string target tuple, e.g. "linux_x64_gnu" or "unix"
function sys.target_matches(target)
    local host = sys.platform()
    local parts = {}
    for piece in tostring(target):gmatch("[^_]+") do
        parts[#parts + 1] = piece
    end
    local os_name, arch, env = parts[1], parts[2], parts[3]
    if os_name == "unix" then
        if host.name ~= "linux" and host.name ~= "darwin" then return false end
    elseif os_name ~= host.name then
        return false
    end
    if arch and arch ~= host.arch then return false end
    if env then
        local libc = sys.detect_libc()
        if env == "gnu" then
            if libc ~= "glibc" then return false end
        elseif env == "musl" then
            if libc ~= "musl" then return false end
        else
            return false
        end
    end
    return true
end

--- The host platform id string "<os>_<arch>" (for error messages).
--- @return string id e.g. "linux_x64"
function sys.platform_id()
    local host = sys.platform()
    return ("%s_%s"):format(host.name, host.arch)
end

--- First asset whose target (string or list) matches this machine.
--- Accepts a single candidate table or a list of them.
--- @return table|nil candidate the first matching candidate, or nil
--- @param candidates table one asset/download spec, or a list of them
function sys.coalesce_by_target(candidates)
    if type(candidates) ~= "table" then return nil end
    if not candidates[1] then candidates = { candidates } end
    for _, candidate in ipairs(candidates) do
        if candidate.target == nil then return candidate end
        local targets = candidate.target
        if type(targets) ~= "table" then targets = { targets } end
        for _, target in ipairs(targets) do
            if sys.target_matches(target) then return candidate end
        end
    end
    return nil
end

------------------------------------------------------------------------
--- purl parsing and {{...}} template rendering
------------------------------------------------------------------------

--- Percent-decode a URL component (e.g. "%40" -> "@").
--- @return string decoded the decoded text
--- @param text string percent-encoded text
function parse.urldecode(text)
    return (
        text:gsub(
            "%%(%x%x)",
            --- @return string char the decoded byte
            --- @param hex string two hex digits
            function(hex) return string.char(tonumber(hex, 16) or 0) end
        )
    )
end

--- Parse a purl string ("pkg:type/name@version?qualifiers") into it is parts.
--- @return vis-mason.Purl|nil purl the parsed purl, or nil when not a purl
--- @param id string the source.id purl string
function parse.purl(id)
    local pkg_type, rest = id:match("^pkg:([^/]+)/(.+)$")
    if not pkg_type then return nil end
    assert(rest)
    local base, query = rest:match("^([^?]*)%?(.*)$")
    if not base then
        base, query = rest, ""
    end
    assert(query)
    local qualifiers = {}
    for key, value in query:gmatch("([^&=]+)=([^&]*)") do
        qualifiers[parse.urldecode(key)] = parse.urldecode(value)
    end
    local name, version = base:match("^(.+)@([^@]+)$")
    if not name then
        name, version = base, nil
    end
    return {
        id = id,
        type = pkg_type,
        name = parse.urldecode(name),
        version = version,
        qualifiers = qualifiers,
    }
end

--- Render {{...}} templates: dotted lookups into context plus a strip_prefix
--- filter, e.g. {{version}}, {{source.asset.bin}}, {{version | strip_prefix "v"}}.
--- Non-string input is returned unchanged; unknown variables/filters die().
--- @return string rendered the interpolated text
--- @param text string template text (non-strings pass through)
--- @param context table<string, any> lookup context (version, source, ...)
function parse.render(text, context)
    ---@diagnostic disable-next-line: return-type-mismatch
    if type(text) ~= "string" then return text end
    return (
        text:gsub("{{%s*(.-)%s*}}", function(expr)
            local value
            for segment in expr:gmatch("[^|]+") do
                local part = parse.trim(segment)
                if value == nil then
                    value = context
                    for key in part:gmatch("[^%.]+") do
                        if type(value) ~= "table" then
                            value = nil
                            break
                        end
                        value = value[key]
                    end
                    if value == nil then
                        die("unknown template variable: " .. part)
                    end
                else
                    local filter, argument = part:match("^(%w+)%s+(.*)$")
                    if filter == "strip_prefix" then
                        local prefix = parse.yaml_unquote(parse.trim(argument))
                        if
                            type(value) == "string"
                            and value:sub(1, #prefix) == prefix
                        then
                            value = value:sub(#prefix + 1)
                        end
                    else
                        die("unknown template filter: " .. part)
                    end
                end
            end
            return tostring(value)
        end)
    )
end

--- Normalize an asset.file suffix: "archive.tar.gz:libexec/" -> "libexec/archive.tar.gz".
--- @return string normalized the local output path for the asset
--- @param file string asset.file value, possibly with a ":dest" suffix
function parse.normalize_file(file)
    local source_file, dest_path = file:match("^([^:]+):(.+)$")
    if not source_file then return file end
    assert(dest_path)
    if dest_path:sub(-1) == "/" then
        return ("%s%s"):format(dest_path, source_file)
    end
    return dest_path
end

------------------------------------------------------------------------
--- download + unpack (returns nothing; raises via die() on failure)
------------------------------------------------------------------------

--- Download an asset into dir/out_file and unpack it by extension
--- (tar/zip/gzip/raw binary); raises via die() on any failure.
--- @param dir string package install directory
--- @param url string asset download URL
--- @param out_file string local output path (relative to dir)
function shell.fetch_and_unpack(dir, url, out_file)
    local dest_path = ("%s/%s"):format(dir, out_file)
    local parent_dir = dest_path:match("^(.*)/[^/]+$") or dir
    local file_name = out_file:match("([^/]+)$")
    shell.run(("mkdir -p %s"):format(shell.quote(parent_dir)))
    message(string.format("downloading %s ...", file_name))
    shell.download(url, dest_path)
    local cd_prefix = ("cd %s &&"):format(shell.quote(parent_dir))
    local keep = false -- keep the downloaded file (raw binary / gunzip result)
    assert(file_name)
    if file_name:match("%.tar%.gz$") or file_name:match("%.tgz$") then
        shell.run(("%s tar -xzf %s"):format(cd_prefix, shell.quote(file_name)))
    elseif file_name:match("%.tar%.xz$") then
        shell.run(("%s tar -xJf %s"):format(cd_prefix, shell.quote(file_name)))
    elseif file_name:match("%.tar%.bz2$") then
        shell.run(("%s tar -xjf %s"):format(cd_prefix, shell.quote(file_name)))
    elseif file_name:match("%.tar%.zst$") then
        shell.run(
            ("%s tar --zstd -xf %s"):format(cd_prefix, shell.quote(file_name))
        )
    elseif file_name:match("%.tar$") then
        shell.run(("%s tar -xf %s"):format(cd_prefix, shell.quote(file_name)))
    elseif file_name:match("%.zip$") or file_name:match("%.vsix$") then
        shell.run(("%s unzip -o %s"):format(cd_prefix, shell.quote(file_name)))
    elseif file_name:match("%.gz$") then
        shell.run(("%s gzip -df %s"):format(cd_prefix, shell.quote(file_name)))
        keep = true
    else
        shell.run(("chmod +x %s"):format(shell.quote(dest_path))) -- plain executable download
        keep = true
    end
    if not keep then shell.run(("rm -f %s"):format(shell.quote(dest_path))) end
end

------------------------------------------------------------------------
--- per-ecosystem installers (each returns the parsed source table,
--- or raises via die() on failure)
------------------------------------------------------------------------

--- Install a pkg:github release asset for this platform; returns the resolved asset.
--- @return vis-mason.ParsedSource source with the resolved asset for bin linking
--- @param dir string package install directory
--- @param purl vis-mason.Purl parsed source purl
--- @param source vis-mason.Source source block (asset list)
function shell.install.github(dir, purl, source)
    local assets = source.asset
    if type(assets) ~= "table" then
        die(
            "github source has no release assets (build sources are not supported)"
        )
    end
    local asset = sys.coalesce_by_target(assets --[[@as table]])
    if not asset then
        die("no release asset for platform " .. sys.platform_id())
    end
    assert(asset)
    if type(asset.file) ~= "string" then
        die("unsupported asset.file (expected a string)")
    end
    local context = { version = purl.version }
    local file = parse.render(asset.file, context)
    local remote_file = file:match("^([^:]+)")
    local out_file = parse.normalize_file(file)
    local url = ("https://github.com/%s/releases/download/%s/%s"):format(
        purl.name,
        purl.version,
        remote_file
    )
    shell.fetch_and_unpack(dir, url, out_file)
    local bin = asset.bin
    if bin then bin = parse.render(bin, context) end
    return { asset = { target = asset.target, file = out_file, bin = bin } }
end

--- Install a pkg:npm package locally into dir/node_modules.
--- @return vis-mason.ParsedSource source empty (npm bins resolve via node_modules/.bin)
--- @param dir string package install directory
--- @param purl vis-mason.Purl parsed source purl
function shell.install.npm(dir, purl)
    local pkg_file = io.open(("%s/package.json"):format(dir), "w")
    if pkg_file then
        pkg_file:write(
            string.format(
                '{ "name": "%s-install", "private": true }\n',
                basename
            )
        )
        pkg_file:close()
    end
    local command = string.format(
        "cd %s && npm install --no-audit --no-fund --loglevel=error %s",
        shell.quote(dir),
        shell.quote(("%s@%s"):format(purl.name, purl.version))
    )
    shell.run(command)
    return {}
end

--- Install a pkg:pypi package into a dedicated venv under dir/venv.
--- @return vis-mason.ParsedSource source empty (pypi bins resolve via venv/bin)
--- @param dir string package install directory
--- @param purl vis-mason.Purl parsed source purl
function shell.install.pypi(dir, purl)
    local template
    local cd_prefix = ("cd %s &&"):format(shell.quote(dir))
    template = "%s %s -m venv venv"
    shell.run(string.format(template, cd_prefix, shell.quote(mason.python)))
    template =
        "%s ./venv/bin/python -m pip --disable-pip-version-check install %s"
    shell.run(
        string.format(
            template,
            cd_prefix,
            shell.quote(("%s==%s"):format(purl.name, purl.version))
        )
    )
    return {}
end

--- Install a pkg:golang module with GOBIN set to dir.
--- @return vis-mason.ParsedSource source empty (go bins land directly in dir)
--- @param dir string package install directory
--- @param purl vis-mason.Purl parsed source purl
function shell.install.golang(dir, purl)
    shell.run(
        string.format(
            "cd %s && GOBIN=%s go install -v %s",
            shell.quote(dir),
            shell.quote(dir),
            shell.quote(("%s@%s"):format(purl.name, purl.version))
        )
    )
    return {}
end

--- Install a pkg:cargo crate with --root dir (optionally from a git source).
--- @return vis-mason.ParsedSource source empty (cargo bins land in dir/bin)
--- @param dir string package install directory
--- @param purl vis-mason.Purl parsed source purl
--- @param source vis-mason.Source source block (optional git URL)
function shell.install.cargo(dir, purl, source)
    local args
    assert(purl and type(purl) == "table" and purl.version)
    if type(source.git) == "string" then
        args = ("--git %s --tag %s"):format(
            shell.quote(source.git),
            shell.quote(purl.version)
        )
    else
        args = ("--version %s"):format(shell.quote(purl.version))
    end
    shell.run(
        string.format(
            "cd %s && cargo install --root . %s %s",
            shell.quote(dir),
            args,
            shell.quote(purl.name)
        )
    )
    return {}
end

--- Install a pkg:generic download (per-platform files or a download_url qualifier).
--- @return vis-mason.ParsedSource source resolved download files, when applicable
--- @param dir string package install directory
--- @param purl vis-mason.Purl parsed source purl
--- @param source vis-mason.Source source block (download spec)
function shell.install.generic(dir, purl, source)
    local context = { version = purl.version }
    local download_spec = source.download
    if download_spec then
        local chosen = sys.coalesce_by_target(download_spec)
        if not chosen or type(chosen.files) ~= "table" then
            die("no generic download for platform " .. sys.platform_id())
        end
        assert(chosen)
        --- @type table<string, string>
        local rendered = {}
        for out_template, url_template in pairs(chosen.files) do
            local out_file, url =
                parse.render(out_template, context),
                parse.render(url_template, context)
            shell.fetch_and_unpack(dir, url, out_file)
            rendered[out_file] = url
        end
        return { download = { files = rendered } }
    end
    local url = purl.qualifiers.download_url
    if url then
        url = parse.render(url, context)
        local out_file = url:match("([^/]+)$") or purl.name
        if
            type(source.asset) == "table"
            and type(source.asset.file) == "string"
        then
            out_file =
                parse.normalize_file(parse.render(source.asset.file, context))
        end
        shell.fetch_and_unpack(dir, url, out_file)
        return {}
    end
    die("generic source without a download URL")
    return {}
end

------------------------------------------------------------------------
--- bin linking (mirrors mason's bin delegates and {{source.asset.*}})
------------------------------------------------------------------------

--- Resolve the spec.bin mapping to real paths and symlink them into
--- mason.bin_path; returns the sorted list of linked executable names.
--- @return string[] linked executable names that were linked
--- @param dir string package install directory
--- @param spec vis-mason.Spec parsed package spec (bin mapping)
--- @param purl vis-mason.Purl parsed source purl
--- @param parsed_source vis-mason.ParsedSource resolved source for templates
function shell.install.bin_links(dir, spec, purl, parsed_source)
    local bins = spec.bin
    if type(bins) ~= "table" then
        die("package defines no executables (missing 'bin' mapping)")
    end
    local context = { version = purl.version, source = parsed_source or {} }
    shell.run(("mkdir -p %s"):format(shell.quote(mason.bin_path)))
    local linked = {}
    for _exe, _target in
        pairs(bins --[[@as table]])
    do
        local exe = _exe --NOTE: Should not assign inter variable.
        local target = _target --NOTE: Should not assign inter variable.
        target = parse.render(tostring(target), context)
        if target ~= "" then
            local manager, rest_path = target:match("^([%w%-]+):(.+)$")
            if manager then
                if manager == "npm" then
                    target = ("%s/node_modules/.bin/%s"):format(dir, rest_path)
                elseif manager == "pypi" then
                    target = ("%s/venv/bin/%s"):format(dir, rest_path)
                elseif manager == "golang" then
                    target = ("%s/%s"):format(dir, rest_path)
                elseif manager == "cargo" then
                    target = ("%s/bin/%s"):format(dir, rest_path)
                elseif manager == "exec" then
                    local real_path = ("%s/%s"):format(dir, rest_path)
                    --- wrapper that execs the real path (needed by e.g. lua-language-server)
                    local wrapper_path = ("%s/.%s-exec-%s"):format(
                        dir,
                        basename,
                        exe
                    )
                    local file = io.open(wrapper_path, "w")
                    if not file then
                        die(("cannot write wrapper %s"):format(wrapper_path))
                    end
                    assert(file)
                    file:write(
                        "#!/bin/sh\nexec "
                            .. shell.quote(real_path)
                            .. ' "$@"\n'
                    )
                    file:close()
                    shell.run(("chmod +x %s"):format(shell.quote(wrapper_path)))
                    target = wrapper_path
                else
                    die(("unsupported bin type '%s:'"):format(manager))
                end
            else
                target = ("%s/%s"):format(dir, target)
            end
            local file = io.open(target, "r")
            if not file then
                die(("executable not found after install: %s"):format(target))
            end
            assert(file)
            file:close()
            shell.run(("chmod +x %s"):format(shell.quote(target)))
            local link_path = ("%s/%s"):format(mason.bin_path, exe)
            shell.run(
                ("ln -sf %s %s"):format(
                    shell.quote(target),
                    shell.quote(link_path)
                )
            )
            linked[#linked + 1] = exe
        end
    end
    if #linked == 0 then die("no executables to link for this platform") end
    table.sort(linked)
    return linked
end

------------------------------------------------------------------------
--- install driver
------------------------------------------------------------------------

--- Escape a value for inclusion in a JSON string literal.
--- @return string escaped JSON-safe text
--- @param text any value to escape (stringified via tostring)
function parse.json_escape(text)
    return (
        tostring(text)
            :gsub("\\", "\\\\")
            :gsub('"', '\\"')
            :gsub("\n", "\\n")
            :gsub("\t", "\\t")
    )
end

--- Write the per-package install receipt (name, version, source, links, time).
--- @param dir string package install directory
--- @param name string registry package name
--- @param purl vis-mason.Purl parsed source purl
--- @param linked string[] linked executable names
function shell.write_receipt(dir, name, purl, linked)
    local file = io.open(("%s/%s-receipt.json"):format(dir, basename), "w")
    if not file then return end
    local links = {}
    for _, exe in ipairs(linked) do
        links[#links + 1] = '"' .. parse.json_escape(exe) .. '"'
    end
    file:write(
        string.format(
            '{\n  "name": "%s",\n  "version": "%s",\n  "source": "%s",\n  "links": [%s],\n  "installed_at": "%s"\n}\n',
            parse.json_escape(name),
            parse.json_escape(purl.version),
            parse.json_escape(purl.id),
            table.concat(links, ", "),
            os.date("%Y-%m-%dT%H:%M:%S")
        )
    )
    file:close()
end

--- Install a package from it is already-fetched package.yaml text: parse,
--- dispatch by source type, link bins, write the receipt; returns a report.
--- @return string report the "installed <name> <version> -> ..." message
--- @param name string registry package name
--- @param yaml_text string fetched package.yaml contents
function shell.install.package(name, yaml_text)
    local spec = parse.yaml(yaml_text)
    if
        type(spec) ~= "table"
        or type(spec.source) ~= "table"
        or not spec.source.id
    then
        die("invalid package.yaml (missing source.id)")
    end
    if spec.source.build then
        die(
            string.format(
                "package '%s' needs a build step, which %s does not support",
                name,
                basename
            )
        )
    end
    local purl = parse.purl(spec.source.id)
    if not purl then
        die("cannot parse source id: " .. tostring(spec.source.id))
    end
    assert(purl and type(purl) == "table")
    if not purl.version then die("registry pins no version for " .. name) end
    local dir = ("%s/%s"):format(mason.packages_path, name)
    --- Clear the log BEFORE rm -rf: on a reinstall, current_log may still
    --- point at <dir>/install.log from the previous install. rm -rf would
    --- delete the log's directory, and the next run() would fail with
    --- exit 2 because the shell cannot open the >> redirection anymore
    --- (mkdir -p never gets to run). Only single-package installs hit
    --- this: with several packages the stale log lives in another
    --- package's directory, which survives.
    current_log = nil
    shell.run(("rm -rf %s"):format(shell.quote(dir)))
    shell.run(("mkdir -p %s"):format(shell.quote(dir)))
    current_log = dir .. "/install.log"

    message(
        string.format(
            "installing %s %s (%s) ...",
            name,
            purl.version,
            purl.type
        )
    )

    local parsed_source
    local source_type = purl.type
    if source_type == "github" then
        parsed_source = shell.install.github(dir, purl, spec.source)
    elseif source_type == "npm" then
        parsed_source = shell.install.npm(dir, purl)
    elseif source_type == "pypi" then
        parsed_source = shell.install.pypi(dir, purl)
    elseif source_type == "golang" or source_type == "go" then
        parsed_source = shell.install.golang(dir, purl)
    elseif source_type == "cargo" then
        parsed_source = shell.install.cargo(dir, purl, spec.source)
    elseif source_type == "generic" then
        parsed_source = shell.install.generic(dir, purl, spec.source)
    else
        die(
            string.format(
                "unsupported source type '%s' (supported: github, npm, pypi, golang, cargo, generic)",
                source_type
            )
        )
    end

    assert(parsed_source)
    message("linking executables ...")
    local linked = shell.install.bin_links(dir, spec, purl, parsed_source)

    shell.write_receipt(dir, name, purl, linked)
    current_log = nil -- done; never leave a stale log path behind
    return ("installed %s %s -> %s/%s"):format(
        name,
        purl.version,
        display_path(mason.bin_path),
        table.concat(linked, ", ")
    )
end

--- Registry directory names (and executable names) are plain identifiers.
--- @return boolean valid whether name is a plain registry/executable identifier
--- @param name any candidate name (any type; validated)
local function is_valid_package_name(name)
    return type(name) == "string" and name:match("^[%w][%w%-%._]*$") ~= nil
end

--- @class vis-mason.Result
--- @field ok boolean whether the operation succeeded
--- @field msg string human-readable report or error message

--- Install a registry package by it's directory name.
--- @return vis-mason.Result result success flag plus report/error message
--- @param name string registry package (directory) name
function mason.install(name)
    if not is_valid_package_name(name) then
        return { ok = false, msg = "invalid package name: " .. tostring(name) }
    end
    local success, result = pcall(function()
        local text =
            shell.fetch(("%s/%s/package.yaml"):format(mason.registry_url, name))
        if not text or parse.trim(text) == "" then
            local err_msg = string.format(
                "package '%s' not found in the registry (or network error)",
                name
            )
            die(err_msg)
        end
        assert(text)
        return shell.install.package(name, text)
    end)
    if success then return { ok = true, msg = result } end
    return { ok = false, msg = tostring(result) }
end

------------------------------------------------------------------------
--- uninstall driver
------------------------------------------------------------------------

--- Minimal reader for the receipt written by write_receipt(); returns
--- { version = string?, links = string[] }, or nil when there is no receipt.
--- @return vis-mason.Receipt|nil receipt the parsed receipt, or nil if absent
--- @param dir string package install directory
function shell.read_receipt(dir)
    local file = io.open(("%s/%s-receipt.json"):format(dir, basename), "r")
    if not file then return nil end
    local content = file:read("*a") or ""
    file:close()
    local links = {}
    local links_blob = content:match('"links"%s*:%s*%[(.-)%]')
    if links_blob then
        for exe in links_blob:gmatch('"([^"]*)"') do
            links[#links + 1] = exe
        end
    end
    return {
        version = content:match('"version"%s*:%s*"([^"]*)"'),
        links = links,
    }
end

--- Removes the symlinks in mason.bin_path that point into `dir` (checked
--- with readlink, so links owned by other packages or by the user survive;
--- broken links pointing into `dir` are removed as well). `candidates`
--- limits the check to the given executable names; when nil, every entry
--- of the bin dir is inspected. Returns the removed executable names.
--- @return string[] removed sorted executable names that were unlinked
--- @param dir string package install directory
--- @param candidates string[]|nil executable names to check, or nil to scan all
function shell.uninstall.bin_links(dir, candidates)
    if not candidates then
        candidates = {}
        local listing = shell.capture(
            ("ls -1 %s 2>/dev/null"):format(shell.quote(mason.bin_path))
        )
        for entry in listing:gmatch("[^\n]+") do
            candidates[#candidates + 1] = parse.trim(entry)
        end
    end
    local removed = {}
    for _, exe in ipairs(candidates) do
        --- ignore anything that is not a plain executable name
        if exe:match("^[%w][%w%-%._]*$") then
            local link_path = ("%s/%s"):format(mason.bin_path, exe)
            local link_target = parse.trim(
                shell.capture(
                    ("readlink %s 2>/dev/null"):format(shell.quote(link_path))
                )
            )
            if link_target:sub(1, #dir + 1) == (dir .. "/") then
                shell.run(("rm -f %s"):format(shell.quote(link_path)))
                removed[#removed + 1] = exe
            end
        end
    end
    table.sort(removed)
    return removed
end

--- Uninstall one package: unlink it is bins, remove it is dir; returns a report.
--- @return string report the "uninstalled <name> ..." message
--- @param name string registry package name
function shell.uninstall.package(name)
    --- Clear first, unconditionally: the "not installed" die() below must
    --- not leave a stale current_log behind either.
    current_log = nil
    local dir = ("%s/%s"):format(mason.packages_path, name)
    local installed = parse.trim(
        shell.capture(("test -d %s && echo yes"):format(shell.quote(dir)))
    )
    if installed ~= "yes" then
        die(string.format("package '%s' is not installed", name))
    end
    local receipt = shell.read_receipt(dir)
    local removed =
        shell.uninstall.bin_links(dir, receipt and receipt.links or nil)
    shell.run(("rm -rf %s"):format(shell.quote(dir)))
    local version = receipt and receipt.version
    return string.format(
        "uninstalled %s%s (%s)",
        name,
        version and (" " .. version) or "",
        #removed > 0 and ("unlinked " .. table.concat(removed, ", "))
            or "no bin links"
    )
end

--- Uninstall a previously installed package by it's registry name.
--- @return vis-mason.Result result success flag plus report/error message
--- @param name string registry package name
function mason.uninstall(name)
    if not is_valid_package_name(name) then
        return { ok = false, msg = "invalid package name: " .. tostring(name) }
    end
    local success, result = pcall(shell.uninstall.package, name)
    if success then return { ok = true, msg = result } end
    return { ok = false, msg = tostring(result) }
end

--- Lists the installed package names: the subdirectories of
--- mason.packages_path (ls -p marks directories with a trailing "/";
--- plain files are ignored). Returns a sorted array, empty when the
--- packages dir is missing or holds no package directories.
--- @return string[] names sorted installed package names
function mason.list()
    local names = {}
    local listing = shell.capture(
        ("ls -1p %s 2>/dev/null"):format(shell.quote(mason.packages_path))
    )
    for entry in listing:gmatch("[^\n]+") do
        if entry:sub(-1) == "/" then
            local name = entry:sub(1, -2)
            if is_valid_package_name(name) then names[#names + 1] = name end
        end
    end
    table.sort(names)
    return names
end

--- Uninstall every installed package (one mason.uninstall per package).
--- msg holds one "[ok]/[fail] ..." line per package, newline-separated,
--- or "no packages installed" when there is nothing to remove.
--- @return vis-mason.Result result aggregate success plus per-package report
function mason.purge()
    local names = mason.list()
    if #names == 0 then return { ok = true, msg = "no packages installed" } end
    local lines, all_ok = {}, true
    for _, name in ipairs(names) do
        local result = mason.uninstall(name)
        if result.ok then
            lines[#lines + 1] = h("[ok] " .. result.msg)
        else
            all_ok = false
            lines[#lines + 1] = h("[fail] " .. result.msg)
        end
    end
    return { ok = all_ok, msg = table.concat(lines, "\n") }
end

------------------------------------------------------------------------
--- update driver
------------------------------------------------------------------------

--- Compares the installed version (from the receipt) with the version pinned
--- in the freshly fetched package.yaml. Equal versions are left untouched
--- ("... is up to date"); otherwise the fetched yaml is handed straight to
--- shell.install.package (one fetch, no re-download of the registry file).
--- A missing receipt/version counts as outdated and triggers a reinstall.
--- @return string report the "up to date" or relabelled "updated ..." message
--- @param name string registry package name
function shell.update.package(name)
    current_log = nil
    local dir = ("%s/%s"):format(mason.packages_path, name)
    local installed = parse.trim(
        shell.capture(("test -d %s && echo yes"):format(shell.quote(dir)))
    )
    if installed ~= "yes" then
        die(string.format("package '%s' is not installed", name))
    end
    local receipt = shell.read_receipt(dir)
    local installed_version = receipt and receipt.version
    local text =
        shell.fetch(("%s/%s/package.yaml"):format(mason.registry_url, name))
    if not text or parse.trim(text) == "" then
        die(
            string.format(
                "package '%s' not found in the registry (or network error)",
                name
            )
        )
    end
    assert(text)
    local spec = parse.yaml(text)
    if
        type(spec) ~= "table"
        or type(spec.source) ~= "table"
        or not spec.source.id
    then
        die("invalid package.yaml (missing source.id)")
    end
    local purl = parse.purl(spec.source.id)
    if not purl then
        die("cannot parse source id: " .. tostring(spec.source.id))
    end
    assert(purl and type(purl) == "table")
    if not purl.version then die("registry pins no version for " .. name) end
    if installed_version == purl.version then
        return string.format("%s %s is up to date", name, purl.version)
    end
    message(
        string.format(
            "updating %s %s -> %s ...",
            name,
            installed_version or "unknown",
            purl.version
        )
    )
    local install_msg = shell.install.package(name, text)
    --- reuse the install report, relabelled (parens: drop gsub's match count)
    return (install_msg:gsub("^installed", "updated"))
end

--- Update an installed package to the version pinned in the registry.
--- @return vis-mason.Result result success flag plus report/error message
--- @param name string registry package name
function mason.update(name)
    if not is_valid_package_name(name) then
        return { ok = false, msg = "invalid package name: " .. tostring(name) }
    end
    local success, result = pcall(shell.update.package, name)
    if success then return { ok = true, msg = result } end
    return { ok = false, msg = tostring(result) }
end

--- Returns the full path of an executable regular file, or nil. Symlinks
--- with absolute targets (vis-mason's links) are resolved to their target;
--- relative targets (mason.nvim's links) keep the absolute link path itself.
--- test -f follows symlinks, so broken links and directories are rejected.
--- @return string|nil path the resolved executable path, or nil
--- @param path string candidate executable path
function shell.resolve_bin_path(path)
    local ok = os.execute(
        ("test -f %s && test -x %s"):format(
            shell.quote(path),
            shell.quote(path)
        )
    )
    if ok ~= true and ok ~= 0 then return nil end
    local target = parse.trim(
        shell.capture(("readlink %s 2>/dev/null"):format(shell.quote(path)))
    )
    if target:sub(1, 1) == "/" then return target end
    return path
end

--- Helper for vis-lspc and vis-format: resolves an executable name to a
--- full path, without installing anything.
---
--- Search order:
---   1. system `$PATH`, via `command -v <prog>` (full path);
---   2. vis-mason: the receipts of the mason.list() packages (their `links`
---      map executable names to packages even when the names differ), then
---      mason.bin_path/<prog> directly for receipt-less installs;
---   3. mason.nvim: ONLY it's default bin dir,
---      `$XDG_DATA_HOME/nvim/mason/bin` (or `~/.local/share/nvim/mason/bin`).
---      A custom mason.nvim install_root_dir is NOT searched.
---
--- Shows a message and returns nil when the executable is found nowhere;
--- check for nil to skip missing servers.
--- @return string|nil path full path to the executable, or nil
--- @param prog string executable name (e.g. "clangd", "stylua")
function mason.get_bin(prog)
    if not is_valid_package_name(prog) then
        message("invalid executable name: " .. tostring(prog))
        return nil
    end

    --- 1) system PATH: command -v prints the full path for PATH executables.
    local system_path = parse.trim(
        shell.capture(("command -v %s 2>/dev/null"):format(shell.quote(prog)))
    )
    if system_path:sub(1, 1) == "/" then return system_path end

    --- 2) vis-mason: find which installed package links `prog`, then fall
    ---    back to a direct bin_path lookup for receipt-less installs.
    for _, name in ipairs(mason.list()) do
        local dir = ("%s/%s"):format(mason.packages_path, name)
        local receipt = shell.read_receipt(dir)
        for _, exe in ipairs(receipt and receipt.links or {}) do
            if exe == prog then
                local path = shell.resolve_bin_path(
                    ("%s/%s"):format(mason.bin_path, exe)
                )
                if path then return path end
            end
        end
    end
    local vis_mason_path =
        shell.resolve_bin_path(("%s/%s"):format(mason.bin_path, prog))
    if vis_mason_path then return vis_mason_path end

    --- 3) mason.nvim default bin dir (see the note above).
    local data_home = os.getenv("XDG_DATA_HOME")
        or (home_dir .. "/.local/share")
    local nvim_mason_path =
        shell.resolve_bin_path(("%s/nvim/mason/bin/%s"):format(data_home, prog))
    if nvim_mason_path then return nvim_mason_path end

    message(string.format("package '%s' is not installed", prog))
    return nil
end

-------------------------
--- :mason-<cmd> commands
-------------------------

--- Run action(name) for each name in argv, report one message per result,
--- and return whether every call succeeded.
--- @return boolean all_ok true only if every action call succeeded
--- @param action fun(name: string): vis-mason.Result operation to run per package
--- @param argv string[] package names to act on
local function run_batch(action, argv)
    local results, all_ok = {}, true
    for _, name in ipairs(argv) do
        local result = action(name)
        if result.ok then
            results[#results + 1] = h("[ok] " .. result.msg)
        else
            all_ok = false
            results[#results + 1] = h("[fail] " .. result.msg)
        end
    end
    if all_ok and #results == 1 then
        message(results[1])
    else
        for _, msg in ipairs(results) do
            message(msg)
        end
    end
    return all_ok
end

--- :mason-list — report the installed package names (or that none are).
vis:command_register("mason-list", function()
    local list = table.concat(mason.list(), " ")
    if list == "" then
        message("no package currently installed.")
        return true
    end
    message(string.format("[installed] %s", list))
    return true
end, h("list packages installed from mason.nvim's registry."))

--- :mason-install <package>... — install one or more registry packages.
vis:command_register("mason-install", function(argv)
    if #argv == 0 then
        info("usage: :mason-install <package> [<package> ...]")
        return false
    end
    return run_batch(mason.install, argv)
end, h("install packages from mason.nvim's registry."))

--- :mason-update [package]... — update named packages, or all when none given.
vis:command_register("mason-update", function(argv)
    local names = argv
    if #names == 0 then names = mason.list() end
    if #names == 0 then
        message("no packages installed")
        return true
    end
    return run_batch(mason.update, names)
end, h("update installed packages to the versions pinned in the registry."))

--- :mason-uninstall <package>... — uninstall one or more installed packages.
vis:command_register("mason-uninstall", function(argv)
    if #argv == 0 then
        info("usage: :mason-uninstall <package> [<package> ...]")
        return false
    end
    return run_batch(mason.uninstall, argv)
end, h("uninstall packages previously installed by %s."):format(basename))

--- :mason-purge — uninstall every installed package, one message per package.
vis:command_register("mason-purge", function()
    local result = mason.purge()
    for line in result.msg:gmatch("[^\n]+") do
        message(line)
    end
    return result.ok
end, h("uninstall every package installed by %s."):format(basename))

--- On editor init, install any mason.ensure_installed packages that are not
--- present yet (after validating ensure_installed is a string[]).
vis.events.subscribe(vis.events.INIT, function()
    if
        type(mason.ensure_installed) ~= "table"
        or not (#mason.ensure_installed > 0)
    then
        return
    end

    for _, pkg in ipairs(mason.ensure_installed) do
        assert(
            type(pkg) == "string",
            h("mason.ensure_installed must be of type string[].")
        )
    end

    --- @type table<string, boolean>
    local is_installed = {}
    local installed = mason.list()
    local to_install = mason.ensure_installed
    for _, pkg in ipairs(installed) do
        is_installed[pkg] = true
    end

    --- @type string[]
    local missing = {}
    for _, pkg in ipairs(to_install) do
        if not is_installed[pkg] then table.insert(missing, pkg) end
    end

    run_batch(mason.install, missing)
end)

return mason
