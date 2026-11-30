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
 * How sections show in the course index (theme_snap\toc_sections): folded into the section above, and a line above.
 *
 * A folded section shows indented under the nearest section above it that isn't folded, and opens and closes with
 * it, and screen readers hear the folded sections one level in (aria-owns). That section's own activities go under an
 * "In this section (14)" row of their own, closed to start with, so its folded sections show straight under it.
 * The sections stay where they are in the list's markup, which core's
 * reordering and dragging expect; only the course index changes, not the course page.
 *
 * Editors change them with arrows on each section's row in the course index (pointer and touch), or with the items in
 * the section's menu on the course page (keyboard and screen readers); either way the change is announced.
 *
 * @module     theme_snap/toc_sections
 * @copyright  2026 PickledKitty
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

import {call as fetchMany} from 'core/ajax';
import {getString} from 'core/str';
import Config from 'core/config';
import Notification from 'core/notification';
import Pending from 'core/pending';
import {Collapse, Dropdown} from 'bootstrap';

/** Dispatched on the document when a section's settings change, so the course index applies them again. */
export const EVENT = 'theme_snap/toc_sections:changed';

const SETTINGS = {
    folded: {on: 'snapTocUnfold', off: 'snapTocFold', done: ['tocfolded', 'tocunfolded'], titles: ['tocfold', 'tocunfold']},
    divider: {on: 'snapTocUndivider', off: 'snapTocDivider', done: ['tocdividered', 'tocundividered'],
        titles: ['tocdivider', 'tocundivider']},
};

/**
 * The course's settings, by section id.
 *
 * @returns {Object}
 */
const settings = () => {
    Config.snapTocSections = Config.snapTocSections || {};
    return Config.snapTocSections;
};

/**
 * Whether this user changes them: someone who can edit the course, in edit mode.
 *
 * @returns {boolean}
 */
const canEdit = () => !!Config.snapTocCanEdit && document.body.classList.contains('editing');

/**
 * A section's name in the course index.
 *
 * @param {string} sectionid
 * @returns {string}
 */
const sectionName = sectionid => {
    const title = document.querySelector(`#course-index-section-${sectionid} [data-for="section_title"]`);
    return title ? title.textContent.trim() : '';
};

/**
 * Its own collapsible part (activities), as a direct child.
 *
 * @param {HTMLElement} section
 * @returns {HTMLElement|null}
 */
const collapsibleOf = section => section.querySelector(':scope > [data-for="section_collapse"]');

/**
 * Add the edit arrows to a section's row, once.
 *
 * They're for pointer and touch: hidden from screen readers and out of the Tab order, since rows in the course index
 * are reached with the arrow keys, and the section's menu on the course page has the same two items.
 *
 * @param {HTMLElement} section
 * @param {boolean} first The course's first section, which has nothing above it to fold into.
 * @param {Object} strings
 */
const addControls = (section, first, strings) => {
    const row = section.querySelector(':scope > [data-for="section_item"]');
    if (!row) {
        return;
    }
    let controls = row.querySelector(':scope > .snap-toc-controls');
    if (first || section.classList.contains('delegated-section')) {
        controls?.remove();
        return;
    }
    if (!controls) {
        controls = document.createElement('span');
        controls.className = 'snap-toc-controls';
        controls.setAttribute('aria-hidden', 'true');
        controls.innerHTML =
            '<button type="button" class="btn btn-icon snap-toc-control" data-snap-toc="folded" tabindex="-1" draggable="false">' +
                '<i class="icon fa fa-arrow-right snap-toc-fold-icon"></i>' +
                '<i class="icon fa fa-arrow-left snap-toc-unfold-icon"></i>' +
            '</button>' +
            '<button type="button" class="btn btn-icon snap-toc-control" data-snap-toc="divider" tabindex="-1" draggable="false">' +
                '<i class="icon fa fa-minus"></i>' +
            '</button>';
        row.append(controls);
    }
    const values = settings()[section.dataset.id] || {};
    controls.querySelectorAll('[data-snap-toc]').forEach(button => {
        const setting = button.dataset.snapToc;
        const on = !!values[setting];
        button.classList.toggle('active', on);
        button.title = strings[SETTINGS[setting].titles[on ? 1 : 0]];
    });
};

