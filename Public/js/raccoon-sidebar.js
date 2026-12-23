// Public/js/raccoon-sidebar.js
// Raccoon Alpine CSP components of the Sidebar: the collapsed state of the page (store) and the
// menu filter and tooltip of the sidebar itself (data).

if (!window.__raccoonSidebarLoaded) {
  window.__raccoonSidebarLoaded = true;

  const STORAGE_PREFIX = 'raccoon-sidebar-collapsed:';

  const register = () => {
    // Collapsed state. The page reads it through `$store.sidebar.collapsed` (see `sidebarLayout()`).
    // The sidebar passes its storage key (`SidebarData.storageKey`), so each page or app keeps its own choice.
    Alpine.store('sidebar', {
      collapsed: false,
      storageKey: '',

      // A stored choice wins; without one, screens below the Tailwind `lg` breakpoint start collapsed
      load(storageKey) {
        this.storageKey = STORAGE_PREFIX + storageKey;
        let stored = null;
        try {
          stored = window.localStorage.getItem(this.storageKey);
        } catch (e) {
          stored = null;
        }
        this.collapsed = stored === null ? window.innerWidth < 1024 : stored === 'true';
      },

      toggle() {
        this.collapsed = !this.collapsed;
        try {
          window.localStorage.setItem(this.storageKey, String(this.collapsed));
        } catch (e) {
          // storage is unavailable: the choice only lasts for this page
        }
      },
    });

    Alpine.data('sidebar', (storageKey) => ({
      search: '',
      tip: '',
      tipTop: 0,

      init() {
        Alpine.store('sidebar').load(storageKey);
      },

      get query() {
        return this.search.toLowerCase().trim();
      },

      // While collapsed the filter is hidden, so a leftover filter must not hide menu items
      matches(el) {
        if (Alpine.store('sidebar').collapsed || !this.query) return true;
        return (el.textContent + ' ' + (el.dataset.search || '')).toLowerCase().includes(this.query);
      },

      sectionMatches(el) {
        if (Alpine.store('sidebar').collapsed || !this.query) return true;
        return Array.from(el.querySelectorAll('li')).some((li) => this.matches(li));
      },

      // Enter in the filter follows the first menu link that is still visible
      openFirst() {
        const link = Array.from(this.$root.querySelectorAll('li a')).find((a) => a.offsetParent !== null);
        if (link) link.click();
      },

      // Tooltip with the label of the hovered or focused item, only while the sidebar is collapsed
      showTip(event) {
        const item = Alpine.store('sidebar').collapsed && event.target.closest ? event.target.closest('li') : null;
        const label = item && item.querySelector('[data-sidebar-label]');
        if (!label) {
          this.tip = '';
          return;
        }
        const rect = item.getBoundingClientRect();
        this.tip = label.textContent.trim();
        this.tipTop = rect.top + rect.height / 2;
      },

      hideTip() {
        this.tip = '';
      },
    }));
  };

  if (window.Alpine) {
    register();
  } else {
    document.addEventListener('alpine:init', register);
  }
}
