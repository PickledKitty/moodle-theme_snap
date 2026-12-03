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
 * The safe zone in a crop box (theme_snap/cover_image, theme_snap/card_image): a dashed box round the part of the crop
 * that shows at every screen size. The crop fills a box whose shape changes with the screen's width (the header band,
 * a course card), cut evenly at the sides where that box is narrower than the crop, and at the bottom where it's wider:
 * those boxes keep the top of their image (background-position: center top), where its text usually is.
 *
 * @module     theme_snap/crop_safe_zone
 * @copyright  2026 PickledKitty
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

/**
 * Shapes (width / height) of the boxes crops fill, narrowest and widest, measured from 320px to 1920px wide.
 */
export const SHAPES = {
    // The course and category pages' header band: 80px tall on phones, 120px from 768px.
    cover: {min: 3.5, max: 15.6},
    // The site home's header: always 3:1 (_core.scss), the same as its crop, so all of it shows.
    site: {min: 3, max: 3},
    // Moodle's course cards (My courses, the Dashboard): 2.1 at 320px and 992px wide, 4.5 at 1920px (126px tall, in
    // three columns, so wider still on larger screens).
    card: {min: 2.1, max: 4.5},
};

/**
 * Add (or update) the safe zone in a cropper's crop box.
 *
 * @param {HTMLElement} image The image the cropper crops
 * @param {number} ratio The crop's shape (width / height)
 * @param {{min: number, max: number}} shape The narrowest and widest shapes of the box the crop fills
 */
export const addSafeZone = (image, ratio, shape) => {
    const container = image.parentElement?.querySelector('.cropper-container');
    const cropBox = container?.querySelector('.cropper-crop-box');
    if (!cropBox) {
        return;
    }
    let zone = cropBox.querySelector('.snap-crop-safe-zone');
    if (!zone) {
        zone = document.createElement('div');
        zone.className = 'snap-crop-safe-zone';
        zone.setAttribute('aria-hidden', 'true');
        cropBox.appendChild(zone);
    }
    const width = Math.min(1, shape.min / ratio) * 100;
    const height = Math.min(1, ratio / shape.max) * 100;
    zone.style.width = `${width}%`;
    zone.style.height = `${height}%`;
    zone.style.left = `${(100 - width) / 2}%`;
    zone.style.top = '0';
};
