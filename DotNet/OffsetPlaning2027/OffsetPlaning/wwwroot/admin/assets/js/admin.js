/* =========================================================
   AdminTemplate — admin.js
   رفتارهای مشترک قالب + رندر مرکزی پوسته (سایدبار/هدر/منوی پایین).

   دو حالت استفاده:
   1) پوستهٔ مرکزی: <body data-admin-page="dashboard"> — سایدبار، هدر و
      منوی پایین خودکار رندر می‌شوند و منو از DEFAULT_MENU خوانده می‌شود.
   2) پوستهٔ دستی: اگر خودتان #sidebar و .topbar را در HTML گذاشته باشید،
      این فایل فقط رفتارها را متصل می‌کند.

   هر بلوک guard شده تا صفحاتی که قابلیت را ندارند خطا نگیرند.
   ========================================================= */
(function () {
  "use strict";

  var doc = document;

  /*#region Menu config */
  // page = کلید صفحه (برای حالت فعال)؛ href = مقصد لینک.
  // برای پروژهٔ خودتان فقط همین آبجکت را ویرایش کنید یا با
  // window.ADMIN_MENU جایگزینش کنید.
  var DEFAULT_MENU = [
    { type: "cap", title: "اصلی" },
    { type: "link", page: "dashboard", title: "داشبورد", icon: "layout-dashboard", href: "index.html" },
    { type: "link", page: "table", title: "فهرست داده‌ها", icon: "table-2", href: "table.html", badge: "۱۲" },
    { type: "link", page: "detail", title: "جزئیات رکورد", icon: "file-text", href: "detail.html" },
    { type: "link", page: "forms", title: "فرم‌ها و ورودی‌ها", icon: "clipboard-list", href: "forms.html" },
    { type: "link", page: "components", title: "اجزای رابط کاربری", icon: "component", href: "components.html" },
    { type: "cap", title: "گزارش و مدیریت" },
    {
      type: "group", id: "reports", title: "گزارش‌ها", icon: "bar-chart-3", items: [
        { page: "report", title: "گزارش عملکرد", href: "report.html" },
        { title: "گزارش داده‌ها", href: "table.html" }
      ]
    },
    { type: "link", page: "settings", title: "تنظیمات سایت", icon: "settings", href: "settings.html" },
    { type: "cap", title: "حساب کاربری" },
    { type: "link", page: "profile", title: "پروفایل و تنظیمات", icon: "user-cog", href: "profile.html" },
    { type: "link", page: "forbidden", title: "دسترسی محدود (۴۰۳)", icon: "lock", href: "403.html" },
    { type: "link", page: "error", title: "صفحهٔ خطا (۴۰۴)", icon: "triangle-alert", href: "error.html" }
  ];

  var DEFAULT_BOTTOM_NAV = [
    { page: "dashboard", title: "داشبورد", icon: "layout-dashboard", href: "index.html" },
    { page: "table", title: "فهرست", icon: "table-2", href: "table.html" },
    { type: "menu" },
    { page: "forms", title: "فرم‌ها", icon: "clipboard-list", href: "forms.html" },
    { page: "profile", title: "پروفایل", icon: "user-round", href: "profile.html" }
  ];

  var DEMO_NOTIFICATIONS = [
    { icon: "users", tone: "primary", title: "کاربر جدید ثبت‌نام کرد", text: "سارا محمدی به سیستم اضافه شد", time: "۱۰ دقیقه پیش" },
    { icon: "triangle-alert", tone: "warning", title: "هشدار فضای ذخیره‌سازی", text: "ظرفیت دیسک به ۸۵٪ رسیده است", time: "۱ ساعت پیش" },
    { icon: "circle-check", tone: "success", title: "پشتیبان‌گیری کامل شد", text: "نسخهٔ پشتیبان شبانه با موفقیت ثبت شد", time: "دیروز، ۲۳:۰۰" }
  ];

  var DEMO_USER = { name: "اکبر محمدی", role: "مدیر سیستم", initials: "ا م" };

  function esc(value) {
    return String(value == null ? "" : value)
      .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
  }

  function renderChrome() {
    var shell = doc.querySelector(".app-shell");
    var main = shell && shell.querySelector(".app-main");
    if (!shell || !main) return;
    if (doc.getElementById("sidebar")) return; // پوستهٔ دستی — رندر نکن

    var body = doc.body;
    var current = body.getAttribute("data-admin-page") || "";
    var menu = window.ADMIN_MENU || DEFAULT_MENU;
    var bottomNav = window.ADMIN_BOTTOM_NAV || DEFAULT_BOTTOM_NAV;
    var notifications = window.ADMIN_NOTIFICATIONS || DEMO_NOTIFICATIONS;
    var user = window.ADMIN_USER || DEMO_USER;
    var brandTitle = body.getAttribute("data-brand-title") || "پنل مدیریت";
    var brandSub = body.getAttribute("data-brand-sub") || "قالب نمونه";
    var loginHref = body.getAttribute("data-login-href") || "login.html";
    var profileHref = body.getAttribute("data-profile-href") || "profile.html";

    function link(item, innerClass) {
      var active = item.page && item.page === current;
      return '<a href="' + esc(item.href) + '" class="' + innerClass + (active ? " active" : "") + '">' +
        '<span class="menu-text">' + esc(item.title) + "</span></a>";
    }

    var menuHtml = menu.map(function (item) {
      if (item.type === "cap") {
        return '<li class="nav-small-cap"><span class="mini-title">' + esc(item.title) + "</span></li>";
      }
      if (item.type === "group") {
        var anyActive = (item.items || []).some(function (child) { return child.page && child.page === current; });
        var children = (item.items || []).map(function (child) {
          return "<li>" + link(child, "inner-link") + "</li>";
        }).join("");
        return '<li class="sidebar-item' + (anyActive ? " active" : "") + '">' +
          '<button type="button" class="sidebar-link" data-collapse aria-expanded="' + (anyActive ? "true" : "false") + '">' +
          '<i data-lucide="' + esc(item.icon) + '"></i><span class="menu-text">' + esc(item.title) + "</span>" +
          '<i data-lucide="chevron-down" class="chevron"></i></button>' +
          '<div class="card-collapse"><ul class="items-list">' + children + "</ul></div></li>";
      }
      var active = item.page && item.page === current;
      return '<li class="sidebar-item' + (active ? " active" : "") + '">' +
        '<a href="' + esc(item.href) + '" class="sidebar-link">' +
        '<i data-lucide="' + esc(item.icon) + '"></i><span class="menu-text">' + esc(item.title) + "</span>" +
        (item.badge ? '<span class="link-badge">' + esc(item.badge) + "</span>" : "") +
        "</a></li>";
    }).join("");

    var notifHtml = notifications.map(function (n) {
      return '<div class="notif-item">' +
        '<span class="notif-icon" style="background: var(--' + n.tone + '-soft); color: var(--' + n.tone + ');"><i data-lucide="' + esc(n.icon) + '"></i></span>' +
        '<div class="notif-body"><p class="notif-title">' + esc(n.title) + "</p>" +
        '<p class="notif-text">' + esc(n.text) + "</p>" +
        '<p class="notif-time">' + esc(n.time) + "</p></div></div>";
    }).join("");

    var sidebar = '<aside id="sidebar" aria-label="منوی کنار">' +
      '<div class="sidebar-brand">' +
      '<span class="brand-mark"><i data-lucide="shield-check"></i></span>' +
      '<span class="brand-text"><strong>' + esc(brandTitle) + "</strong><span>" + esc(brandSub) + "</span></span>" +
      '<button type="button" class="close-sidebar" data-sidebar-close aria-label="بستن منو"><i data-lucide="x"></i></button>' +
      "</div>" +
      '<div class="scroll-sidebar"><nav><ul>' + menuHtml + "</ul></nav></div>" +
      '<div class="sidebar-foot"><a href="' + esc(loginHref) + '" class="btn btn-outline btn-block"><i data-lucide="log-out"></i><span class="menu-text"> خروج از حساب</span></a></div>' +
      "</aside>" +
      '<div class="side-overlay"></div>';

    var topbar = '<header class="topbar">' +
      '<button type="button" class="btn-menu" data-sidebar-toggle aria-label="جمع/باز کردن منو"><i data-lucide="menu"></i></button>' +
      '<div class="topbar-search"><i data-lucide="search"></i>' +
      '<input type="search" placeholder="جستجو در پنل…" aria-label="جستجو"></div>' +
      '<div class="topbar-actions">' +
      '<button type="button" class="icon-btn theme-toggle" data-theme-toggle aria-label="تغییر تم روشن/تاریک">' +
      '<i data-lucide="sun" class="icon-sun"></i><i data-lucide="moon" class="icon-moon"></i></button>' +
      '<div class="dropdown">' +
      '<button type="button" class="icon-btn" data-dropdown-toggle="notifications" aria-expanded="false" aria-label="اعلان‌ها">' +
      '<i data-lucide="bell"></i><span class="dot"></span></button>' +
      '<div class="dropdown-menu" data-dropdown-id="notifications" style="min-width: 300px;">' +
      '<p class="menu-label">اعلان‌ها</p>' + notifHtml + "</div></div>" +
      '<div class="dropdown">' +
      '<button type="button" class="btn btn-ghost btn-sm" data-dropdown-toggle="profile" aria-expanded="false">' +
      '<span class="avatar is-sm">' + esc(user.initials) + "</span><span>" + esc(user.name) + "</span>" +
      '<i data-lucide="chevron-down" style="width: 15px; height: 15px;"></i></button>' +
      '<div class="dropdown-menu" data-dropdown-id="profile">' +
      '<p class="menu-label">' + esc(user.name) + " — " + esc(user.role) + "</p>" +
      '<a href="' + esc(profileHref) + '" class="dropdown-item"><i data-lucide="user-round"></i> پروفایل کاربری</a>' +
      '<button type="button" class="dropdown-item" data-modal-open="change-password-modal"><i data-lucide="key-round"></i> تغییر رمز عبور</button>' +
      '<div class="menu-divider"></div>' +
      '<a href="' + esc(loginHref) + '" class="dropdown-item is-danger"><i data-lucide="log-out"></i> خروج از حساب</a>' +
      "</div></div></div></header>";

    var bottomHtml = bottomNav.map(function (item) {
      if (item.type === "menu") {
        return '<div class="item"><a href="javascript:void(0)" data-sidebar-open>' +
          '<span class="icon"><i data-lucide="menu"></i></span><span class="text">منو</span></a></div>';
      }
      var active = item.page && item.page === current;
      return '<div class="item' + (active ? " active" : "") + '"><a href="' + esc(item.href) + '">' +
        '<span class="icon"><i data-lucide="' + esc(item.icon) + '"></i></span>' +
        '<span class="text">' + esc(item.title) + "</span></a></div>";
    }).join("");

    var bottom = '<nav class="navbar-bottom" aria-label="منوی پایین"><div class="inner">' + bottomHtml + "</div></nav>";

    main.insertAdjacentHTML("afterbegin", topbar);
    shell.insertAdjacentHTML("afterbegin", sidebar);
    shell.insertAdjacentHTML("beforeend", bottom);
    if (!doc.querySelector(".toast-stack")) {
      shell.insertAdjacentHTML("beforeend", '<div class="toast-stack" aria-live="polite"></div>');
    }
    if (!doc.querySelector(".modal-overlay[data-modal-id='change-password-modal']")) {
      shell.insertAdjacentHTML("beforeend", changePasswordModalHtml());
      bindChangePasswordForm();
    }
  }
  /*#endregion */

  /*#region Change password modal (مثل مودال مرجع در هدر) */
  function changePasswordModalHtml() {
    return '<div class="modal-overlay" data-modal-id="change-password-modal" role="dialog" aria-modal="true" aria-labelledby="cp-modal-title">' +
      '<div class="modal-card modal-sm">' +
      '<div class="modal-head">' +
      '<span class="modal-icon"><i data-lucide="key-round"></i></span>' +
      '<h3 id="cp-modal-title">تغییر رمز عبور</h3>' +
      '<button type="button" class="modal-close" data-modal-close aria-label="بستن"><i data-lucide="x"></i></button>' +
      "</div>" +
      '<form id="changePasswordForm" novalidate>' +
      '<div class="field">' +
      '<label class="field-label" for="cp-current">رمز فعلی <span class="req">*</span></label>' +
      '<div class="input-group has-btn-end">' +
      '<input class="field-control" id="cp-current" type="password" autocomplete="current-password">' +
      '<button type="button" class="group-btn" data-password-toggle aria-label="نمایش رمز"><i data-lucide="eye"></i></button>' +
      "</div></div>" +
      '<div class="field">' +
      '<label class="field-label" for="cp-new">رمز جدید <span class="req">*</span></label>' +
      '<div class="input-group has-btn-end">' +
      '<input class="field-control" id="cp-new" type="password" autocomplete="new-password">' +
      '<button type="button" class="group-btn" data-password-toggle aria-label="نمایش رمز"><i data-lucide="eye"></i></button>' +
      "</div>" +
      '<p class="field-hint">حداقل ۸ کاراکتر شامل حرف بزرگ و عدد.</p>' +
      "</div>" +
      '<div class="field">' +
      '<label class="field-label" for="cp-repeat">تکرار رمز جدید <span class="req">*</span></label>' +
      '<input class="field-control" id="cp-repeat" type="password" autocomplete="new-password">' +
      "</div>" +
      '<p class="field-error hidden" id="cp-error"></p>' +
      '<div class="modal-footer">' +
      '<button type="button" class="btn btn-outline" data-modal-close>انصراف</button>' +
      '<button type="submit" class="btn btn-primary"><i data-lucide="check"></i> ذخیرهٔ رمز جدید</button>' +
      "</div></form></div></div>";
  }

  function bindChangePasswordForm() {
    var form = doc.getElementById("changePasswordForm");
    if (!form) return;
    form.addEventListener("submit", function (event) {
      event.preventDefault();
      var error = doc.getElementById("cp-error");
      var current = doc.getElementById("cp-current");
      var fresh = doc.getElementById("cp-new");
      var repeat = doc.getElementById("cp-repeat");
      var message = "";
      if (!current.value || !fresh.value || !repeat.value) {
        message = "همهٔ فیلدها الزامی هستند.";
      } else if (fresh.value.length < 8 || !/[A-Z]/.test(fresh.value) || !/[0-9]/.test(fresh.value)) {
        message = "رمز جدید باید حداقل ۸ کاراکتر شامل حرف بزرگ و عدد باشد.";
      } else if (fresh.value !== repeat.value) {
        message = "تکرار رمز جدید با رمز جدید یکسان نیست.";
      } else if (fresh.value === current.value) {
        message = "رمز جدید نباید با رمز فعلی یکسان باشد.";
      }
      if (message) {
        error.textContent = message;
        error.classList.remove("hidden");
        return;
      }
      error.classList.add("hidden");
      form.reset();
      var overlay = form.closest(".modal-overlay");
      if (overlay) closeModal(overlay);
      showToast("success", "ذخیره شد", "رمز عبور با موفقیت تغییر کرد (نمونه).");
    });
  }
  /*#endregion */

  /*#region Theme */
  // اولویت: ذخیره‌شده در localStorage → ترجیح سیستم → روشن.
  // آیکون‌ها با CSS کنترل می‌شوند (html.dark-theme) تا همیشه با وضعیت هم‌گام باشند.
  function applyTheme(theme) {
    doc.documentElement.classList.toggle("dark-theme", theme === "dark");
    try { localStorage.setItem("admin-theme", theme); } catch (e) { /* private mode */ }
  }

  function savedTheme() {
    try { return localStorage.getItem("admin-theme"); } catch (e) { return null; }
  }

  applyTheme(savedTheme() || (window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light"));

  // حالت جمع‌شدهٔ سایدبار (فقط روی دسکتاپ اثر می‌گذارد)
  try {
    if (localStorage.getItem("admin-sidebar") === "collapsed") {
      doc.documentElement.classList.add("sidebar-collapsed");
    }
  } catch (e) { /* private mode */ }

  function isDesktop() {
    return window.matchMedia("(min-width: 1024px)").matches;
  }

  doc.addEventListener("click", function (event) {
    var toggle = event.target.closest("[data-theme-toggle]");
    if (!toggle) return;
    var isDark = doc.documentElement.classList.contains("dark-theme");
    applyTheme(isDark ? "light" : "dark");
  });
  /*#endregion */

  /*#region Lucide icons */
  var iconBusy = false;
  function refreshIcons() {
    if (!window.lucide || typeof window.lucide.createIcons !== "function") return;
    // فقط آیکون‌های تبدیل‌نشده را پیدا می‌کنیم تا حلقهٔ بی‌پایان DOM ساخته نشود.
    if (!doc.querySelector("i[data-lucide]")) return;
    if (iconBusy) return;
    iconBusy = true;
    try {
      window.lucide.createIcons();
    } finally {
      // اگر SVG ساخته‌شده هم data-lucide داشته باشد، MutationObserver دوباره آن را
      // تبدیل می‌کند و صفحه بی‌وقفه تغییر می‌کند. نشانه را پاک می‌کنیم.
      doc.querySelectorAll("svg[data-lucide]").forEach(function (svg) {
        svg.removeAttribute("data-lucide");
      });
      iconBusy = false;
    }
  }
  /*#endregion */

  /*#region Sidebar drawer */
  // عناصر lazy خوانده می‌شوند چون پوستهٔ مرکزی ممکن است بعد از لود رندر شود.
  function getSidebar() { return doc.getElementById("sidebar"); }
  function getSideOverlay() { return doc.querySelector(".side-overlay"); }

  function openSidebar() {
    var sidebar = getSidebar();
    if (!sidebar) return;
    sidebar.classList.add("sidebar-open");
    var overlay = getSideOverlay();
    if (overlay) overlay.classList.add("show");
    doc.body.classList.add("no-scroll");
    var btn = doc.querySelector("[data-sidebar-open]");
    if (btn) btn.setAttribute("aria-expanded", "true");
  }

  function closeSidebar() {
    var sidebar = getSidebar();
    if (!sidebar) return;
    sidebar.classList.remove("sidebar-open");
    var overlay = getSideOverlay();
    if (overlay) overlay.classList.remove("show");
    doc.body.classList.remove("no-scroll");
    var btn = doc.querySelector("[data-sidebar-open]");
    if (btn) btn.setAttribute("aria-expanded", "false");
  }

  doc.addEventListener("click", function (event) {
    // دکمهٔ منو در هدر: دسکتاپ → جمع/باز کردن سایدبار؛ موبایل → باز کردن کشو
    var toggle = event.target.closest("[data-sidebar-toggle]");
    if (toggle) {
      if (isDesktop()) {
        var collapsed = doc.documentElement.classList.toggle("sidebar-collapsed");
        try { localStorage.setItem("admin-sidebar", collapsed ? "collapsed" : "open"); } catch (e) { /* private mode */ }
        closeAllFlyouts();
        if (!collapsed) expandOpenGroups();
      } else {
        openSidebar();
      }
      return;
    }
    if (event.target.closest("[data-sidebar-open]")) { openSidebar(); return; }
    if (event.target.closest("[data-sidebar-close]")) { closeSidebar(); return; }
    var overlay = getSideOverlay();
    if (overlay && event.target === overlay) { closeSidebar(); }
  });

  // لینک داخل منوی موبایل: بعد از ناوبری بسته شود
  doc.addEventListener("click", function (event) {
    var link = event.target.closest("#sidebar a");
    if (link && window.matchMedia("(max-width: 1023px)").matches) {
      closeSidebar();
    }
  });
  /*#endregion */

  /*#region Sidebar flyout — زیرمنوها در حالت فقط‌آیکون */
  function flyoutCandidates(panel) {
    var item = panel.closest(".sidebar-item");
    return item ? Array.prototype.slice.call(item.querySelectorAll(".sidebar-link")) : [];
  }

  function closeFlyout(panel) {
    panel.classList.remove("flyout-open");
    panel.style.top = "";
    panel.style.right = "";
    panel.style.maxHeight = "";
  }

  function closeAllFlyouts() {
    doc.querySelectorAll(".card-collapse.flyout-open").forEach(closeFlyout);
  }

  function initSidebarFlyouts() {
    doc.querySelectorAll("#sidebar .sidebar-item").forEach(function (item) {
      var panel = item.querySelector(":scope > .card-collapse");
      var link = item.querySelector(":scope > .sidebar-link");
      if (!panel || !link) return;

      function openFlyout() {
        if (!doc.documentElement.classList.contains("sidebar-collapsed") || !isDesktop()) return;
        panel.style.maxHeight = "none";
        panel.classList.add("flyout-open");
        var linkRect = link.getBoundingClientRect();
        var sidebarRect = getSidebar().getBoundingClientRect();
        var top = Math.max(8, Math.min(linkRect.top, window.innerHeight - panel.offsetHeight - 12));
        panel.style.top = top + "px";
        panel.style.right = (window.innerWidth - sidebarRect.left + 8) + "px";
      }

      item.addEventListener("mouseenter", openFlyout);
      item.addEventListener("mouseleave", function () {
        setTimeout(function () {
          if (!panel.matches(":hover") && flyoutCandidates(panel).every(function (l) { return !l.matches(":hover"); })) {
            closeFlyout(panel);
          }
        }, 140);
      });
      panel.addEventListener("mouseleave", function () {
        setTimeout(function () {
          if (flyoutCandidates(panel).every(function (l) { return !l.matches(":hover"); })) {
            closeFlyout(panel);
          }
        }, 140);
      });
    });
  }
  /*#endregion */

  /*#region Sidebar collapse groups */
  doc.addEventListener("click", function (event) {
    var btn = event.target.closest(".sidebar-link[data-collapse]");
    if (!btn) return;
    // در حالت فقط‌آیکون، زیرمنو با hover باز می‌شود نه کلیک
    if (isDesktop() && doc.documentElement.classList.contains("sidebar-collapsed")) return;
    var panel = btn.nextElementSibling;
    if (!panel || !panel.classList.contains("card-collapse")) return;
    var isOpen = btn.getAttribute("aria-expanded") === "true";

    // فقط یک گروه باز بماند
    doc.querySelectorAll(".sidebar-link[data-collapse][aria-expanded='true']").forEach(function (other) {
      if (other !== btn) {
        other.setAttribute("aria-expanded", "false");
        var otherPanel = other.nextElementSibling;
        if (otherPanel) otherPanel.style.maxHeight = "0px";
      }
    });

    btn.setAttribute("aria-expanded", String(!isOpen));
    panel.style.maxHeight = isOpen ? "0px" : panel.scrollHeight + "px";
  });

  // گروه‌های پیش‌فرض باز را بعد از لود باز کن
  function expandOpenGroups() {
    doc.querySelectorAll(".sidebar-link[data-collapse][aria-expanded='true']").forEach(function (btn) {
      var panel = btn.nextElementSibling;
      if (panel) panel.style.maxHeight = panel.scrollHeight + "px";
    });
  }
  /*#endregion */

  /*#region Dropdowns */
  function closeAllDropdowns(except) {
    doc.querySelectorAll(".dropdown-menu.open").forEach(function (menu) {
      if (menu !== except) {
        menu.classList.remove("open");
        var toggle = doc.querySelector("[data-dropdown-toggle='" + menu.getAttribute("data-dropdown-id") + "']");
        if (toggle) toggle.setAttribute("aria-expanded", "false");
      }
    });
  }

  doc.addEventListener("click", function (event) {
    var toggle = event.target.closest("[data-dropdown-toggle]");
    if (toggle) {
      var menu = doc.querySelector("[data-dropdown-id='" + toggle.getAttribute("data-dropdown-toggle") + "']");
      if (menu) {
        var wasOpen = menu.classList.contains("open");
        closeAllDropdowns(menu);
        menu.classList.toggle("open", !wasOpen);
        toggle.setAttribute("aria-expanded", String(!wasOpen));
      }
      return;
    }
    // کلیک بیرون از منوی باز → بستن
    if (!event.target.closest(".dropdown-menu")) {
      closeAllDropdowns(null);
    }
  });
  /*#endregion */

  /*#region Modals */
  var lastFocused = null;

  function openModal(id) {
    var overlay = doc.querySelector(".modal-overlay[data-modal-id='" + id + "']");
    if (!overlay) return;
    lastFocused = doc.activeElement;
    overlay.classList.add("open");
    doc.body.classList.add("no-scroll");
    var focusable = overlay.querySelector("input, button, select, textarea, a[href]");
    if (focusable) focusable.focus();
  }

  function closeModal(overlay) {
    overlay.classList.remove("open");
    doc.body.classList.remove("no-scroll");
    if (lastFocused && lastFocused.focus) lastFocused.focus();
  }

  /* مودالهایی که توسط Blazor رندر میشوند وضعیتشان در C# است. اگر اینجا کلاس
     open را برداریم، Blazor فکر میکند مودال باز است و دفعهٔ بعد آن را دوباره
     نمینویسد — مودال بسته میماند ولی دیگر بار باز نمیشود. در این حالت کلیک را
     به دکمهٔ انصراف مودال هدایت میکنیم تا @onclick آن وضعیت را تغییر دهد. */
  function dismissOverlay(overlay) {
    if (!overlay) return;
    if (overlay.hasAttribute("data-blazor-modal")) {
      var dismiss = overlay.querySelector("[data-modal-close]");
      if (dismiss) { dismiss.click(); return; }
    }
    closeModal(overlay);
  }

  doc.addEventListener("click", function (event) {
    var openBtn = event.target.closest("[data-modal-open]");
    if (openBtn) { openModal(openBtn.getAttribute("data-modal-open")); return; }

    var closeBtn = event.target.closest("[data-modal-close]");
    if (closeBtn) {
      var overlay = closeBtn.closest(".modal-overlay");
      // دکمهٔ انصراف مودال Blazor خودش وضعیت را تغییر میدهد؛ فقط همان اجرا شود
      if (overlay && !overlay.hasAttribute("data-blazor-modal")) closeModal(overlay);
      return;
    }

    // کلیک روی پس‌زمینه
    if (event.target.classList && event.target.classList.contains("modal-overlay")) {
      dismissOverlay(event.target);
    }
  });

  doc.addEventListener("keydown", function (event) {
    if (event.key !== "Escape") return;
    var openOverlay = doc.querySelector(".modal-overlay.open");
    if (openOverlay) { dismissOverlay(openOverlay); return; }
    closeAllDropdowns(null);
    closeAllFlyouts();
    closeSidebar();
  });
  /*#endregion */

  /*#region Entity picker (انتخابگر موجودیت — مثل مودال جستجوی بیمار مرجع) */
  // مودال انتخابگر: .modal-overlay[data-picker-target="#inputId"]
  // جستجو: input[data-picker-search]، آیتم‌ها: button.picker-item[data-picker-value][data-picker-label]
  doc.addEventListener("input", function (event) {
    var search = event.target.closest("[data-picker-search]");
    if (!search) return;
    var modal = search.closest(".modal-overlay");
    if (!modal) return;
    var query = search.value.trim().toLowerCase();
    var visible = 0;
    modal.querySelectorAll(".picker-item").forEach(function (item) {
      var match = item.textContent.toLowerCase().indexOf(query) > -1;
      item.style.display = match ? "" : "none";
      if (match) visible++;
    });
    var empty = modal.querySelector(".picker-empty");
    if (empty) empty.classList.toggle("hidden", visible > 0);
  });

  doc.addEventListener("click", function (event) {
    var item = event.target.closest(".picker-item");
    if (!item) return;
    var modal = item.closest(".modal-overlay");
    if (!modal) return;
    var targetSel = modal.getAttribute("data-picker-target");
    var target = targetSel && doc.querySelector(targetSel);
    if (target) {
      target.value = item.getAttribute("data-picker-label") || item.textContent.trim();
      var value = item.getAttribute("data-picker-value");
      if (value) target.setAttribute("data-picker-value", value);
      target.dispatchEvent(new Event("change", { bubbles: true }));
    }
    var search = modal.querySelector("[data-picker-search]");
    if (search) search.value = "";
    modal.querySelectorAll(".picker-item").forEach(function (row) { row.style.display = ""; });
    var empty = modal.querySelector(".picker-empty");
    if (empty) empty.classList.add("hidden");
    closeModal(modal);
    showToast("info", "انتخاب شد", "مورد انتخاب‌شده در فیلد قرار گرفت (نمونه).");
  });
  /*#endregion */

  /*#region Tabs */
  doc.addEventListener("click", function (event) {
    var tabBtn = event.target.closest("[data-tab-target]");
    if (!tabBtn) return;
    var scope = tabBtn.closest("[data-tabs]") || doc;
    var targetId = tabBtn.getAttribute("data-tab-target");

    scope.querySelectorAll("[data-tab-target]").forEach(function (btn) {
      btn.classList.toggle("is-active", btn === tabBtn);
      btn.setAttribute("aria-selected", String(btn === tabBtn));
    });
    scope.querySelectorAll(".tab-panel").forEach(function (panel) {
      panel.classList.toggle("is-active", panel.getAttribute("data-tab-panel") === targetId);
    });
  });
  /*#endregion */

  /*#region Accordion */
  doc.addEventListener("click", function (event) {
    var head = event.target.closest(".acc-head");
    if (!head) return;
    var body = head.nextElementSibling;
    if (!body || !body.classList.contains("acc-body")) return;
    var isOpen = head.getAttribute("aria-expanded") === "true";
    head.setAttribute("aria-expanded", String(!isOpen));
    body.style.maxHeight = isOpen ? "0px" : body.scrollHeight + "px";
  });
  /*#endregion */

  /*#region Toasts */
  var ICONS = {
    success: "check-circle-2",
    danger: "circle-x",
    warning: "triangle-alert",
    info: "info"
  };

  function showToast(type, title, text) {
    var stack = doc.querySelector(".toast-stack");
    if (!stack) return;
    var item = doc.createElement("div");
    item.className = "toast-item is-" + (type || "info");
    item.innerHTML =
      '<span class="toast-icon"><i data-lucide="' + (ICONS[type] || ICONS.info) + '"></i></span>' +
      '<div class="min-w-0"><p class="toast-title"></p><p class="toast-text"></p></div>' +
      '<button type="button" class="toast-close" aria-label="بستن"><i data-lucide="x"></i></button>';
    item.querySelector(".toast-title").textContent = title || "";
    item.querySelector(".toast-text").textContent = text || "";
    stack.appendChild(item);
    refreshIcons();

    requestAnimationFrame(function () { item.classList.add("show"); });

    function dismiss() {
      item.classList.remove("show");
      setTimeout(function () { item.remove(); }, 300);
    }

    item.querySelector(".toast-close").addEventListener("click", dismiss);
    setTimeout(dismiss, 4200);
  }

  // دکمه‌های نمایشی: data-toast="type" data-toast-title="..." data-toast-text="..."
  doc.addEventListener("click", function (event) {
    var trigger = event.target.closest("[data-toast]");
    if (!trigger) return;
    showToast(
      trigger.getAttribute("data-toast"),
      trigger.getAttribute("data-toast-title") || "",
      trigger.getAttribute("data-toast-text") || ""
    );
  });
  /*#endregion */

  /*#region Alerts dismiss */
  doc.addEventListener("click", function (event) {
    var closeBtn = event.target.closest(".alert-close");
    if (!closeBtn) return;
    var alertBox = closeBtn.closest(".alert");
    if (alertBox) {
      alertBox.style.transition = "opacity 0.3s ease";
      alertBox.style.opacity = "0";
      setTimeout(function () { alertBox.remove(); }, 300);
    }
  });
  /*#endregion */

  /*#region Password visibility */
  doc.addEventListener("click", function (event) {
    var btn = event.target.closest("[data-password-toggle]");
    if (!btn) return;
    var input = btn.parentElement.querySelector("input");
    if (!input) return;
    var show = input.type === "password";
    input.type = show ? "text" : "password";
    btn.setAttribute("aria-label", show ? "پنهان کردن رمز" : "نمایش رمز");
    var icon = btn.querySelector("i");
    if (icon) {
      var next = show ? "eye-off" : "eye";
      icon.setAttribute("data-lucide", next);
      refreshIcons();
    }
  });
  /*#endregion */

  /*#region OTP inputs */
  doc.querySelectorAll(".otp-row").forEach(function (row) {
    var inputs = Array.prototype.slice.call(row.querySelectorAll(".otp-input"));

    inputs.forEach(function (input, index) {
      input.addEventListener("input", function () {
        input.value = input.value.replace(/[^0-9\u06F0-\u06F9]/g, "").slice(-1);
        if (input.value && index < inputs.length - 1) inputs[index + 1].focus();
      });
      input.addEventListener("keydown", function (event) {
        if (event.key === "Backspace" && !input.value && index > 0) inputs[index - 1].focus();
      });
      input.addEventListener("paste", function (event) {
        var pasted = (event.clipboardData || window.clipboardData).getData("text");
        var digits = pasted.replace(/[^0-9\u06F0-\u06F9]/g, "").slice(0, inputs.length);
        if (!digits) return;
        event.preventDefault();
        digits.split("").forEach(function (digit, offset) {
          if (inputs[offset]) inputs[offset].value = digit;
        });
        if (digits.length < inputs.length) inputs[digits.length].focus();
      });
    });
  });
  /*#endregion */

  /*#region File upload */
  doc.querySelectorAll(".file-drop input[type='file']").forEach(function (input) {
    var drop = input.closest(".file-drop");
    var list = drop.parentElement.querySelector(".file-list");
    if (!list) return;

    function renderFiles(files) {
      list.innerHTML = "";
      Array.prototype.slice.call(files).forEach(function (file) {
        var item = doc.createElement("div");
        item.className = "file-item";
        var name = doc.createElement("span");
        name.className = "file-name";
        name.textContent = file.name;
        var size = doc.createElement("span");
        size.className = "file-size";
        size.textContent = Math.max(1, Math.round(file.size / 1024)) + " KB";
        item.appendChild(name);
        item.appendChild(size);
        list.appendChild(item);
      });
    }

    input.addEventListener("change", function () { renderFiles(input.files); });

    ["dragover", "dragleave", "drop"].forEach(function (type) {
      drop.addEventListener(type, function (event) {
        event.preventDefault();
        drop.classList.toggle("dragover", type === "dragover");
        if (type === "drop" && event.dataTransfer.files.length) {
          try { input.files = event.dataTransfer.files; } catch (e) { /* Safari */ }
          renderFiles(event.dataTransfer.files);
        }
      });
    });
  });
  /*#endregion */

  /*#region Checkbox select-all */
  doc.querySelectorAll("input[data-select-all]").forEach(function (master) {
    var table = master.closest("table");
    if (!table) return;
    master.addEventListener("change", function () {
      table.querySelectorAll("tbody input[type='checkbox']").forEach(function (box) {
        box.checked = master.checked;
      });
    });
    table.addEventListener("change", function () {
      var boxes = Array.prototype.slice.call(table.querySelectorAll("tbody input[type='checkbox']"));
      master.checked = boxes.length > 0 && boxes.every(function (box) { return box.checked; });
      master.indeterminate = !master.checked && boxes.some(function (box) { return box.checked; });
    });
  });
  /*#endregion */

  /*#region Demo table filter */
  doc.querySelectorAll("[data-table-filter]").forEach(function (input) {
    var table = doc.querySelector(input.getAttribute("data-table-filter"));
    if (!table) return;
    input.addEventListener("input", function () {
      var query = input.value.trim().toLowerCase();
      table.querySelectorAll("tbody tr").forEach(function (row) {
        row.style.display = row.textContent.toLowerCase().indexOf(query) > -1 ? "" : "none";
      });
    });
  });
  /*#endregion */

  /*#region Loading buttons (demo) */
  doc.addEventListener("click", function (event) {
    var btn = event.target.closest("[data-loading-demo]");
    if (!btn || btn.classList.contains("is-loading")) return;
    btn.classList.add("is-loading");
    setTimeout(function () {
      btn.classList.remove("is-loading");
      showToast("success", "انجام شد", "عملیات نمونه با موفقیت انجام شد.");
    }, 1600);
  });
  /*#endregion */

  /*#region Char counter */
  doc.querySelectorAll("textarea[data-counter]").forEach(function (area) {
    var counter = doc.querySelector(area.getAttribute("data-counter"));
    if (!counter) return;
    var max = parseInt(area.getAttribute("maxlength") || "0", 10);
    function update() {
      counter.textContent = (max > 0 ? max - area.value.length : area.value.length) + (max > 0 ? " کاراکتر باقی مانده" : " کاراکتر");
    }
    area.addEventListener("input", update);
    update();
  });
  /*#endregion */

  /*#region Rich text editor (ویرایشگر نمونه قالب) */
  doc.querySelectorAll("[data-editor]").forEach(function (editor) {
    var area = editor.querySelector(".editor-area");
    if (!area) return;

    function syncEmptyFlag() {
      area.setAttribute("data-empty", area.textContent.trim() === "" && !area.querySelector("img") ? "true" : "false");
    }

    editor.querySelectorAll("[data-cmd]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        var cmd = btn.getAttribute("data-cmd");
        var arg = btn.getAttribute("data-cmd-arg") || null;
        area.focus();
        if (cmd === "createLink") {
          var url = window.prompt("آدرس لینک:", "https://");
          if (!url) return;
          doc.execCommand("createLink", false, url);
        } else {
          doc.execCommand(cmd, false, arg);
        }
        syncEmptyFlag();
      });
    });

    area.addEventListener("input", syncEmptyFlag);
    syncEmptyFlag();
  });
  /*#endregion */

  /*#region Init */
  function init() {
    renderChrome();
    refreshIcons();
    expandOpenGroups();
    initSidebarFlyouts();

    // بلیزر بعد از بارگذاری اولیه، محتوای صفحه را رندر می‌کند؛
    // آیکون‌های data-lucide آن محتوا باید دوباره تبدیل شوند.
    var iconTimer = null;
    function scheduleIconRefresh() {
      if (iconTimer) return;
      iconTimer = setTimeout(function () {
        iconTimer = null;
        refreshIcons();
      }, 60);
    }
    if (doc.body && typeof MutationObserver !== "undefined") {
      var observer = new MutationObserver(function (mutations) {
        var hasLucide = false;
        mutations.forEach(function (m) {
          m.addedNodes.forEach(function (n) {
            if (!n || n.nodeType !== 1) return;
            // فقط آیکون خام (<i data-lucide>) محرک است؛ SVG ساخته‌شده محرک نیست.
            if ((n.tagName === "I" && n.hasAttribute && n.hasAttribute("data-lucide")) ||
                (n.querySelector && n.querySelector("i[data-lucide]"))) {
              hasLucide = true;
            }
          });
        });
        if (hasLucide) scheduleIconRefresh();
      });
      observer.observe(doc.body, { childList: true, subtree: true });
    }
  }

  if (doc.readyState === "loading") {
    doc.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
  /*#endregion */
})();
