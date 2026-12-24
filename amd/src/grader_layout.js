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
 * The assignment grader: its submission and grade panels sit between the top and bottom bars, whatever their height.
 *
 * Moodle places the panels at fixed distances from the top and bottom of the window, as if the bars were always the
 * same height. Snap lets the bars grow when their contents wrap (long names, narrow windows, larger text), so this
 * measures them and keeps --snap-grader-top and --snap-grader-bottom on the page up to date; the panels use those.
 *
 * @module     theme_snap/grader_layout
 * @copyright  2026 PickledKitty
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

/**
 * Starts measuring the bars.
 */
export const init = () => {
    const root = document.documentElement;
    const bars = {
        '--snap-grader-top': document.querySelector('[data-region="grading-navigation-panel"]'),
        '--snap-grader-bottom': document.querySelector('[data-region="grade-actions-panel"]'),
    };
    const measure = () => {
        Object.entries(bars).forEach(([name, bar]) => {
            if (bar) {
                root.style.setProperty(name, bar.getBoundingClientRect().height + 'px');
            }
        });
    };
    measure();
    if (window.ResizeObserver) {
        const observer = new ResizeObserver(measure);
        Object.values(bars).filter(Boolean).forEach((bar) => observer.observe(bar));
    }
};