/**
 * The "In this section" row's own keys. The tree's key handler runs once for each tree item the key press is inside, and
 * this row is inside its section's: Right would open it and then, seeing it open, move into it; Left would close it
 * and then move to the section. So these keys are handled here, once, as the tree would: Right opens it, or if it's
 * open moves to its first activity; Left closes it, or if it's closed moves to its section; Enter and Space open or
 * close it. Up, Down, Home and End stay with the tree.
 *
 * @param {KeyboardEvent} e
 */
const activitiesKeys = e => {
    if (e.target !== e.currentTarget || e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) {
        return;
    }
    const row = e.currentTarget;
    const list = row.nextElementSibling;
    const open = list.classList.contains('show');
    const rtl = document.dir === 'rtl';
    const key = e.key === 'ArrowRight' ? (rtl ? 'close' : 'open') : e.key === 'ArrowLeft' ? (rtl ? 'open' : 'close')
        : (e.key === 'Enter' || e.key === ' ') ? 'toggle' : null;
    if (!key) {
        return;
    }
    e.preventDefault();
    e.stopPropagation();
    const collapse = Collapse.getOrCreateInstance(list, {toggle: false});
    if (key === 'toggle') {
        collapse.toggle();
    } else if (key === 'open') {
        if (open) {
            list.querySelector('[role="treeitem"]')?.focus();
        } else {
            collapse.show();
        }
    } else if (open) {
        collapse.hide();
    } else {
        row.closest('.courseindex-section')?.focus();
    }
};

/**
 * Give a section with folded sections an "In this section (14)" row for its own activities, which opens and closes them on
 * its own (the list itself is made collapsible, where it is). The tree's keyboard handling works it like a section:
 * its chevron is a Bootstrap collapse toggler. Clicks are handled in init(), since core's section toggling would take
 * a click on that chevron for the section's own. Without folded sections, or activities, the row goes again.
 *
 * @param {HTMLElement} section
 * @param {boolean} wanted
 * @param {string} label The row's text, with {n} for the number of activities.
 */
const activitiesRow = (section, wanted, label) => {
    const collapsible = collapsibleOf(section);
    const list = collapsible?.querySelector(':scope > [data-for="cmlist"]');
    let row = collapsible?.querySelector(':scope > .snap-toc-activities');
    const count = list ? list.querySelectorAll(':scope > [data-for="cm"]').length : 0;
    if (!list || !wanted || !count || !label) {
        if (row) {
            row.remove();
            list.classList.remove('collapse', 'show', 'collapsing', 'snap-toc-activities-list');
            list.style.height = '';
        }
        return;
    }
    if (!row) {
        list.id = `snap-toc-activities-${section.dataset.id}`;
        list.classList.add('collapse', 'snap-toc-activities-list');
        row = document.createElement('div');
        row.className = 'courseindex-item d-flex snap-toc-activities';
        row.setAttribute('role', 'treeitem');
        row.setAttribute('aria-owns', list.id);
        row.setAttribute('aria-expanded', 'false');
        // The section's own chevron, pointed at the list.
        const chevron = section.querySelector(':scope > [data-for="section_item"] .courseindex-chevron').cloneNode(true);
        chevron.classList.add('collapsed');
        chevron.setAttribute('href', `#${list.id}`);
        chevron.setAttribute('aria-controls', list.id);
        chevron.setAttribute('aria-expanded', 'false');
        // Its keys and clicks are its own (activitiesKeys, init()), so the name is just text.
        const name = document.createElement('span');
        name.className = 'courseindex-link';
        row.append(chevron, name);
        row.addEventListener('keydown', activitiesKeys);
        collapsible.insertBefore(row, list);
    }
    row.querySelector('.courseindex-link').textContent = label.replace('{n}', count);
};

/**
 * Apply the settings to the course index: fold, lines above, and (editing) the arrows.
 *
 * @param {HTMLElement} root The course index (#course-index).
 * @param {Object} [strings] The "In this section" row's text, and the arrows' titles (getStrings()).
 */
