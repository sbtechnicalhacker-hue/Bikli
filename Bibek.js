/* Bibek.js — performance + UX helpers for Bikli Restaurant
   Use with: <script src="Bibek.js" defer></script>
*/
(() => {
  // ---------- tiny utils ----------
  const $ = (sel, ctx = document) => ctx.querySelector(sel);
  const $$ = (sel, ctx = document) => Array.from(ctx.querySelectorAll(sel));
  const throttle = (fn, wait = 150) => {
    let last = 0, t;
    return (...args) => {
      const now = Date.now();
      if (now - last >= wait) {
        last = now; fn(...args);
      } else {
        clearTimeout(t);
        t = setTimeout(() => { last = Date.now(); fn(...args); }, wait - (now - last));
      }
    };
  };

  // ---------- 0) Preloader (optional) ----------
  // Add this HTML if you want a loader:
  // <div id="loader"><div class="spinner"></div></div>
  window.addEventListener("load", () => {
    const loader = $("#loader");
    if (loader) loader.style.display = "none";
  });

  document.addEventListener("DOMContentLoaded", () => {
    // cache refs
    const navbar = $("#navbar");
    const navLinks = $$(".nav-link");
    const sections = ["home","menu","gallery","contact"]
      .map(id => ({ id, el: document.getElementById(id) }))
      .filter(s => !!s.el);

    // ---------- 1) Insert a mobile toggle if missing ----------
    let navToggle = $("#navToggle");
    if (!navToggle) {
      navToggle = document.createElement("button");
      navToggle.id = "navToggle";
      navToggle.setAttribute("aria-label", "Toggle navigation");
      navToggle.innerHTML = `
        <span style="display:inline-block;width:24px;height:2px;background:#fff;box-shadow:0 6px 0 #fff,0 -6px 0 #fff;"></span>
      `;
      // place it at the end of the .navbar first row
      const navContainer = $(".navbar .container") || $(".navbar");
      if (navContainer) navContainer.appendChild(navToggle);
    }

    const navLinksContainer = $("#navLinks") || $(".nav-links");
    const closeNav = () => navLinksContainer?.classList.remove("open");
    const toggleNav = () => navLinksContainer?.classList.toggle("open");

    navToggle?.addEventListener("click", toggleNav);
    navLinks.forEach(a => a.addEventListener("click", closeNav));

    // Minimal styles (only apply if you haven't added CSS for mobile menu)
    const ensureMenuStyles = () => {
      if (!document.getElementById("bikli-inline-nav-styles")) {
        const s = document.createElement("style");
        s.id = "bikli-inline-nav-styles";
        s.textContent = `
          @media (max-width: 768px){
            .nav-links{ display:none; flex-direction:column; gap:12px; background:#dc2626; padding:12px; border-radius:8px; }
            .nav-links.open{ display:flex; }
            #navToggle{ background:transparent;border:0;cursor:pointer;margin-left:12px; }
          }
          .navbar.sticky-shadow{ box-shadow:0 6px 18px rgba(0,0,0,.12); }
          .nav-link.active{ color:#facc15 !important; }
          .reveal{ opacity:0; transform: translateY(12px); transition:opacity .6s ease, transform .6s ease; }
          .reveal.show{ opacity:1; transform:none; }
        `;
        document.head.appendChild(s);
      }
    };
    ensureMenuStyles();

    // ---------- 2) Smooth scroll for internal links ----------
    const prefersReduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    const smoothScrollTo = (target) => {
      const el = typeof target === "string" ? $(target) : target;
      if (!el) return;
      const top = el.getBoundingClientRect().top + window.scrollY - 70; // offset for sticky nav
      window.scrollTo({ top, behavior: prefersReduced ? "auto" : "smooth" });
    };

    navLinks.forEach(link => {
      const href = link.getAttribute("href") || "";
      if (href.startsWith("#")) {
        link.addEventListener("click", (e) => {
          e.preventDefault();
          smoothScrollTo(href);
          history.pushState(null, "", href);
        });
      }
    });

    // ---------- 3) Sticky navbar shadow on scroll ----------
    const onScrollDecor = throttle(() => {
      if (!navbar) return;
      if (window.scrollY > 4) navbar.classList.add("sticky-shadow");
      else navbar.classList.remove("sticky-shadow");
    }, 100);
    window.addEventListener("scroll", onScrollDecor);
    onScrollDecor();

    // ---------- 4) Active link highlight based on section in view ----------
    const sectionObserver = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          const id = entry.target.id;
          navLinks.forEach(a => a.classList.toggle("active", a.getAttribute("href") === `#${id}`));
        }
      });
    }, { rootMargin: "-40% 0px -50% 0px", threshold: 0 });
    sections.forEach(s => sectionObserver.observe(s.el));

    // ---------- 5) Reveal-on-scroll animations ----------
    const revealables = [
      ...$$(".menu-card"),
      ...$$(".gallery-item"),
      ...$$(".contact-item"),
      ...$$(".footer-section"),
      ...$$(".section-header"),
    ];
    revealables.forEach(el => el.classList.add("reveal"));
    const revealObserver = new IntersectionObserver((entries, obs) => {
      entries.forEach(e => {
        if (e.isIntersecting) {
          e.target.classList.add("show");
          obs.unobserve(e.target);
        }
      });
    }, { threshold: 0.15 });
    revealables.forEach(el => revealObserver.observe(el));

    // ---------- 6) Lazy-load images (native + fallback) ----------
    // Add loading="lazy" if missing
    $$("img").forEach(img => {
      if (!img.hasAttribute("loading")) img.setAttribute("loading", "lazy");
    });

    // Fallback for very old browsers using IntersectionObserver to set data-src -> src
    const lazyImgs = $$("img[data-src]");
    if (lazyImgs.length) {
      const imgObserver = new IntersectionObserver((entries, obs) => {
        entries.forEach(e => {
          if (e.isIntersecting) {
            const img = e.target;
            img.src = img.getAttribute("data-src");
            img.removeAttribute("data-src");
            obs.unobserve(img);
          }
        });
      }, { rootMargin: "200px 0px" });
      lazyImgs.forEach(img => imgObserver.observe(img));
    }

    // ---------- 7) Optional: Lazy-load Google Map iframe ----------
    // In your HTML, replace src with data-src on the <iframe>:
    // <iframe data-src="https://www.google.com/maps/..." width="750" height="300"></iframe>
    const mapIframe = document.querySelector('iframe[data-src]');
    if (mapIframe) {
      const mapObs = new IntersectionObserver((entries, obs) => {
        entries.forEach(e => {
          if (e.isIntersecting) {
            mapIframe.src = mapIframe.getAttribute("data-src");
            mapIframe.removeAttribute("data-src");
            obs.unobserve(mapIframe);
          }
        });
      }, { rootMargin: "400px 0px" });
      mapObs.observe(mapIframe);
    }

    // ---------- 8) Small parallax for hero background ----------
    const hero = $(".hero");
    const parallax = throttle(() => {
      if (!hero) return;
      const y = Math.min(30, window.scrollY * 0.05); // clamp small shift
      hero.style.backgroundPosition = `center calc(50% + ${y}px)`;
    }, 20);
    window.addEventListener("scroll", parallax);

    // ---------- 9) Accessibility: focus outline for keyboard users ----------
    let hadKeyboardEvent = false;
    const keyboardMod = () => { document.documentElement.classList.add("user-is-tabbing"); };
    const mouseMod = () => { document.documentElement.classList.remove("user-is-tabbing"); };
    window.addEventListener("keydown", (e) => {
      if (e.key === "Tab") { hadKeyboardEvent = true; keyboardMod(); }
    });
    window.addEventListener("mousedown", () => { if (hadKeyboardEvent) mouseMod(); });

    // ---------- 10) Performance marks (dev console) ----------
    if (performance && performance.mark) {
      performance.mark("bikli:dom-ready");
      window.addEventListener("load", () => {
        performance.mark("bikli:window-load");
        const nav = performance.getEntriesByType("navigation")[0];
        if (nav) {
          console.log("[Bikli] TTFB:", Math.round(nav.responseStart), "ms");
          console.log("[Bikli] DOMContentLoaded:", Math.round(nav.domContentLoadedEventEnd), "ms");
          console.log("[Bikli] Load:", Math.round(nav.loadEventEnd), "ms");
        }
      });
    }

    // ---------- 11) Service worker (optional, add sw.js to enable) ----------
    if ("serviceWorker" in navigator) {
      navigator.serviceWorker.register("/sw.js").catch(() => {});
    }
  });
})();
const toggleBtn = document.getElementById("theme-toggle");

// Load saved theme if any
if (localStorage.getItem("theme") === "dark") {
  document.body.classList.add("dark-mode");
  toggleBtn.textContent = "☀️ Light Mode";
}

toggleBtn.addEventListener("click", () => {
  document.body.classList.toggle("dark-mode");

  if (document.body.classList.contains("dark-mode")) {
    toggleBtn.textContent = "☀️ Light Mode";
    localStorage.setItem("theme", "dark");
  } else {
    toggleBtn.textContent = "🌙 Dark Mode";
    localStorage.setItem("theme", "light");
  }
});
