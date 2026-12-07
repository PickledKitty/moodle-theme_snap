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
 * Forum summary report: Escape in a filter panel (Dates, Groups) puts focus back on the filter's button.
 *
 * Moodle closes the panel on Escape but leaves focus where it was, inside the hidden panel, so keyboard users
 * lose their place (WCAG 2.4.3). Moodle closes it on keyup, so the focus moves after that.
 *
 * @module     theme_snap/forum_summary_filters
 * @copyright  2026 PickledKitty
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

/** Each filter panel and the button that opens it. */
const FILTERS = [
    ['#filter-dates-popover', '#filter-dates-button'],
    ['#filter-groups-popover', '#filter-groups-button'],
];

export const init = () => {
    let button = null;

    document.addEventListener('keydown', e => {
        if (e.key !== 'Escape') {
            return;
        }
        const filter = FILTERS.find(([panel]) => document.activeElement?.closest(panel));
        button = filter ? document.querySelector(filter[1]) : null;
    });

    document.addEventListener('keyup', e => {
        if (e.key !== 'Escape' || !button) {
            return;
        }
        const opener = button;
        button = null;
        // After Moodle's own keyup handler has closed the panel.
        setTimeout(() => {
            if (opener.getAttribute('aria-expanded') === 'false') {
                opener.focus();
            }
        });
    });
};
