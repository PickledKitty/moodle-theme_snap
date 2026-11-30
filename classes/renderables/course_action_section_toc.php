<?php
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

namespace theme_snap\renderables;

use context_course;
use section_info;

/**
 * A section menu item that turns one of the section's course index settings on or off (theme_snap/toc_sections, which
 * also handles the click). Its text says what it will do; the other text shows once it's done.
 *
 * @package   theme_snap
 * @copyright 2026 PickledKitty
 * @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */
abstract class course_action_section_toc extends course_action_section_base {

    /** @var string The setting: folded or divider. */
    protected const SETTING = '';

    /** @var string The menu item's data-action while the setting is off; while on, snapTocUnfold or snapTocUndivider. */
    protected const ACTION = '';

    /** @var string[] The language strings: [turn on, turn off]. */
    protected const STRINGS = [];

    /** @var array The settings of each course's sections, by course id: read once for all of its menus. */
    protected static array $settings = [];

    /**
     * Constructor.
     *
     * @param \stdClass $course
     * @param section_info $section
     * @param bool $onsectionpage
     */
    public function __construct($course, section_info $section, $onsectionpage = false) {
        // Not for Moodle's own sub-sections, which the course index already shows inside their section.
        if (!empty($section->component) || !has_capability('moodle/course:update', context_course::instance($course->id))) {
            return;
        }
        if (!isset(self::$settings[$course->id])) {
            self::$settings[$course->id] = \theme_snap\toc_sections::get_for_course($course->id);
        }
        $on = !empty(self::$settings[$course->id][$section->id][static::SETTING]);
        $this->class = 'snap-' . strtolower(substr(static::ACTION, 4));
        $this->title = get_string(static::STRINGS[0], 'theme_snap');
        $this->untitle = get_string(static::STRINGS[1], 'theme_snap');
        $this->dataaction = $on ? 'snapTocUn' . strtolower(substr(static::ACTION, 7)) : static::ACTION;
        $this->dataid = $section->id;
        $this->ariapressed = '';
        $this->arialabel = '';
        // Handled by script; the template shows items that have a url.
        $this->url = '#';
    }
}
