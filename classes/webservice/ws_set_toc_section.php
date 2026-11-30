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

namespace theme_snap\webservice;

use core_external\external_api;
use core_external\external_value;
use core_external\external_function_parameters;
use core_external\external_single_structure;

/**
 * Turn a course index setting of a section on or off: folded into the section above, or a line above it.
 *
 * @package   theme_snap
 * @copyright 2026 PickledKitty
 * @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */
class ws_set_toc_section extends external_api {

    /**
     * @return external_function_parameters
     */
    public static function service_parameters() {
        return new external_function_parameters([
            'sectionid' => new external_value(PARAM_INT, 'Section ID'),
            'setting' => new external_value(PARAM_ALPHA, 'folded or divider'),
            'value' => new external_value(PARAM_BOOL, 'On or off'),
        ]);
    }

    /**
     * @return external_single_structure
     */
    public static function service_returns() {
        return new external_single_structure([
            'sectionid' => new external_value(PARAM_INT, 'Section ID'),
            'folded' => new external_value(PARAM_BOOL, 'Folded into the section above'),
            'divider' => new external_value(PARAM_BOOL, 'A line above it'),
        ]);
    }

    /**
     * Save the setting, for someone who can edit the course. Not for the course's first section (nothing is above it)
     * or Moodle's own sub-sections, which the course index already shows inside their section.
     *
     * @param int $sectionid
     * @param string $setting
     * @param bool $value
     * @return array
     */
    public static function service(int $sectionid, string $setting, bool $value): array {
        global $DB;
        $params = self::validate_parameters(self::service_parameters(),
            ['sectionid' => $sectionid, 'setting' => $setting, 'value' => $value]);

        $section = $DB->get_record('course_sections', ['id' => $params['sectionid']], '*', MUST_EXIST);
        $context = \context_course::instance($section->course);
        self::validate_context($context);
        require_capability('moodle/course:update', $context);

        if (!in_array($params['setting'], \theme_snap\toc_sections::FIELDS, true)) {
            throw new \invalid_parameter_exception('Unknown setting: ' . $params['setting']);
        }
        if ((int) $section->section === 0 || !empty($section->component)) {
            throw new \invalid_parameter_exception('Not for this section');
        }

        $settings = \theme_snap\toc_sections::set((int) $section->id, $params['setting'], $params['value']);
        return ['sectionid' => (int) $section->id] + $settings;
    }
}
