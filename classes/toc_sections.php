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

namespace theme_snap;

/**
 * How sections show in the course index (theme_snap_toc_sections): folded into the section above, so they open and
 * close with it, and a line above them. Only the course index changes: the sections themselves, their names and the
 * course page stay as they are.
 *
 * @package   theme_snap
 * @copyright 2026 PickledKitty
 * @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */
final class toc_sections {

    /** @var string[] The settings a section can have. */
    public const FIELDS = ['folded', 'divider'];

    /**
     * The course's sections that have a setting, by section id.
     *
     * @param int $courseid
     * @return array<int, array{folded: bool, divider: bool}>
     */
    public static function get_for_course(int $courseid): array {
        global $DB;
        if ($courseid <= 0) {
            return [];
        }
        $records = $DB->get_records_sql(
            "SELECT t.sectionid, t.folded, t.divider
               FROM {theme_snap_toc_sections} t
               JOIN {course_sections} cs ON cs.id = t.sectionid
              WHERE cs.course = :courseid",
            ['courseid' => $courseid]
        );
        $sections = [];
        foreach ($records as $record) {
            $sections[(int) $record->sectionid] = [
                'folded' => (bool) $record->folded,
                'divider' => (bool) $record->divider,
            ];
        }
        return $sections;
    }

    /**
     * Turn one of a section's settings on or off. A section with neither keeps no record.
     *
     * @param int $sectionid
     * @param string $field folded or divider
     * @param bool $value
     * @return array{folded: bool, divider: bool} The section's settings now.
     */
    public static function set(int $sectionid, string $field, bool $value): array {
        global $DB;
        if (!in_array($field, self::FIELDS, true)) {
            throw new \coding_exception("Unknown course index section setting: $field");
        }
        $record = $DB->get_record('theme_snap_toc_sections', ['sectionid' => $sectionid]);
        $settings = [
            'folded' => (bool) ($record->folded ?? false),
            'divider' => (bool) ($record->divider ?? false),
        ];
        $settings[$field] = $value;
        self::save($sectionid, $settings['folded'], $settings['divider']);
        return $settings;
    }

    /**
     * Save a section's settings (from a restore, or set() above).
     *
     * @param int $sectionid
     * @param bool $folded
     * @param bool $divider
     */
    public static function save(int $sectionid, bool $folded, bool $divider): void {
        global $DB;
        $record = $DB->get_record('theme_snap_toc_sections', ['sectionid' => $sectionid]);
        if (!$folded && !$divider) {
            if ($record) {
                $DB->delete_records('theme_snap_toc_sections', ['id' => $record->id]);
            }
            return;
        }
        $data = ['sectionid' => $sectionid, 'folded' => (int) $folded, 'divider' => (int) $divider,
            'timemodified' => time()];
        if ($record) {
            $DB->update_record('theme_snap_toc_sections', ['id' => $record->id] + $data);
        } else {
            $DB->insert_record('theme_snap_toc_sections', $data);
        }
    }

    /**
     * Forget a deleted section's settings.
     *
     * @param int $sectionid
     */
    public static function delete_section(int $sectionid): void {
        global $DB;
        $DB->delete_records('theme_snap_toc_sections', ['sectionid' => $sectionid]);
    }

    /**
     * Forget the settings of sections that no longer exist (after a course is deleted).
     */
    public static function delete_orphans(): void {
        global $DB;
        $DB->delete_records_select('theme_snap_toc_sections',
            'NOT EXISTS (SELECT 1 FROM {course_sections} cs WHERE cs.id = {theme_snap_toc_sections}.sectionid)');
    }
}
