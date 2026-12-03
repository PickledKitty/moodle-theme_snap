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
use core_external\external_function_parameters;
use core_external\external_single_structure;
use core_external\external_value;
use theme_snap\local;

/**
 * A course's card image (Change card image, theme_snap/card_image): Moodle's own Course image, which every course card
 * shows, cropped to the card's shape. Without one the cards show the cover image (local::course_card_follows_cover()).
 *
 * @package   theme_snap
 * @copyright 2026 PickledKitty
 * @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */
class ws_card_image extends external_api {

    /**
     * Parameters.
     *
     * @return external_function_parameters
     */
    public static function execute_parameters(): external_function_parameters {
        return new external_function_parameters([
            'courseid' => new external_value(PARAM_INT, 'Course id'),
            'imagedata' => new external_value(PARAM_RAW, 'The cropped image, as a data: URL (JPEG or PNG)',
                VALUE_DEFAULT, ''),
            'deleteimage' => new external_value(PARAM_BOOL, 'Remove the card image, so the cards show the cover image',
                VALUE_DEFAULT, false),
        ]);
    }

    /**
     * Save or remove the card image.
     *
     * @param int $courseid
     * @param string $imagedata
     * @param bool $deleteimage
     * @return array
     */
    public static function execute(int $courseid, string $imagedata = '', bool $deleteimage = false): array {
        global $CFG;
        ['courseid' => $courseid, 'imagedata' => $imagedata, 'deleteimage' => $deleteimage] = self::validate_parameters(
            self::execute_parameters(), ['courseid' => $courseid, 'imagedata' => $imagedata, 'deleteimage' => $deleteimage]);
        if ($courseid == SITEID) {
            throw new \core\exception\invalid_parameter_exception('The site has no course cards');
        }
        $context = \context_course::instance($courseid);
        self::validate_context($context);
        require_capability('moodle/course:changesummary', $context);

        if ($deleteimage) {
            local::course_card_from_cover($context);
            return ['success' => true, 'imageurl' => ''];
        }

        // A JPEG or PNG image no bigger than the site allows.
        if (!preg_match('~^data:image/(jpeg|png);base64,(.+)$~s', $imagedata, $matches)) {
            throw new \core\exception\invalid_parameter_exception('The card image must be a JPEG or PNG image');
        }
        $bytes = base64_decode($matches[2], true);
        $info = $bytes === false ? false : @getimagesizefromstring($bytes);
        if (!$info || !in_array($info['mime'], ['image/jpeg', 'image/png'])) {
            throw new \core\exception\invalid_parameter_exception('The card image must be a JPEG or PNG image');
        }
        if (strlen($bytes) > get_max_upload_file_size($CFG->maxbytes)) {
            throw new \core\exception\moodle_exception('error:coverimageexceedsmaxbytes', 'theme_snap');
        }

        $fs = get_file_storage();
        $fs->delete_area_files($context->id, 'course', 'overviewfiles');
        $file = $fs->create_file_from_string(['contextid' => $context->id, 'component' => 'course',
            'filearea' => 'overviewfiles', 'itemid' => 0, 'filepath' => '/',
            'filename' => 'cardimage' . time() . ($info['mime'] === 'image/png' ? '.png' : '.jpg')], $bytes);
        \cache::make('core', 'course_image')->delete($courseid);
        local::course_card_clean_up($context);

        return ['success' => true, 'imageurl' => \moodle_url::make_pluginfile_url($context->id, 'course', 'overviewfiles',
            null, '/', $file->get_filename())->out(false)];
    }

    /**
     * Returns.
     *
     * @return external_single_structure
     */
    public static function execute_returns(): external_single_structure {
        return new external_single_structure([
            'success' => new external_value(PARAM_BOOL, 'Whether it was saved'),
            'imageurl' => new external_value(PARAM_URL, 'The card image, empty when the cards show the cover image'),
        ]);
    }
}
