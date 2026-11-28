// Enable custom CSS stylesheets (userChrome.css, userContent.css)
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// === Privacy & Tracking ===
user_pref("beacon.enabled", false); // Navigator.sendBeacon tracking
user_pref("browser.send_pings", false); // Link click tracking pings
user_pref("privacy.donottrackheader.enabled", true); // Do Not Track header
user_pref("privacy.donottrackheader.value", "1"); // Do Not Track header value
user_pref("privacy.firstparty.isolate", true); // First-party cookie isolation
user_pref("dom.event.clipboardevents.enabled", false); // Clipboard event detection by sites
user_pref("geo.enabled", false); // Geolocation service
user_pref("media.navigator.enabled", false); // Media device enumeration
user_pref("network.IDN_show_punycode", true); // Punycode display for international domains (homograph attack prevention)

// === Security ===
user_pref("browser.contentblocking.category", "strict"); // Content blocking level
user_pref("dom.security.https_only_mode", true); // HTTPS-only mode
user_pref("browser.safebrowsing.malware.enabled", true); // Google Safe Browsing malware protection
user_pref("browser.safebrowsing.appRepURL", ""); // Application reputation check URL

// === Experiments & Telemetry ===
user_pref("experiments.activeExperiment", false); // Active experiments
user_pref("experiments.enabled", false); // Experiments feature
user_pref("experiments.supported", false); // Experiments support flag
user_pref("network.allow-experiments", false); // Network-based experiments
user_pref("datareporting.healthreport.uploadEnabled", false); // Health report data uploads
user_pref("dom.private-attribution.submission.enabled", false); // Private attribution telemetry

// === UI & Appearance ===
user_pref("browser.aboutConfig.showWarning", false); // about:config warning page
user_pref("browser.toolbars.bookmarks.visibility", "never"); // Bookmarks toolbar visibility
user_pref("layout.css.devPixelsPerPx", "1"); // Device pixel ratio for rendering
user_pref("gfx.webrender.all", true); // WebRender compositor for all content
user_pref("general.smoothScroll", false); // Smooth scrolling animation
user_pref("alerts.useSystemBackend", true); // System notification backend
user_pref("widget.gtk.native-emoji-dialog", false); // GTK native emoji picker dialog
user_pref("browser.compactmode.show", true); // Compact mode UI density option
user_pref("browser.uidensity", "1"); // UI density level
user_pref("sidebar.revamp", true); // Sidebar revamp feature
user_pref("sidebar.main.tools", "history,bookmarks"); // Default sidebar tool
user_pref("sidebar.verticalTabs", true); // Vertical tabs in sidebar

// Sidebar expand on hover (Firefox will apply the valid variant and ignore the rest)
user_pref("sidebar.expandOnHover", true);
user_pref("sidebar.expandOnHover.enabled", true);
user_pref("browser.sidebar.expandOnHover", true);

// === New Tab & Homepage ===
user_pref("browser.startup.homepage", "about:blank"); // Startup homepage URL
user_pref("browser.startup.page", "3"); // Startup page behavior (3 = restore previous session)
user_pref("browser.newtabpage.enabled", false); // New tab page activity stream
user_pref("browser.newtabpage.activity-stream.showSeach", false); // Search box on new tab page
user_pref("browser.newtabpage.activity-stream.showSponsored", false); // Sponsored content on new tab
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false); // Sponsored top sites on new tab
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false); // Top sites feed on new tab
user_pref("browser.tabs.firefox-view", false); // Firefox View tab

// === URL Bar & Search ===
user_pref("browser.search.suggest.enabled", true); // Search suggestions
user_pref("browser.search.widget.inNavBar", true); // Search widget in navigation bar
user_pref("browser.urlbar.speculativeConnect.enabled", false); // Pre-connection to URL bar suggestions
user_pref("browser.urlbar.showSearchSuggestionsFirst", false); // Search suggestions priority in URL bar
user_pref("browser.urlbar.trimURLs", false); // URL trimming in address bar
user_pref("browser.urlbar.shortcuts.bookmarks", false); // Bookmark shortcuts in URL bar
user_pref("browser.urlbar.shortcuts.history", false); // History shortcuts in URL bar
user_pref("browser.urlbar.shortcuts.tabs", false); // Tab shortcuts in URL bar
user_pref("browser.urlbar.suggest.bookmark", false); // Bookmark suggestions in URL bar
user_pref("browser.urlbar.suggest.engines", false); // Search engine suggestions in URL bar
user_pref("browser.urlbar.suggest.history", false); // History suggestions in URL bar
user_pref("browser.urlbar.suggest.openpage", false); // Open page suggestions in URL bar
user_pref("browser.urlbar.suggest.searches", false); // Previous search suggestions in URL bar
user_pref("browser.urlbar.suggest.topsites", false); // Top site suggestions in URL bar
user_pref(
  "browser.search.hiddenOneOffs",
  "Google,Yahoo,Bing,Amazon.com,Twitter",
); // Hidden one-off search engines

// === Downloads ===
user_pref("browser.download.alwaysOpenPanel", false); // Download panel auto-display
user_pref("browser.engagement.downloads-button.has-used", true); // Downloads button usage flag

// === Tabs ===
user_pref("browser.tabs.tabmanager.enabled", false); // Tab manager feature
user_pref("browser.tabs.groups.smart.userEnabled", false); // Smart tab groups

// === Pocket ===
user_pref("extensions.pocket.enabled", false); // Pocket integration
user_pref("extensions.pocket.showHome", false); // Pocket on home page
user_pref("extensions.pocket.onSaveRecs", false); // Pocket save recommendations
user_pref(
  "services.sync.prefs.sync.browser.newtabpage.activity-stream.section.highlights.includePocket",
  false,
); // Pocket highlights sync preference
user_pref(
  "browser.newtabpage.activity-stream.section.highlights.includePocket",
  false,
); // Pocket in new tab highlights

// === Extensions ===
user_pref("extensions.unifiedExtensions.enabled", false); // Unified extensions menu
user_pref("extensions.formautofill.creditCards.available", false); // Credit card autofill

// === Network & Performance ===
user_pref("network.dns.disablePrefetch", true); // DNS prefetching
user_pref("network.prefetch-next", false); // Link prefetching
user_pref("network.http.referer.XOriginPolicy", "2"); // Cross-origin referer policy
user_pref("network.http.referer.XOriginTrimmingPolicy", "2"); // Cross-origin referer trimming
user_pref("network.http.referer.trimmingPolicy", "1"); // Referer trimming policy
user_pref("browser.urlbar.update2.engineAliasRefresh", true); // Search engine alias refresh

// === Media ===
user_pref("media.autoplay.default", "5"); // Autoplay behavior (5 = block all)
user_pref("media.video_stats.enabled", false); // Video statistics collection
user_pref("media.cubeb.backend", "oss"); // Audio backend (Linux)

// === Passwords ===
user_pref("signon.rememberSignons", false); // Password saving

// === Misc ===
user_pref("permissions.default.shortcuts", "2"); // Default shortcut permissions
user_pref("browser.vpn_promo.enabled", false); // VPN promotions
user_pref("browser.ml.linkPreview.enabled", true); // AI-powered link previews
user_pref("browser.preferences.aiControls", false); // AI controls in preferences
user_pref("protocol-handler.expose.magnet", false); // Magnet link handler exposure
