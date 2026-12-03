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
 *
 * Course index main component.
 * Override Core behavior from course/format/amd/src/local/content.js
 *
 * @module     theme_snap/courseformat/content
 * @copyright Copyright (c) 2026 Open LMS
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

import BaseSectionComponent from 'core_courseformat/local/content';
import {getCurrentCourseEditor} from 'core_courseformat/courseeditor';
import Section from 'theme_snap/courseformat/content/section';
import CmItem from 'core_courseformat/local/content/section/cmitem';
import Fragment from 'core/fragment';
import Pending from 'core/pending';
import Config from 'core/config';
import Templates from 'core/templates';
import {debounce} from 'core/utils';
import {add as addToast} from 'core/toast';
import {getString} from 'core/str';

class SnapCmItem extends CmItem {
    /**
     * Override configDragDrop to keep activities static when the real Edit Mode is off.
     *
     * The front page simulates edit mode so AJAX control menu actions work with the
     * Edit Mode toggle off, but activities must not be draggable then.
     *
     * @param {number} cmid course module id
     */
    configDragDrop(cmid) {
        if (!document.body.classList.contains('editing')) {
            this.id = cmid;
            return;
        }
        super.configDragDrop(cmid);
    }
}

export default class Component extends BaseSectionComponent {

    /**
     * Override static init to ensure it creates an instance of THIS class.
     *
     * @param {string} target the DOM main element or its ID
     * @param {object} selectors optional CSS selector overrides
     * @param {number} sectionReturn the section number of the displayed page
     * @param {number} pageSectionId the section ID of the displayed page
     * @return {Component}
     */
    static init(target, selectors, sectionReturn, pageSectionId) {
        let element = document.querySelector(target);
        if (!element) {
            element = document.getElementById(target);
        }

        if (!element) {
            return null;
        }

        // If already initialized, return.
        if (element?.dataset.initialized) {
            return null;
        }

        // Mark the element as initialized to avoid re-start of reactive component.
        element.dataset.initialized = true;
        return new Component({
            element: element,
            reactive: getCurrentCourseEditor(),
            selectors,
            sectionReturn,
            pageSectionId,
        });
    }

    /**
     * Override Constructor hook.
     *
     * @param {Object} descriptor the component descriptor
     */
    create(descriptor) {
        super.create(descriptor);

        const isTopics = document.body.classList.contains('format-topics');
        const isWeeks = document.body.classList.contains('format-weeks');
        if (isTopics || isWeeks) {
            // Change Selector according to Snap HTML structure in weeks and topics formats.
            this.selectors.SECTION = ".single-section > ul li[data-for='section']";
        }
    }
    /**
     * Reload a section whose visibility changed, if it's on the page. Snap's course page has only some of the course's
     * sections, and core leaves its pending reload open for one that isn't (hiding all sections from the course
     * index's footer changes them all); a section not on the page is fetched as it is when it's shown.
     *
     * @param {Object} param
     * @param {Object} param.element the section's state
     */
    _reloadSection(param) {
        if (!this.getElement(this.selectors.SECTION, param.element.id)) {
            return;
        }
        super._reloadSection(param);
    }

    /**
     * Also re-draw what a change in availability affects: a section whose restrictions changed, and an activity that
     * the user can now open or no longer can (its card, its Mark as done button, its "Not available unless").
     * Activities new to a section's list are added by core. The course index updates its own lock icons.
     *
     * @returns {Array} of watchers
     */
    getWatchers() {
        const watchers = super.getWatchers();
        if (!this.reactive.supportComponents) {
            return watchers;
        }
        return [
            ...watchers,
            {watch: `section.hasrestrictions:updated`, handler: ({element}) => {
                this._availabilityChanged(element.title, !element.hasrestrictions);
                this._reloadSectionSoon(element.id);
            }},
            {watch: `cm.uservisible:updated`, handler: ({element}) => {
                this._availabilityChanged(element.name, element.uservisible);
                this._reloadSectionSoon(element.sectionid);
            }},
            {watch: `cm.hascmrestrictions:updated`, handler: ({element}) => this._reloadSectionSoon(element.sectionid)},
        ];
    }

    /**
     * Note a section or activity that a completion has just made available or unavailable, to announce them together
     * once their sections are re-drawn (_reloadSectionSoon). Only after a completion (_completionHandler), not when a
     * teacher changes the restrictions.
     *
     * @param {String} name The section's or activity's name
     * @param {Boolean} available
     */
    _availabilityChanged(name, available) {
        if (this.availabilityChanges) {
            this.availabilityChanges[available ? 'available' : 'unavailable'].push(name);
        }
    }