export const apply = (root, strings) => {
    const values = settings();
    const sections = [...root.querySelectorAll(':scope > .courseindex-section')];
    let parent = null;
    const children = new Map();
    sections.forEach(section => {
        const value = values[section.dataset.id] || {};
        section.classList.toggle('snap-toc-divider', !!value.divider);
        const folded = !!value.folded && !!parent;
        section.classList.toggle('snap-toc-folded', folded);
        if (folded) {
            children.get(parent).push(section);
        } else {
            section.hidden = false;
            parent = section;
            children.set(section, []);
        }
    });
    children.forEach((kids, section) => {
        section.classList.toggle('snap-toc-hasfolded', kids.length > 0);
        activitiesRow(section, kids.length > 0, strings?.tocactivities);
        const collapsible = collapsibleOf(section);
        if (collapsible && section.getAttribute('role') === 'treeitem') {
            // Its own activities, then its folded sections: one level in for screen readers.
            section.setAttribute('aria-owns', [collapsible.id, ...kids.map(kid => kid.id)].join(' '));
        }
        const open = !collapsible || collapsible.classList.contains('show') || collapsible.classList.contains('collapsing');
        kids.forEach(kid => {
            kid.hidden = !open;
        });
    });
    if (strings && canEdit()) {
        sections.forEach((section, index) => addControls(section, index === 0, strings));
    }
};

/**
 * The folded sections of the section whose collapsible part this is.
 *
 * @param {HTMLElement} collapsible
 * @returns {HTMLElement[]}
 */
const foldedUnder = collapsible => {
    const section = collapsible.parentElement;
    if (!section?.classList.contains('snap-toc-hasfolded')) {
        return [];
    }
    const kids = [];
    let next = section.nextElementSibling;
    while (next && next.classList.contains('snap-toc-folded')) {
        kids.push(next);
        next = next.nextElementSibling;
    }
    return kids;
};

/**
 * Show and hide folded sections with the section above them, and open that section if the page is in one of them.
 *
 * @param {HTMLElement} root
 * @param {Function} changed Called once they show or hide (to refresh the tree's keyboard order).
 */
export const watch = (root, changed) => {
    if (root.dataset.snapTocWatched) {
        return;
    }
    root.dataset.snapTocWatched = '1';
    const toggle = (e, show) => {
        const kids = foldedUnder(e.target);
        if (kids.length) {
            kids.forEach(kid => {
                kid.hidden = !show;
            });
            changed();
        }
    };
    root.addEventListener('show.bs.collapse', e => toggle(e, true));
    root.addEventListener('hide.bs.collapse', e => toggle(e, false));
    // Left on a closed folded section goes to the section it's under, as on any other row in the tree; the tree itself
    // can't tell, since they aren't nested in the markup.
    root.addEventListener('keydown', e => {
        const section = e.target;
        const back = document.dir === 'rtl' ? 'ArrowRight' : 'ArrowLeft';
        if (e.key !== back || !section.classList?.contains('snap-toc-folded')
                || section.getAttribute('aria-expanded') !== 'false') {
            return;
        }
        let parent = section.previousElementSibling;
        while (parent && parent.classList.contains('snap-toc-folded')) {
            parent = parent.previousElementSibling;
        }
        if (parent) {
            e.preventDefault();
            parent.focus();
        }
    });
    // An "In this section" row's list: the row says whether it's open, and the tree's keyboard order changes.
    ['shown.bs.collapse', 'hidden.bs.collapse'].forEach(type => root.addEventListener(type, e => {
        if (e.target.classList.contains('snap-toc-activities-list')) {
            // The row and its chevron, which the tree reads to know whether Left closes it.
            const open = type === 'shown.bs.collapse';
            const row = e.target.previousElementSibling;
            row?.setAttribute('aria-expanded', open ? 'true' : 'false');
            const chevron = row?.querySelector('.courseindex-chevron');
            chevron?.setAttribute('aria-expanded', open ? 'true' : 'false');
            chevron?.classList.toggle('collapsed', !open);
            changed();
        }
    }));
};

/**
 * Open the section a hidden folded section is under, when the page (or the course page's section) is in it, and the
 * "In this section" row the page's activity is under.
 *
 * @param {HTMLElement} root
 * @param {Function} open Opens a section, given its element.
 */
export const revealCurrent = (root, open) => {
    root.querySelectorAll('.snap-toc-activities-list:not(.show)').forEach(list => {
        if (list.querySelector('.pageitem')) {
            Collapse.getOrCreateInstance(list, {toggle: false}).show();
        }
    });
    root.querySelectorAll(':scope > .snap-toc-folded[hidden]').forEach(kid => {
        if (kid.querySelector('.pageitem') || kid.classList.contains('snap-visible-section')) {
            let parent = kid.previousElementSibling;
            while (parent && parent.classList.contains('snap-toc-folded')) {
                parent = parent.previousElementSibling;
            }
            if (parent) {
                open(parent);
            }
        }
    });
};

/**
 * Say what changed, without moving focus.
 *
 * @param {string} message
 */
