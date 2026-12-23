// V1.0
/* PopOver: turns the arrow of a native popover to the side on which CSS anchor positioning placed the panel. */

if (!window.__popoverLoaded) {
    window.__popoverLoaded = true;

    const openPanels = new Set();
    let frame = 0;

    const sideOf = (trigger, panel) => {
        if (panel.top >= trigger.bottom) return 'bottom';
        if (panel.bottom <= trigger.top) return 'top';
        if (panel.right <= trigger.left) return 'left';
        if (panel.left >= trigger.right) return 'right';
        return '';
    };

    const placeArrow = (panel) => {
        const button = document.querySelector(`[popovertarget="${CSS.escape(panel.id)}"]:not([popovertargetaction])`);
        const arrow = panel.querySelector(':scope > [data-popover-arrow]');
        if (!button || !arrow) return;

        const trigger = button.getBoundingClientRect();
        const box = panel.getBoundingClientRect();
        const side = sideOf(trigger, box);
        arrow.style.left = '';
        arrow.style.top = '';
        if (!side) {
            panel.removeAttribute('data-side');
            return;
        }
        panel.setAttribute('data-side', side);

        // Point at the middle of the button, but stay clear of the rounded corners
        const clamp = (value, size) => Math.min(Math.max(value, 12), size - 24) + 'px';
        if (side === 'top' || side === 'bottom') {
            arrow.style.left = clamp(trigger.left + trigger.width / 2 - box.left - 7, box.width);
        } else {
            arrow.style.top = clamp(trigger.top + trigger.height / 2 - box.top - 7, box.height);
        }
    };

    // Anchor positioning moves and flips the panel while the frame is rendered, after
    // `requestAnimationFrame` callbacks. So measure in a task that runs after that frame.
    const scheduleUpdate = () => {
        if (!openPanels.size || frame) return;
        frame = requestAnimationFrame(() => setTimeout(() => {
            frame = 0;
            openPanels.forEach((panel) => {
                if (panel.isConnected) placeArrow(panel);
                else openPanels.delete(panel);
            });
        }));
    };

    // `toggle` does not bubble, so it is caught in the capture phase
    document.addEventListener('toggle', (event) => {
        const panel = event.target;
        if (!(panel instanceof Element) || !panel.matches('[data-raccoon-popover]')) return;
        // Without anchor positioning the panel is centered on the screen, so it gets no arrow
        if (!CSS.supports('position-area', 'bottom')) return;

        if (event.newState === 'open') {
            openPanels.add(panel);
            placeArrow(panel);
        } else {
            openPanels.delete(panel);
            panel.removeAttribute('data-side');
        }
    }, true);

    window.addEventListener('scroll', scheduleUpdate, { capture: true, passive: true });
    window.addEventListener('resize', scheduleUpdate);
}
