// This file is part of Moodle - http://moodle.org/
//
// Moodle is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// Moodle is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with Moodle.  If not, see <http://www.gnu.org/licenses/>.

/**
 * Snap's settings page tabs (admin_setting_tabs.mustache).
 *
 * From 992px wide they're a list down the left. On narrower screens they're a row, like the secondary navigation: the
 * tabs that fit, and the rest under More. A tab under More becomes a menu item there, and More shows as the current
 * tab when the current tab is under it, as in core/moremenu. That module isn't used, as it keeps whether its menu is
 * a tab list in one variable for every menu on the page, and Snap's custom menu bar is one too.
 *
 * Also keeps the tab that was open when the page reloads, as after Save changes.
 *
 * @module     theme_snap/admin_tabs
 * @copyright  2026 PickledKitty
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

import $ from 'jquery';
import {Tab} from 'bootstrap';

const WIDE = window.matchMedia('(min-width: 992px)');

/**
 * Set up a tab list.
 *
 * @param {string} listId The tab list's id.
 */
export const init = listId => {
    const list = document.getElementById(listId);
    if (!list) {
        return;
    }
    const more = list.querySelector('[data-region="morebutton"]');
    const toggle = more.querySelector('[data-bs-toggle="dropdown"]');
    const dropdown = more.querySelector('[data-region="moredropdown"]');
    const tabItems = Array.from(list.children).filter(item => item !== more);

    restoreSavedTab(list);

    /**
     * Put a tab's item in the row (before More), as a tab.
     *
     * @param {HTMLElement} item The tab's list item.
     */
    const intoRow = item => {
        const link = item.querySelector('a');
        link.setAttribute('role', 'tab');
        link.classList.replace('dropdown-item', 'nav-link');
        item.setAttribute('role', 'presentation');
        list.insertBefore(item, more);
    };

    /**
     * Put a tab's item at the top of More, as a menu item.
     *
     * @param {HTMLElement} item The tab's list item.
     */
    const intoMore = item => {
        const link = item.querySelector('a');
        link.setAttribute('role', 'menuitem');
        link.classList.replace('nav-link', 'dropdown-item');
        item.setAttribute('role', 'none');
        dropdown.prepend(item);
    };

    /**
     * Mark which tab is current: the tab itself, or More when the tab is under it.
     */
    const markCurrent = () => {
        let currentInMore = false;
        tabItems.forEach(item => {
            const link = item.querySelector('a');
            const current = link.classList.contains('active');
            const inMore = dropdown.contains(item);
            if (inMore) {
                link.removeAttribute('aria-selected');
                if (current) {
                    link.setAttribute('aria-current', 'true');
                } else {
                    link.removeAttribute('aria-current');
                }
                link.setAttribute('tabindex', '-1');
                currentInMore = currentInMore || current;
            } else {
                link.removeAttribute('aria-current');
                link.setAttribute('aria-selected', current ? 'true' : 'false');
                link.setAttribute('tabindex', current ? '0' : '-1');
            }
        });
        toggle.classList.toggle('active', currentInMore);
        toggle.setAttribute('tabindex', currentInMore ? '0' : '-1');
    };

    /**
     * Lay the tabs out for the window's width.
     */
    const layout = () => {
        tabItems.forEach(intoRow);
        if (WIDE.matches) {
            more.classList.add('d-none');
            list.setAttribute('aria-orientation', 'vertical');
        } else {
            list.removeAttribute('aria-orientation');
            more.classList.remove('d-none');
            // Move tabs from the end of the row under More until the row fits, keeping at least one in the row.
            const fits = () => list.scrollWidth <= list.clientWidth + 1;
            for (let i = tabItems.length - 1; i > 0 && !fits(); i--) {
                intoMore(tabItems[i]);
            }
            if (!dropdown.children.length) {
                more.classList.add('d-none');
            }
        }
        markCurrent();
    };

    // Arrow keys, Home and End move along the tabs in the row (or list) and More, opening each tab as it's reached.
    // Bootstrap's own tab keys would also go to the tabs under More, which are hidden, so this runs first (capture)
    // and stops them. Up and Down on More are left to Bootstrap's dropdown, which opens it.
    list.addEventListener('keydown', e => {
        const keys = ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Home', 'End'];
        if (!keys.includes(e.key) || e.target.getAttribute('role') !== 'tab') {
            return;
        }
        if (e.target === toggle && (e.key === 'ArrowUp' || e.key === 'ArrowDown')) {
            return;
        }
        const tabs = Array.from(list.querySelectorAll(':scope > li > [role="tab"]')).filter(tab => tab.offsetParent);
        const index = tabs.indexOf(e.target);
        const last = tabs.length - 1;
        const next = {
            ArrowLeft: index - 1, ArrowUp: index - 1, ArrowRight: index + 1, ArrowDown: index + 1, Home: 0, End: last,
        }[e.key];
        const target = tabs[next < 0 ? last : (next > last ? 0 : next)];
        e.preventDefault();
        e.stopPropagation();
        if (target !== toggle) {
            Tab.getOrCreateInstance(target).show();
        }
        target.focus();
    }, true);

    // Choosing a tab under More closes it: focus goes back to More, which now shows as the current tab.
    dropdown.addEventListener('click', e => {
        if (e.target.closest('[data-bs-toggle="tab"]')) {
            window.setTimeout(() => toggle.focus(), 0);
        }
    });

    let frame = null;
    window.addEventListener('resize', () => {
        if (frame === null) {
            frame = window.requestAnimationFrame(() => {
                frame = null;
                layout();
            });
        }
    });
    // Bootstrap only finishes showing a tab (aria-selected, shown.bs.tab) when it's a tab, not a menu item under More,
    // so this follows show.bs.tab, which always fires, once Bootstrap has switched the tabs over. For a menu item it
    // also sends the shown.bs.tab Bootstrap leaves out, through jQuery as Bootstrap does, which is what Boost's
    // pending.js waits for (and Behat with it).
    list.addEventListener('show.bs.tab', e => {
        window.setTimeout(() => {
            markCurrent();
            if (e.target.getAttribute('role') !== 'tab') {
                $(e.target).trigger('shown.bs.tab');
            }
        }, 0);
    });
    layout();
    list.classList.add('observed');
};

/**
 * Show the tab that was open before the page reloaded (as after Save changes), and remember the tab that's opened.
 *
 * @param {HTMLElement} list The tab list.
 */
const restoreSavedTab = list => {
    const section = new URLSearchParams(window.location.search).get('section') || 'default';
    const storageKey = 'snap_admin_activetab_' + section;
    const savedTab = sessionStorage.getItem(storageKey);
    if (savedTab) {
        const link = list.querySelector('[data-bs-toggle="tab"][href="#' + CSS.escape(savedTab) + '"]');
        if (link && !link.classList.contains('active')) {
            Tab.getOrCreateInstance(link).show();
        }
    }
    list.addEventListener('show.bs.tab', e => {
        sessionStorage.setItem(storageKey, e.target.getAttribute('href').replace('#', ''));
    });
};
