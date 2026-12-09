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
 * Backup and import settings: each activity's icon in its purpose colour, as in the Activities block.
 *
 * The settings list marks an activity only with its icon's image address, so the activity type is read from
 * that (not from the icon's text, which changes with the language) and the label gets an activity-{purpose}
 * class. The colour itself is in SCSS (_blocks.scss).
 *
 * @module     theme_snap/import_icons
 * @copyright  Copyright (c) 2026 Open LMS (https://www.openlms.net)
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

/**
 * The activity type an icon's address is for: .../image.php/{theme}/{modname}/{rev}/monologo, or with
 * slash arguments off, ...?component={modname}...&image=monologo.
 *
 * @param {string} src
 * @returns {string|null}
 */
export const modnameFromSrc = (src) => {
    const slash = src.match(/\/image\.php\/[^/]+\/([^/]+)\/[^/]+\/monologo\b/);
    if (slash) {
        return slash[1];
    }
    const url = new URL(src, window.location.href);
    return url.searchParams.get('image') === 'monologo' ? url.searchParams.get('component') : null;
};

/**
 * @param {Object} purposes map of modname -> purpose (theme_snap\local::get_mod_purposes)
 */
export const init = (purposes = {}) => {
    document.querySelectorAll('#region-main .grouped_settings.activity_level label > img.icon').forEach((icon) => {
        const purpose = purposes[modnameFromSrc(icon.getAttribute('src') || '')];
        if (purpose) {
            icon.parentElement.classList.add(`activity-${purpose}`);
        }
    });
};
