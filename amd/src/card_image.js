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
 * Change card image, beside Change cover image on a course page: the image the course's cards show (My courses, the
 * Dashboard, the front page, course search), cropped to their shape. It's Moodle's own Course image, so the course
 * settings can set it too. Without one the cards show the cover image (theme_snap_card_image).
 *
 * The crop box moves with the arrow keys as well as the mouse. It starts at the top of the image, the part cards keep.
 *
 * @module     theme_snap/card_image
 * @copyright  2026 PickledKitty
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

import Ajax from 'core/ajax';
import ModalEvents from 'core/modal_events';
import ModalSaveCancel from 'core/modal_save_cancel';
import Notification from 'core/notification';
import Pending from 'core/pending';
import Templates from 'core/templates';
import {add as addToast} from 'core/toast';
import {getString} from 'core/str';
import Cropper from 'theme_snap/cropper';
import {addSafeZone, SHAPES} from 'theme_snap/crop_safe_zone';

// The card's shape: Moodle's cards are 2.1 to 4.5 times as wide as tall, depending on the screen's width. 2.5 loses
// little at the sides on the narrowest, and they keep the top of the image, so the widest lose only the bottom
// (theme_snap/crop_safe_zone). And the largest card image saved (three times a desktop card, for
// sharp screens).
const RATIO = 2.5;
const MAXWIDTH = 1200;

/**
 * Save or remove the card image.
 *
 * @param {number} courseid
 * @param {string} imagedata A data: URL, or empty to remove it
 * @returns {Promise}
 */
const save = (courseid, imagedata) => Ajax.call([{
    methodname: 'theme_snap_card_image',
    args: {courseid, imagedata, deleteimage: !imagedata},
}])[0];

/**
 * Open the dialog.
 *
 * @param {HTMLButtonElement} button
 */
const openDialog = async button => {
    const pending = new Pending('theme_snap/card_image:open');
    const body = await Templates.render('theme_snap/card_image_dialog', {
        imageurl: button.dataset.imageurl,
        coverurl: button.dataset.coverurl,
        maxbytes: button.dataset.maxbytes,
    });
    const modal = await ModalSaveCancel.create({
        title: await getString('changecardimage', 'theme_snap'),
        body,
        buttons: {save: await getString('save', 'core')},
        large: true,
        returnElement: button,
        removeOnClose: true,
        show: true,
    });
    const root = modal.getRoot()[0];
    const saveButton = root.querySelector('[data-action="save"]');
    const fileInput = root.querySelector('#snap-card-image-file');
    const error = root.querySelector('#snap-card-image-error');
    const cropArea = root.querySelector('.snap-card-image-crop');
    const cropBox = root.querySelector('.snap-card-image-cropbox');
    const source = root.querySelector('.snap-card-image-source');
    let cropper = null;
    let png = false;
    // Save does nothing until there's an image to crop.
    saveButton.disabled = true;

    const showError = message => {
        error.textContent = message;
        fileInput.classList.toggle('is-invalid', !!message);
        fileInput.toggleAttribute('aria-invalid', !!message);
    };

    // Crop an image: a file chosen, or the cover image.
    const crop = (url, isPng) => {
        png = isPng;
        cropArea.hidden = false;
        if (cropper) {
            cropper.replace(url);
        } else {
            source.src = url;
            cropper = new Cropper(source, {
                aspectRatio: RATIO,
                viewMode: 1,
                dragMode: 'none',
                zoomable: false,
                autoCropArea: 1,
                // Start at the top of the image, the part cards keep, and show the part every card shows.
                ready: () => {
                    cropper.setCropBoxData({top: cropper.getCanvasData().top});
                    addSafeZone(source, RATIO, SHAPES.card);
                },
            });
        }
        saveButton.disabled = false;
    };

    fileInput.addEventListener('change', async() => {
        const file = fileInput.files[0];
        if (!file) {
            return;
        }
        if (!/^image\/(jpeg|png|gif|webp)$/.test(file.type)) {
            showError(await getString('cardimagewrongtype', 'theme_snap'));
            return;
        }
        showError('');
        crop(URL.createObjectURL(file), file.type !== 'image/jpeg');
    });
    root.querySelector('[data-action="cropcover"]')?.addEventListener('click', () => {
        showError('');
        crop(button.dataset.coverurl, /\.(png|gif|webp)$/i.test(button.dataset.coverurl));
    });

    // The arrow keys move the crop box, 10px a press (1px with Shift).
    cropBox.addEventListener('keydown', e => {
        const moves = {ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1]};
        if (!cropper || !moves[e.key]) {
            return;
        }
        e.preventDefault();
        const step = e.shiftKey ? 1 : 10;
        const data = cropper.getCropBoxData();
        cropper.setCropBoxData({left: data.left + moves[e.key][0] * step, top: data.top + moves[e.key][1] * step});
    });

    // Remove the card image: the cards show the cover image again.
    root.querySelector('[data-action="usecover"]')?.addEventListener('click', () => {
        const removing = new Pending('theme_snap/card_image:remove');
        save(Number(button.dataset.courseid), '')
            .then(async() => {
                button.dataset.imageurl = '';
                modal.hide();
                addToast(await getString('cardimageremoved', 'theme_snap'));
                return removing.resolve();
            })
            .catch(e => {
                removing.resolve();
                Notification.exception(e);
            });
    });

    modal.getRoot().on(ModalEvents.save, e => {
        e.preventDefault();
        if (!cropper) {
            return;
        }
        const saving = new Pending('theme_snap/card_image:save');
        saveButton.disabled = true;
        const canvas = cropper.getCroppedCanvas({maxWidth: MAXWIDTH, maxHeight: MAXWIDTH / RATIO,
            fillColor: png ? 'transparent' : '#fff'});
        const data = png ? canvas.toDataURL('image/png') : canvas.toDataURL('image/jpeg', 0.9);
        save(Number(button.dataset.courseid), data)
            .then(async response => {
                button.dataset.imageurl = response.imageurl;
                modal.hide();
                addToast(await getString('cardimagesaved', 'theme_snap'));
                return saving.resolve();
            })
            .catch(e => {
                saveButton.disabled = false;
                saving.resolve();
                Notification.exception(e);
            });
    });
    // Closed by Save or Use the cover image too (not only Cancel): gone from the page, as removeOnClose does.
    modal.getRoot().on(ModalEvents.hidden, () => {
        cropper?.destroy();
        modal.destroy();
    });
    pending.resolve();
};

/**
 * Listen for Change card image.
 */
export const init = () => {
    const button = document.getElementById('snap-cardimage');
    if (!button || button.dataset.initialised) {
        return;
    }
    button.dataset.initialised = '1';
    button.addEventListener('click', () => openDialog(button));
};
