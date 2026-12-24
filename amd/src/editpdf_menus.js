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
 * PDF annotation: the editor's drop-down menus work with the keyboard (WCAG 2.1.1, 4.1.2).
 *
 * Moodle's comment menu (Add to quicklist, Delete comment and the quick list) is a role="menu" list whose links
 * can't take focus, with no menuitem roles: keyboard users can open it but not reach anything in it, and every
 * quick list delete button is called "Delete comment", like the item that deletes the comment itself. Here, when
 * any of the editor's menus opens (the comment menu, or the colour and stamp pickers) focus goes to its first
 * item, the arrow keys, Home and End move between its items, and Escape closes it and puts focus back on the
 * button that opened it. Moodle's own key handlers still do what each item does on Enter or Space.
 *
 * @module     theme_snap/editpdf_menus
 * @copyright  2026 PickledKitty
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

import {getString} from 'core/str';

const MENU = '.assignfeedback_editpdf_dropdown';

/**
 * Whether a menu's classes say it's hidden: Moodle's widgets add yui3-<widget name>-hidden.
 *
 * @param {string} classes the menu's class attribute
 * @returns {boolean}
 */
const hidden = classes => /(^|\s)yui3-\S+-hidden(\s|$)/.test(classes || '');

/** The button each open menu was opened from. */
const openers = new WeakMap();

/** The last element focused outside the menus: the button a menu opens from. */
let lastFocus = null;

/** Menus just opened, whose first item takes focus when Moodle focuses the menu itself. */
const justOpened = new WeakSet();

/**
 * The menu's items that can be seen, in order.
 *
 * @param {HTMLElement} menu the menu's dialogue
 * @returns {HTMLElement[]}
 */
const items = menu => [...menu.querySelectorAll('ul.assignfeedback_editpdf_menu [role="menuitem"]')]
    .filter(item => item.offsetParent);

/**
 * Roles and names for the comment menu's items (the pickers already have them).
 *
 * @param {HTMLElement} menu the menu's dialogue
 */
const fixItems = async menu => {
    const list = menu.querySelector('ul.assignfeedback_editpdf_menu');
    if (!list) {
        return;
    }
    for (const li of list.children) {
        if (!li.hasAttribute('role')) {
            li.setAttribute('role', 'none');
        }
        li.querySelectorAll('a').forEach(link => {
            link.setAttribute('role', 'menuitem');
            link.setAttribute('tabindex', '-1');
        });
    }
    for (const remove of list.querySelectorAll('a.delete_quicklist_comment:not([aria-label])')) {
        const comment = remove.parentElement.querySelector('a:not(.delete_quicklist_comment)');
        const label = await getString('editpdfremovequick', 'theme_snap', comment ? comment.textContent.trim() : '');
        remove.setAttribute('aria-label', label);
        remove.querySelector('img')?.setAttribute('alt', '');
    }
};

/**
 * A menu has opened: its items get their roles, and the first takes focus.
 *
 * @param {HTMLElement} menu the menu's dialogue
 */
const opened = async menu => {
    openers.set(menu, lastFocus);
    justOpened.add(menu);
    await fixItems(menu);
    items(menu).forEach(item => item.setAttribute('tabindex', '-1'));
    // Moodle focuses the menu (or its hidden heading) as it opens, after it has loaded its focus lock, so this may
    // come first: until a key is pressed, or for a second, the focusin listener moves focus on to the first item.
    setTimeout(() => focusFirst(menu));
    setTimeout(() => justOpened.delete(menu), 1000);
};

/**
 * Focus to a just opened menu's first item.
 *
 * @param {HTMLElement} menu the menu's dialogue
 */
const focusFirst = menu => {
    items(menu)[0]?.focus();
};

/**
 * A menu has closed: focus goes back to its button if it was in the menu (or nowhere).
 *
 * @param {HTMLElement} menu the menu's dialogue
 */
const closed = menu => {
    const opener = openers.get(menu);
    openers.delete(menu);
    const active = document.activeElement;
    if (opener?.isConnected && (!active || active === document.body || menu.contains(active))) {
        opener.focus();
    }
};

/**
 * Closes a menu through Moodle's own widget, as a click outside it does.
 *
 * @param {HTMLElement} menu the menu's dialogue
 */
const close = menu => {
    const widget = window.Y?.Widget?.getByNode(menu);
    if (widget) {
        widget.hide();
    }
};

export const init = () => {
    document.addEventListener('focusin', e => {
        const menu = e.target.closest(MENU);
        if (!menu) {
            lastFocus = e.target;
        } else if (justOpened.has(menu) && e.target.getAttribute('role') !== 'menuitem') {
            focusFirst(menu);
        }
    });

    // Moodle shows and hides a menu by toggling a class on its dialogue, and adds the comment menu's quick list
    // items as it opens.
    new MutationObserver(records => {
        for (const record of records) {
            const target = record.target;
            if (record.type === 'childList') {
                const menu = target.matches?.('ul.assignfeedback_editpdf_menu') && target.closest(MENU);
                if (menu) {
                    fixItems(menu);
                }
                continue;
            }
            if (!target.matches?.(MENU)) {
                continue;
            }
            const wasHidden = hidden(record.oldValue);
            const isHidden = hidden(target.className);
            if (wasHidden && !isHidden) {
                opened(target);
            } else if (!wasHidden && isHidden) {
                closed(target);
            }
        }
    }).observe(document.body,
        {attributes: true, attributeFilter: ['class'], attributeOldValue: true, childList: true, subtree: true});

    document.addEventListener('keydown', e => {
        const menu = e.target.closest?.(MENU);
        if (!menu || hidden(menu.className)) {
            return;
        }
        justOpened.delete(menu);
        if (e.key === 'Escape') {
            e.preventDefault();
            close(menu);
            return;
        }
        const all = items(menu);
        const index = all.indexOf(document.activeElement);
        let next = null;
        if (e.key === 'ArrowDown') {
            next = all[(index + 1) % all.length];
        } else if (e.key === 'ArrowUp') {
            next = all[(index - 1 + all.length) % all.length];
        } else if (e.key === 'Home') {
            next = all[0];
        } else if (e.key === 'End') {
            next = all[all.length - 1];
        }
        if (next) {
            e.preventDefault();
            next.focus();
        }
    });
};
