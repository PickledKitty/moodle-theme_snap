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
 * The course index's footer (theme_snap/course_toc_footer).
 *
 * Create new sections: a dialog asks how many, up to what the site's maximum number of sections allows, adds them at
 * the end of the course with Moodle's own section_add, and opens the first of them.
 *
 * Hide all sections, or Show all sections once they're all hidden: every section but the first (General), after
 * asking, with Moodle's own section_hide and section_show, then says so. Moodle's bulk editing can't do it in Snap,
 * which shows one section at a time. It follows the course's state, so it stays right whatever changes a section.
 *
 * @module     theme_snap/toc_footer
 * @copyright  2026 PickledKitty
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

import Config from 'core/config';
import ModalEvents from 'core/modal_events';
import ModalSaveCancel from 'core/modal_save_cancel';
import Notification from 'core/notification';
import Pending from 'core/pending';
import {BaseComponent} from 'core/reactive';
import {getCurrentCourseEditor} from 'core_courseformat/courseeditor';
import {getString, getStrings} from 'core/str';

const ID = 'snap-new-sections-number';

/**
 * The course's own sections (not Moodle's sub-sections), from the course editor's state.
 *
 * @param {Object} state
 * @returns {Object[]}
 */
const ownSections = state => [...state.section.values()].filter(section => !section.component);

/**
 * Add the sections one after another, then open the first new one on the course page.
 *
 * @param {number} count
 */
const addSections = async count => {
    const pending = new Pending('theme_snap/toc_footer:add');
    const editor = getCurrentCourseEditor();
    const before = new Set(ownSections(editor.state).map(section => section.id));
    for (let i = 0; i < count; i++) {
        // The editor shows any error itself.
        await editor.dispatch('addSection');
    }
    const added = ownSections(editor.state).filter(section => !before.has(section.id))
        .sort((a, b) => a.number - b.number);
    if (added.length) {
        window.location.href = `${Config.wwwroot}/course/view.php?id=${Config.courseId}&section=${added[0].number}`;
    }
    pending.resolve();
};

/**
 * Ask how many, and add them.
 *
 * @param {HTMLElement} button
 */
const openDialog = async button => {
    const max = parseInt(button.dataset.max, 10) || 0;
    const [title, label, create] = await getStrings([
        {key: 'createnewsections', component: 'theme_snap'},
        {key: 'createnewsections_number', component: 'theme_snap'},
        {key: 'create', component: 'core'},
    ]);
    if (max < 1) {
        const alert = await Notification.alert(title, await getString('createnewsections_full', 'theme_snap'));
        alert.setReturnElement(button);
        return;
    }
    const help = await getString('createnewsections_help', 'theme_snap', max);
    const error = await getString('createnewsections_error', 'theme_snap', max);
    const modal = await ModalSaveCancel.create({
        title,
        body: `<div class="mb-0">
            <label for="${ID}" class="form-label">${label}</label>
            <input type="number" class="form-control" id="${ID}" min="1" max="${max}" step="1" value="1"
                inputmode="numeric" required aria-describedby="${ID}-help ${ID}-error">
            <div id="${ID}-help" class="form-text">${help}</div>
            <div id="${ID}-error" class="invalid-feedback"></div>
        </div>`,
        buttons: {save: create},
        // Closed without creating: focus back on the button.
        returnElement: button,
        removeOnClose: true,
        show: true,
    });
    const root = modal.getRoot();
    const input = () => root[0].querySelector(`#${ID}`);
    root.on(ModalEvents.shown, () => input()?.select());
    // Enter in the box creates, as a form would.
    root[0].addEventListener('keydown', e => {
        if (e.key === 'Enter' && e.target.id === ID) {
            e.preventDefault();
            root[0].querySelector('[data-action="save"]').click();
        }
    });
    root.on(ModalEvents.save, e => {
        const field = input();
        const value = Number(field.value);
        if (!Number.isInteger(value) || value < 1 || value > max) {
            // Stay open, with the error said in text next to the box, and the box marked.
            e.preventDefault();
            field.classList.add('is-invalid');
            field.setAttribute('aria-invalid', 'true');
            root[0].querySelector(`#${ID}-error`).textContent = error;
            field.focus();
            return;
        }
        addSections(value);
    });
};

