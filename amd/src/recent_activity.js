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
 * Recent activity page (course/recent.php): each activity says how many updates it has, with its updates in a list
 * under it, and the Since date says where it starts.
 *
 * Sorted by course, Moodle's page lists every activity, each as a list item with its icon, followed by one list item
 * per update, with nothing to tell the two apart or show which updates belong to which activity. The page is
 * printed straight from course/recent.php, so there is no template or renderer to change.
 *
 * @module     theme_snap/recent_activity
 * @copyright  Copyright (c) 2026 Open LMS (https://www.openlms.net)
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

import {getStrings} from 'core/str';
import Log from 'core/log';
import {modnameFromSrc} from 'theme_snap/import_icons';

/**
 * Is this list item an activity's row (its icon, its type and a link), not one of its updates?
 *
 * @param {HTMLElement} item
 * @returns {boolean}
 */
const isActivityRow = (item) => {
    const first = item.firstElementChild;
    return !!first && first.matches('img.icon.smallicon') && !!item.querySelector(':scope > a');
};

/**
 * Mark an icon's parent with its activity's purpose, for its colour (_blocks.scss), or as one with its own colours.
 *
 * @param {HTMLElement} icon
 * @param {Object} purposes
 */
const markPurpose = (icon, purposes) => {
    const purpose = purposes[modnameFromSrc(icon.getAttribute('src') || '')];
    if (purpose && purpose !== 'other') {
        icon.parentElement.classList.add(`activity-${purpose}`);
    } else {
        // Its own colours, or Moodle's black: lightened in dark mode.
        icon.parentElement.classList.add('snap-recent-ownicon');
    }
};

/**
 * @param {Object} purposes map of modname -> purpose (theme_snap\local::get_mod_purposes)
 */
export const init = async(purposes = {}) => {
    const main = document.querySelector('#page-course-recent [role="main"]');
    if (!main) {
        return;
    }

    let strings;
    try {
        strings = await getStrings([
            {key: 'recentnoupdates', component: 'theme_snap'},
            {key: 'recentoneupdate', component: 'theme_snap'},
            {key: 'recentupdates', component: 'theme_snap'},
            {key: 'recentsincehelp', component: 'theme_snap'},
        ]);
    } catch (error) {
        Log.error(error);
        return;
    }
    const [noUpdates, oneUpdate, manyUpdates, sinceHelp] = strings;

    main.querySelectorAll('.generalbox > ul.list-unstyled').forEach((list) => {
        list.classList.add('snap-recent-list');
        let updates = null;
        let count = 0;
        const finish = (row) => {
            if (!row) {
                return;
            }
            const label = document.createElement('span');
            label.className = 'snap-recent-count';
            if (count) {
                label.classList.add('snap-recent-count-updates');
                label.textContent = count === 1 ? oneUpdate : manyUpdates.replace('{$a}', count);
                row.append(' ', label, updates);
            } else {
                label.textContent = noUpdates;
                row.append(' ', label);
            }
        };

        let row = null;
        [...list.children].forEach((item) => {
            if (isActivityRow(item)) {
                finish(row);
                row = item;
                count = 0;
                updates = document.createElement('ul');
                updates.className = 'snap-recent-updates list-unstyled';
                item.classList.add('snap-recent-row');
                const icon = item.firstElementChild;
                markPurpose(icon, purposes);
                // The activity's type is written beside its icon, so the icon needn't say it again.
                icon.alt = '';
                icon.removeAttribute('title');
                // The type in its own element, to be styled apart from the activity's name.
                const type = icon.nextSibling;
                if (type && type.nodeType === Node.TEXT_NODE && type.textContent.trim()) {
                    const span = document.createElement('span');
                    span.className = 'snap-recent-type';
                    span.textContent = type.textContent.trim();
                    type.replaceWith(' ', span, ' ');
                }
            } else if (row) {
                item.classList.add('snap-recent-update');
                updates.append(item);
                count++;
            }
        });
        finish(row);
    });

    // Sorted by date: only updates, each with its activity's icon, straight in the box with no list round them.
    main.querySelectorAll('.generalbox').forEach((box) => {
        const items = box.querySelectorAll(':scope > li');
        if (!items.length) {
            return;
        }
        const list = document.createElement('ul');
        list.className = 'snap-recent-updates snap-recent-bydate list-unstyled';
        items[0].before(list);
        items.forEach((item) => {
            item.classList.add('snap-recent-update');
            list.append(item);
        });
    });
    main.querySelectorAll('.snap-recent-update .title > img.icon').forEach((icon) => markPurpose(icon, purposes));

    // Since: where the date starts unless it's changed.
    const date = document.querySelector('#page-course-recent #id_date');
    if (date && !document.getElementById('snap-recent-since-help')) {
        const help = document.createElement('div');
        help.id = 'snap-recent-since-help';
        help.className = 'form-text snap-recent-since-help';
        help.textContent = sinceHelp;
        date.after(help);
        date.setAttribute('aria-describedby', help.id);
    }
};
