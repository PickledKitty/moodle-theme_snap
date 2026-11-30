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

use theme_snap\webservice\ws_set_toc_section;

defined('MOODLE_INTERNAL') || die();

global $CFG;
require_once($CFG->dirroot . '/backup/util/includes/backup_includes.php');
require_once($CFG->dirroot . '/backup/util/includes/restore_includes.php');
require_once($CFG->dirroot . '/course/lib.php');

/**
 * How sections show in the course index: saving them, who can change them, cleaning up, and backup and restore.
 *
 * @package   theme_snap
 * @copyright 2026 PickledKitty
 * @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */
#[\PHPUnit\Framework\Attributes\CoversClass(toc_sections::class)]
#[\PHPUnit\Framework\Attributes\CoversClass(ws_set_toc_section::class)]
final class toc_sections_test extends snap_base_test {

    /**
     * A course with three sections after the first, and their ids by number.
     *
     * @return array{0: \stdClass, 1: int[]}
     */
    private function course_with_sections(): array {
        global $DB;
        $course = $this->getDataGenerator()->create_course(['numsections' => 3, 'initsections' => 1]);
        $ids = $DB->get_records_menu('course_sections', ['course' => $course->id], 'section', 'section, id');
        return [$course, array_map('intval', $ids)];
    }

    public function test_set_and_get(): void {
        $this->resetAfterTest();
        [$course, $ids] = $this->course_with_sections();

        $this->assertSame([], toc_sections::get_for_course($course->id));
        $this->assertSame(['folded' => true, 'divider' => false], toc_sections::set($ids[2], 'folded', true));
        $this->assertSame(['folded' => true, 'divider' => true], toc_sections::set($ids[2], 'divider', true));
        $this->assertSame([$ids[2] => ['folded' => true, 'divider' => true]], toc_sections::get_for_course($course->id));
    }

    public function test_a_section_with_neither_keeps_no_record(): void {
        global $DB;
        $this->resetAfterTest();
        [, $ids] = $this->course_with_sections();

        toc_sections::set($ids[1], 'divider', true);
        toc_sections::set($ids[1], 'divider', false);
        $this->assertFalse($DB->record_exists('theme_snap_toc_sections', ['sectionid' => $ids[1]]));
    }

    public function test_settings_stay_with_their_course(): void {
        $this->resetAfterTest();
        [$course1, $ids1] = $this->course_with_sections();
        [$course2] = $this->course_with_sections();

        toc_sections::set($ids1[3], 'folded', true);
        $this->assertSame([], toc_sections::get_for_course($course2->id));
        $this->assertArrayHasKey($ids1[3], toc_sections::get_for_course($course1->id));
    }

    public function test_unknown_setting(): void {
        $this->resetAfterTest();
        [, $ids] = $this->course_with_sections();
        $this->expectException(\coding_exception::class);
        toc_sections::set($ids[1], 'colour', true);
    }

    public function test_web_service_for_an_editing_teacher(): void {
        $this->resetAfterTest();
        [$course, $ids] = $this->course_with_sections();
        $teacher = $this->getDataGenerator()->create_and_enrol($course, 'editingteacher');
        $this->setUser($teacher);

        $result = ws_set_toc_section::service($ids[2], 'folded', true);
        $result = \core_external\external_api::clean_returnvalue(ws_set_toc_section::service_returns(), $result);
        $this->assertSame(['sectionid' => $ids[2], 'folded' => true, 'divider' => false], $result);
    }

    public function test_web_service_not_for_a_student(): void {
        $this->resetAfterTest();
        [$course, $ids] = $this->course_with_sections();
        $this->setUser($this->getDataGenerator()->create_and_enrol($course, 'student'));

        $this->expectException(\required_capability_exception::class);
        ws_set_toc_section::service($ids[2], 'folded', true);
    }

    public function test_web_service_not_for_the_first_section(): void {
        $this->resetAfterTest();
        [$course, $ids] = $this->course_with_sections();
        $this->setUser($this->getDataGenerator()->create_and_enrol($course, 'editingteacher'));

        $this->expectException(\invalid_parameter_exception::class);
        ws_set_toc_section::service($ids[0], 'folded', true);
    }

    public function test_deleting_a_section_forgets_it(): void {
        global $DB;
        $this->resetAfterTest();
        [$course, $ids] = $this->course_with_sections();
        toc_sections::set($ids[3], 'folded', true);

        course_delete_section($course, 3);
        $this->assertFalse($DB->record_exists('theme_snap_toc_sections', ['sectionid' => $ids[3]]));
    }

    public function test_deleting_a_course_forgets_its_sections(): void {
        global $DB;
        $this->resetAfterTest();
        [$course, $ids] = $this->course_with_sections();
        [, $otherids] = $this->course_with_sections();
        toc_sections::set($ids[2], 'divider', true);
        toc_sections::set($otherids[2], 'divider', true);

        delete_course($course, false);
        $this->assertFalse($DB->record_exists('theme_snap_toc_sections', ['sectionid' => $ids[2]]));
        $this->assertTrue($DB->record_exists('theme_snap_toc_sections', ['sectionid' => $otherids[2]]));
    }

    public function test_backup_and_restore(): void {
        global $CFG, $DB, $USER;
        $this->resetAfterTest();
        $this->setAdminUser();
        $CFG->backup_file_logger_level = \backup::LOG_NONE;
        [$course, $ids] = $this->course_with_sections();
        toc_sections::set($ids[2], 'folded', true);
        toc_sections::set($ids[3], 'divider', true);

        $bc = new \backup_controller(\backup::TYPE_1COURSE, $course->id, \backup::FORMAT_MOODLE,
            \backup::INTERACTIVE_NO, \backup::MODE_IMPORT, $USER->id);
        $backupid = $bc->get_backupid();
        $bc->execute_plan();
        $bc->destroy();

        $newcourseid = \restore_dbops::create_new_course($course->fullname . ' copy', $course->shortname . '_copy',
            $course->category);
        $rc = new \restore_controller($backupid, $newcourseid, \backup::INTERACTIVE_NO, \backup::MODE_IMPORT,
            $USER->id, \backup::TARGET_NEW_COURSE);
        $this->assertTrue($rc->execute_precheck());
        $rc->execute_plan();
        $rc->destroy();

        $newids = $DB->get_records_menu('course_sections', ['course' => $newcourseid], 'section', 'section, id');
        $this->assertSame([
            (int) $newids[2] => ['folded' => true, 'divider' => false],
            (int) $newids[3] => ['folded' => false, 'divider' => true],
        ], toc_sections::get_for_course($newcourseid));
    }
}
