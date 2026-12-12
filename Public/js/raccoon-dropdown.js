// V1.1
/* Alpine component: Dropdown form select with cursor key navigation. */

if (!window.__dropdownLoaded) {
    window.__dropdownLoaded = true;

    const registerDropdown = () => {
        Alpine.data('dropdown', ({
            selectedValue = '',
            selectedTitle = '',
            hasServerError = false
        } = {}) => ({
            open: false,
            selectedValue,
            selectedTitle,
            hasServerError,
            activeIndex: -1,
            dropUp: false,

            init() {
                this.$root.addEventListener('keydown', (event) => {
                    if (event.key === 'Tab' && this.open) {
                        this.onTab(event);
                    } else if (this.open && event.key.length === 1 && event.key !== ' ' && !event.ctrlKey && !event.metaKey && !event.altKey) {
                        this.onPrintableChar(event);
                    }
                }, true);
            },

            menuItems() {
                return Array.from(this.$refs.panel ? this.$refs.panel.querySelectorAll('[role="option"], button') : []);
            },

            items() {
                return this.menuItems();
            },

            onPrintableChar(event) {
                const char = event.key.toLowerCase();
                const list = this.menuItems();
                if (list.length === 0) return;

                const currentIndex = list.indexOf(document.activeElement);
                const baseIndex = currentIndex !== -1 ? currentIndex : this.activeIndex;
                const start = baseIndex >= 0 ? baseIndex + 1 : 0;

                for (let i = 0; i < list.length; i++) {
                    const index = (start + i) % list.length;
                    const item = list[index];
                    if (item.disabled || item.getAttribute('aria-disabled') === 'true') {
                        continue;
                    }
                    const text = (item.innerText || item.textContent || '').trim().toLowerCase();
                    if (text.startsWith(char)) {
                        event.preventDefault();
                        event.stopPropagation();
                        this.activeIndex = index;
                        item.focus();
                        return;
                    }
                }
            },

            onTab(event) {
                if (!this.open) return;
                event.preventDefault();
                event.stopPropagation();

                const panel = this.$refs.panel;
                const btn = this.$refs.button || this.$root.querySelector('[x-ref="button"]');

                const focusable = Array.from(document.querySelectorAll(
                    'a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])'
                )).filter(el => !el.disabled && el.offsetParent !== null && !panel?.contains(el));

                const btnIndex = focusable.indexOf(btn);
                this.close();

                if (event.shiftKey) {
                    if (panel && panel.contains(document.activeElement)) {
                        btn?.focus();
                    } else {
                        const prev = btnIndex > 0 ? focusable[btnIndex - 1] : btn;
                        prev?.focus();
                    }
                } else {
                    if (btnIndex !== -1 && btnIndex + 1 < focusable.length) {
                        focusable[btnIndex + 1].focus();
                    } else {
                        btn?.focus();
                    }
                }
            },

            updatePlacement() {
                if (!this.$refs.button || !this.$refs.panel) return;
                const btnRect = this.$refs.button.getBoundingClientRect();
                const panelHeight = this.$refs.panel.offsetHeight || 200;
                const spaceBelow = window.innerHeight - btnRect.bottom;
                const spaceAbove = btnRect.top;
                const shouldDropUp = spaceBelow < panelHeight + 16 && spaceAbove > spaceBelow;
                this.dropUp = shouldDropUp;

                if (shouldDropUp) {
                    this.$refs.panel.style.bottom = '100%';
                    this.$refs.panel.style.marginBottom = '0.5rem';
                    this.$refs.panel.style.marginTop = '0';
                    this.$refs.panel.style.top = 'auto';
                } else {
                    this.$refs.panel.style.bottom = '';
                    this.$refs.panel.style.marginBottom = '';
                    this.$refs.panel.style.marginTop = '';
                    this.$refs.panel.style.top = '';
                }
            },

            openMenu() {
                this.open = true;
                this.$nextTick(() => {
                    this.updatePlacement();
                    const list = this.menuItems();
                    if (list.length > 0) {
                        const sel = list.findIndex(el => el.getAttribute('aria-selected') === 'true');
                        const target = sel !== -1 ? sel : 0;
                        this.activeIndex = target;
                        list[target].focus();
                    }
                });
            },

            close(focusAfter) {
                this.open = false;
                this.activeIndex = -1;
                this.dropUp = false;
                if (this.$refs.panel) {
                    this.$refs.panel.style.bottom = '';
                    this.$refs.panel.style.marginBottom = '';
                    this.$refs.panel.style.marginTop = '';
                    this.$refs.panel.style.top = '';
                }
                if (focusAfter) {
                    focusAfter.focus();
                }
            },

            select(val, title) {
                this.selectedValue = val;
                this.selectedTitle = title;
                this.close(this.$refs.button);
                this.hasServerError = false;
                this.$dispatch('dropdown-change', { value: val, title });
            },

            nextItem() {
                const list = this.menuItems();
                if (list.length === 0) return;
                this.activeIndex = (this.activeIndex + 1) % list.length;
                list[this.activeIndex].focus();
            },

            prevItem() {
                const list = this.menuItems();
                if (list.length === 0) return;
                this.activeIndex = (this.activeIndex - 1 + list.length) % list.length;
                list[this.activeIndex].focus();
            },

            firstItem() {
                const list = this.menuItems();
                if (list.length === 0) return;
                this.activeIndex = 0;
                list[0].focus();
            },

            lastItem() {
                const list = this.menuItems();
                if (list.length === 0) return;
                this.activeIndex = list.length - 1;
                list[list.length - 1].focus();
            }
        }));
    };

    if (window.Alpine) {
        registerDropdown();
    } else {
        document.addEventListener('alpine:init', registerDropdown);
    }
}