const announce = message => {
    let region = document.getElementById('snap-toc-sections-status');
    if (!region) {
        region = document.createElement('div');
        region.id = 'snap-toc-sections-status';
        region.className = 'visually-hidden';
        region.setAttribute('role', 'status');
        document.body.append(region);
    }
    region.textContent = message;
};

/**
 * Turn a setting on or off for a section, then update the menus and course index and say so.
 *
 * @param {string} sectionid
 * @param {string} setting folded or divider
 */
const toggle = async(sectionid, setting) => {
    const pending = new Pending('theme_snap/toc_sections:toggle');
    const value = !(settings()[sectionid] || {})[setting];
    try {
        const [result] = await Promise.all(fetchMany([{
            methodname: 'theme_snap_set_toc_section',
            args: {sectionid: parseInt(sectionid, 10), setting, value},
        }]));
        settings()[sectionid] = {folded: result.folded, divider: result.divider};
        Object.entries(SETTINGS).forEach(([name, info]) => {
            document.querySelectorAll(`a[data-id="${sectionid}"][data-action^="snapToc"]`).forEach(item => {
                if (item.dataset.action === info.on || item.dataset.action === info.off) {
                    item.dataset.action = result[name] ? info.on : info.off;
                }
            });
        });
        document.dispatchEvent(new CustomEvent(EVENT));
        announce(await getString(SETTINGS[setting].done[result[setting] ? 0 : 1], 'theme_snap', sectionName(sectionid)));
    } catch (error) {
        Notification.exception(error);
    } finally {
        pending.resolve();
    }
};

/**
 * Listen for the arrows and menu items. Once per page.
 */
export const init = () => {
    if (document.body.dataset.snapTocSections) {
        return;
    }
    document.body.dataset.snapTocSections = '1';
    // Core's section menu handler (core_course/actions) sends any of its items' actions to the server, on click and
    // on Enter's keypress; these aren't for it, so they stop here, and close their menu themselves.
    document.addEventListener('keypress', e => {
        if (e.target.closest?.('a[data-action^="snapToc"]')) {
            e.stopPropagation();
        }
    }, true);
    document.addEventListener('click', e => {
        // Expand all and Collapse all (theme_boost/courseindexdrawercontrols) open and close the "In this section" rows as
        // well as the sections. Read before its own handler: it's collapsed when the click expands everything.
        const all = e.target.closest('[data-action="toggleallcourseindexsections"]');
        if (all) {
            const expand = all.classList.contains('collapsed');
            document.querySelectorAll('#course-index .snap-toc-activities-list').forEach(list => {
                Collapse.getOrCreateInstance(list, {toggle: false})[expand ? 'show' : 'hide']();
            });
            return;
        }
        const item = e.target.closest('a[data-action^="snapToc"]');
        if (item) {
            e.preventDefault();
            e.stopPropagation();
            const setting = Object.keys(SETTINGS).find(name =>
                [SETTINGS[name].on, SETTINGS[name].off].includes(item.dataset.action));
            if (setting) {
                // Close the menu, with focus back on its button.
                const menuButton = item.closest('.dropdown')?.querySelector('[data-bs-toggle="dropdown"]');
                if (menuButton) {
                    Dropdown.getOrCreateInstance(menuButton).hide();
                    menuButton.focus();
                }
                toggle(item.dataset.id, setting);
            }
            return;
        }
        const activities = e.target.closest('.snap-toc-activities');
        if (activities) {
            e.preventDefault();
            e.stopPropagation();
            activities.focus();
            Collapse.getOrCreateInstance(activities.nextElementSibling, {toggle: false}).toggle();
            return;
        }
        const button = e.target.closest('.snap-toc-control');
        if (button) {
            e.preventDefault();
            e.stopPropagation();
            toggle(button.closest('.courseindex-section').dataset.id, button.dataset.snapToc);
        }
    }, true);
};

/**
 * The "In this section" row's text (with {n} for the number), and the arrows' titles.
 *
 * @returns {Promise<Object>}
 */
export const getStrings = async() => {
    const keys = ['tocfold', 'tocunfold', 'tocdivider', 'tocundivider'];
    const values = await Promise.all(keys.map(key => getString(key, 'theme_snap')));
    const strings = Object.fromEntries(keys.map((key, i) => [key, values[i]]));
    strings.tocactivities = await getString('tocactivities', 'theme_snap', '{n}');
    return strings;
};