    /**
     * Re-draw a section once for all the availability changes in it. The whole section, not the activity: core's
     * activity fragment refuses an activity the user can't open, so one that's locked again can't be re-drawn alone.
     *
     * @param {Number} sectionId
     */
    _reloadSectionSoon(sectionId) {
        this.sectionsToReload = this.sectionsToReload ?? new Set();
        this.sectionsToReload.add(sectionId);
        this.reloadSectionsSoon = this.reloadSectionsSoon ?? debounce(() => {
            const ids = [...this.sectionsToReload];
            this.sectionsToReload.clear();
            ids.map(id => this.reactive.state.section.get(id))
                .filter(section => section)
                .forEach(section => {
                    // Focus goes back to what had it once the section is re-drawn (_indexContents).
                    const focused = document.activeElement;
                    if (this.getElement(this.selectors.SECTION, section.id)?.contains(focused)) {
                        this.refocus = focused.dataset.cmid && focused.dataset.action
                            ? `[data-action="${focused.dataset.action}"][data-cmid="${focused.dataset.cmid}"]`
                            : (focused.id ? `#${CSS.escape(focused.id)}` : null);
                    }
                    this._reloadSection({element: section});
                });
            this._announceAvailability();
        }, 200, {pending: true});
        this.reloadSectionsSoon();
    }

    /**
     * A manual completion that other activities or sections depend on. Core reloads the whole page for it
     * (core_course/view), which loses the learner's place, so it stops here: the course's state is fetched again, and
     * the watchers above re-draw what it unlocked or locked. Core re-draws the button without saying it has dependants
     * (data-withavailability), so they're remembered from its first toggle.
     *
     * @param {CustomEvent} event core_course:manualcompletiontoggled
     */
    _completionHandler(event) {
        super._completionHandler(event);
        // Core replaces the button that was pressed, and focus with it: back to the new one.
        if (!document.activeElement || document.activeElement === document.body) {
            event.target.focus?.();
        }
        const cmid = Number(event.detail?.cmid);
        if (parseInt(event.detail?.withAvailability)) {
            this.cmsWithDependants = this.cmsWithDependants ?? new Set();
            this.cmsWithDependants.add(cmid);
        }
        if (this.cmsWithDependants?.has(cmid)) {
            event.stopPropagation();
            this.availabilityChanges = {available: [], unavailable: []};
            this.reactive.dispatch('courseState');
        }
    }

    /**
     * Say what a completion made available or unavailable, in a toast (a live region, so screen readers hear it too).
     */
    async _announceAvailability() {
        const changes = this.availabilityChanges;
        this.availabilityChanges = null;
        if (!changes) {
            return;
        }
        // Names come from the course's state as HTML (formatted names).
        const text = html => {
            const div = document.createElement('div');
            div.innerHTML = html;
            return div.textContent.trim();
        };
        for (const [key, names] of Object.entries({nowavailable: changes.available, nolongeravailable: changes.unavailable})) {
            if (names.length) {
                addToast(await getString(key, 'theme_snap', names.map(text).join(', ')));
            }
        }
    }

    /**
     * Override _scrollHandler to do nothing, so it does not make Weird jumps in the course while navigating.
     */
    _scrollHandler() {
        return;
    }

    _indexContents() {
        // A section re-drawn with the focus in it (_reloadSectionSoon): focus goes to the same control in the new one.
        if (this.refocus && (!document.activeElement || document.activeElement === document.body)) {
            const target = this.element.querySelector(this.refocus);
            if (target) {
                this.refocus = null;
                target.focus();
            }
        }
        // Let's use our Snap Section to use our CSS selectors.
        this._scanIndex(
            this.selectors.SECTION,
            this.sections,
            (item) => {
                return new Section(item);
            }
        );

        // Using Snap CmItem to disable drag and drop when the real Edit Mode is off.
        this._scanIndex(
            this.selectors.CM,
            this.cms,
            (item) => {
                return new SnapCmItem(item);
            }
        );
    }
    /**
     * Override _getDebouncedReloadCm, so it calls theme_snap_courseformat_output_fragment_cmitem instead of core one.
     * Only for FrontPage.
     *
     * Generate or get a reload CM debounced function.
     * @param {Number} cmId
     * @returns {Function} the debounced reload function
     */
    _getDebouncedReloadCm(cmId) {
        const onHomePage = document.getElementById('page-site-index');
        if (!onHomePage) {
            return super._getDebouncedReloadCm(cmId);
        }
        const pendingKey = `courseformat/content:reloadCm_${cmId}`;
        let debouncedReload = this.debouncedReloads.get(pendingKey);
        if (debouncedReload) {
            return debouncedReload;
        }
        const reload = () => {
            const pendingReload = new Pending(pendingKey);
            this.debouncedReloads.delete(pendingKey);
            const cmitem = this.getElement(this.selectors.CM, cmId);
            if (!cmitem) {
                return pendingReload.resolve();
            }
            const promise = Fragment.loadFragment(
                'theme_snap',
                'cmitem',
                Config.courseContextId,
                {
                    id: cmId,
                    courseid: Config.courseId,
                    sr: this.reactive?.sectionReturn ?? null,
                    pagesectionid: this.reactive?.pageSectionId ?? null,
                }
            );
            promise.then((html, js) => {
                // Other state change can reload the CM or the section before this one.
                if (!document.contains(cmitem)) {
                    pendingReload.resolve();
                    return false;
                }
                Templates.replaceNode(cmitem, html, js);
                this._indexContents();
                pendingReload.resolve();
                return true;
            }).catch(() => {
                pendingReload.resolve();
            });
            return pendingReload;
        };
        debouncedReload = debounce(
            reload,
            200,
            {
                cancel: true, pending: true
            }
        );
        this.debouncedReloads.set(pendingKey, debouncedReload);
        return debouncedReload;
    }
}