/**
 * Say what changed, without moving focus.
 *
 * @param {string} message
 */
const announce = message => {
    let region = document.getElementById('snap-toc-footer-status');
    if (!region) {
        region = document.createElement('div');
        region.id = 'snap-toc-footer-status';
        region.className = 'visually-hidden';
        region.setAttribute('role', 'status');
        document.body.append(region);
    }
    region.textContent = message;
};

/**
 * Hide all sections / Show all sections.
 */
class HideShowAll extends BaseComponent {

    /**
     * Constructor hook.
     */
    create() {
        this.name = 'theme_snap_toc_hideshowall';
    }

    /**
     * Start the component.
     *
     * @param {HTMLElement} element The button.
     * @returns {HideShowAll}
     */
    static init(element) {
        return new HideShowAll({element, reactive: getCurrentCourseEditor()});
    }

    /**
     * What to follow.
     *
     * @returns {Array}
     */
    getWatchers() {
        return [
            {watch: 'section.visible:updated', handler: this._refresh},
            {watch: 'section:created', handler: this._refresh},
            {watch: 'section:deleted', handler: this._refresh},
        ];
    }

    /**
     * The state's loaded: show the right one.
     *
     * @param {Object} state
     */
    stateReady(state) {
        this._refresh({state});
        this.addEventListener(this.element, 'click', this._toggle);
    }

    /**
     * Every section but the first, and not Moodle's own sub-sections.
     *
     * @param {Object} state
     * @returns {Object[]}
     */
    _sections(state) {
        return ownSections(state).filter(section => section.number > 0);
    }

    /**
     * Hide all while any is visible, else Show all; nothing without sections to change.
     *
     * @param {Object} param
     * @param {Object} param.state
     */
    _refresh({state}) {
        const sections = this._sections(state);
        this.element.hidden = !sections.length;
        this.element.dataset.mode = sections.some(section => section.visible) ? 'hide' : 'show';
    }

    /**
     * Ask, then hide or show them all, and say so.
     */
    async _toggle() {
        const state = this.reactive.state;
        const hide = this.element.dataset.mode === 'hide';
        const first = ownSections(state).find(section => section.number === 0);
        const name = first ? first.title : '';
        const [title, question, action, done] = await getStrings([
            {key: hide ? 'hideallsections' : 'showallsections', component: 'theme_snap'},
            {key: hide ? 'hideallsections_confirm' : 'showallsections_confirm', component: 'theme_snap', param: name},
            {key: hide ? 'hide' : 'show', component: 'core'},
            {key: hide ? 'allsectionshidden' : 'allsectionsshown', component: 'theme_snap', param: name},
        ]);
        // Hiding activities course completion needs: say what that does. Learners can't complete the course while they're
        // hidden; or, on a site whose course completion leaves out activities hidden for a while, they stop counting
        // then, which can complete learners for good.
        let body = `<p>${question}</p>`;
        const criteria = parseInt(this.element.dataset.criteria, 10) || 0;
        if (hide && criteria) {
            const delay = this.element.dataset.completiondelay;
            const key = (delay ? 'hideallsections_completiondelay' : 'hideallsections_completion') + (criteria === 1 ? '_one' : '');
            const warning = await getString(key, 'theme_snap', {count: criteria, delay});
            body += `<p class="alert alert-warning mb-0">${warning}</p>`;
        }
        try {
            // Focus comes back to the button as it closes.
            await Notification.saveCancelPromise(title, body, action, {triggerElement: this.element});
        } catch {
            // Cancelled.
            return;
        }
        const pending = new Pending('theme_snap/toc_footer:hideshowall');
        const ids = this._sections(state).map(section => section.id);
        await this.reactive.dispatch(hide ? 'sectionHide' : 'sectionShow', ids);
        this.element.focus();
        announce(done);
        pending.resolve();
    }
}

/**
 * Set up the footer's buttons.
 */
export const init = () => {
    const button = document.getElementById('snap-new-sections');
    if (!button || button.dataset.initialised) {
        return;
    }
    button.dataset.initialised = '1';
    button.addEventListener('click', () => openDialog(button));
    const hideshow = document.getElementById('snap-hideshow-sections');
    if (hideshow) {
        HideShowAll.init(hideshow);
    }
};
