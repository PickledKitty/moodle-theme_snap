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

use theme_snap\webservice\ws_card_image;

defined('MOODLE_INTERNAL') || die();

global $CFG;
require_once($CFG->dirroot . '/backup/util/includes/backup_includes.php');
require_once($CFG->dirroot . '/backup/util/includes/restore_includes.php');
require_once($CFG->dirroot . '/course/lib.php');

/**
 * Card images: Moodle's Course image, which course cards show, kept apart from the cover image; the cards follow the
 * cover image until a course has a card image of its own.
 *
 * @package   theme_snap
 * @copyright 2026 PickledKitty
 * @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */
#[\PHPUnit\Framework\Attributes\CoversClass(local::class)]
#[\PHPUnit\Framework\Attributes\CoversClass(ws_card_image::class)]
final class card_image_test extends snap_base_test {

    /** @var string A small PNG, as the dialog sends it. */
    private const PNG = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAAKCAIAAAAsFXl4AAAACXBIWXMAAA7EAAAOxAGVKw4bAAAAGklEQVQokWM8YWTEQBvARCNzR40eNXqYGg0AT/wBQMeEGpMAAAAASUVORK5CYII=';

    /**
     * Set a course's cover image as Change cover image does, from a fixture.
     *
     * @param \stdClass $course
     * @param string $fixture
     * @return \stored_file The cover image
     */
    private function set_cover(\stdClass $course, string $fixture = 'bpd_bikes_640px.jpg'): \stored_file {
        global $CFG, $USER;
        $fs = get_file_storage();
        $draft = $fs->create_file_from_pathname(['contextid' => \context_user::instance($USER->id)->id,
            'component' => 'user', 'filearea' => 'draft', 'itemid' => file_get_unused_draft_itemid(), 'filepath' => '/',
            'filename' => $fixture], $CFG->dirroot . '/theme/snap/tests/fixtures/' . $fixture);
        $result = services\course::service()->setcoverimage(\context_course::instance($course->id), $fixture,
            $draft->get_itemid(), self::PNG);
        $this->assertTrue($result['success']);
        return local::course_coverimage($course->id, true);
    }

    /**
     * The name of the course's Course image, or null.
     *
     * @param \stdClass $course
     * @return string|null
     */
    private function course_image(\stdClass $course): ?string {
        $file = local::get_course_firstimage($course->id);
        return $file ? $file->get_filename() : null;
    }

    public function test_cards_follow_the_cover_until_a_card_image_is_set(): void {
        $this->resetAfterTest();
        $this->setAdminUser();
        $course = $this->getDataGenerator()->create_course();
        $context = \context_course::instance($course->id);

        // A cover image: the cards show a copy of it.
        $this->set_cover($course);
        $this->assertStringContainsString('rawcoverimage', $this->course_image($course));
        $this->assertTrue(local::course_card_follows_cover($context));

        // A card image of its own: the cards show it, and the cover stays.
        $result = ws_card_image::execute($course->id, self::PNG);
        $this->assertTrue($result['success']);
        $this->assertStringStartsWith('cardimage', $this->course_image($course));
        $this->assertFalse(local::course_card_follows_cover($context));
        $this->assertNotFalse(local::course_coverimage($course->id, true));

        // A new cover image doesn't change the card image.
        $this->set_cover($course, 'bpd_bikes_1000px.jpg');
        $this->assertStringStartsWith('cardimage', $this->course_image($course));

        // Removing the card image: the cards show the cover image again.
        ws_card_image::execute($course->id, '', true);
        $this->assertStringContainsString('rawcoverimage', $this->course_image($course));
        $this->assertTrue(local::course_card_follows_cover($context));
    }

    public function test_deleting_the_cover_keeps_a_card_image_of_its_own(): void {
        $this->resetAfterTest();
        $this->setAdminUser();
        $course = $this->getDataGenerator()->create_course();

        // Following the cover: both go.
        $this->set_cover($course);
        webservice\ws_cover_image::service(['courseshortname' => $course->shortname, 'deleteimage' => true]);
        $this->assertNull($this->course_image($course));

        // A card image of its own: it stays, and doesn't become the cover image.
        $this->set_cover($course);
        ws_card_image::execute($course->id, self::PNG);
        webservice\ws_cover_image::service(['courseshortname' => $course->shortname, 'deleteimage' => true]);
        $this->assertStringStartsWith('cardimage', $this->course_image($course));
        $this->assertFalse(local::course_coverimage_url($course->id));
    }

    public function test_saving_the_course_settings_keeps_the_cover_and_its_crop(): void {
        $this->resetAfterTest();
        $this->setAdminUser();
        $course = $this->getDataGenerator()->create_course();
        $context = \context_course::instance($course->id);
        $cover = $this->set_cover($course);
        $crop = local::course_coverimage($course->id);
        $this->assertEquals('croppedimage', $crop->get_filearea());

        update_course((object) ['id' => $course->id, 'fullname' => 'Renamed']);

        $this->assertEquals($cover->get_id(), local::course_coverimage($course->id, true)->get_id());
        $this->assertEquals($crop->get_id(), local::course_coverimage($course->id)->get_id());

        // Emptying the Course image there: the cards follow the cover image again.
        get_file_storage()->delete_area_files($context->id, 'course', 'overviewfiles');
        update_course((object) ['id' => $course->id, 'fullname' => 'Renamed again']);
        $this->assertStringContainsString('rawcoverimage', $this->course_image($course));
    }

    public function test_web_service_not_for_a_student(): void {
        $this->resetAfterTest();
        $course = $this->getDataGenerator()->create_course();
        $student = $this->getDataGenerator()->create_and_enrol($course, 'student');
        $this->setUser($student);
        $this->expectException(\required_capability_exception::class);
        ws_card_image::execute($course->id, self::PNG);
    }

    public function test_web_service_takes_only_images(): void {
        $this->resetAfterTest();
        $this->setAdminUser();
        $course = $this->getDataGenerator()->create_course();
        $this->expectException(\invalid_parameter_exception::class);
        ws_card_image::execute($course->id, 'data:image/png;base64,' . base64_encode('<?php echo 1;'));
    }

    public function test_cover_web_service_deletes_only_for_those_who_can_change_it(): void {
        $this->resetAfterTest();
        $this->setAdminUser();
        $course = $this->getDataGenerator()->create_course();
        $this->set_cover($course);
        $student = $this->getDataGenerator()->create_and_enrol($course, 'student');
        $this->setUser($student);
        try {
            webservice\ws_cover_image::service(['courseshortname' => $course->shortname, 'deleteimage' => true]);
            $this->fail('A student deleted the cover image');
        } catch (\required_capability_exception $e) {
            $this->assertNotFalse(local::course_coverimage($course->id, true));
        }
    }

    public function test_a_course_image_from_before_card_images_is_the_cover(): void {
        global $CFG;
        $this->resetAfterTest();
        $course = $this->getDataGenerator()->create_course();
        $context = \context_course::instance($course->id);
        // A Course image set in the course settings, which was always also the cover image.
        get_file_storage()->create_file_from_pathname(['contextid' => $context->id, 'component' => 'course',
            'filearea' => 'overviewfiles', 'itemid' => 0, 'filepath' => '/', 'filename' => 'bikes.jpg'],
            $CFG->dirroot . '/theme/snap/tests/fixtures/bpd_bikes_640px.jpg');
        $this->assertFalse(local::course_card_follows_cover($context));

        local::course_image_is_cover($context);

        $this->assertTrue(local::course_card_follows_cover($context));
        $this->assertNotFalse(local::course_coverimage_url($course->id));
    }

    public function test_backup_and_restore_keep_cover_and_card_apart(): void {
        global $CFG, $USER;
        $this->resetAfterTest();
        $this->setAdminUser();
        $CFG->backup_file_logger_level = \backup::LOG_NONE;
        $course = $this->getDataGenerator()->create_course();
        $cover = $this->set_cover($course);
        ws_card_image::execute($course->id, self::PNG);

        // A full backup file, as a teacher makes and restores (an import leaves out the Course image).
        $bc = new \backup_controller(\backup::TYPE_1COURSE, $course->id, \backup::FORMAT_MOODLE,
            \backup::INTERACTIVE_NO, \backup::MODE_GENERAL, $USER->id);
        $bc->execute_plan();
        $file = $bc->get_results()['backup_destination'];
        $bc->destroy();
        $backupid = 'cardimage';
        $file->extract_to_pathname(get_file_packer('application/vnd.moodle.backup'),
            make_backup_temp_directory($backupid));
        $newcourseid = \restore_dbops::create_new_course('Copy', 'copy', $course->category);
        $rc = new \restore_controller($backupid, $newcourseid, \backup::INTERACTIVE_NO, \backup::MODE_GENERAL,
            $USER->id, \backup::TARGET_NEW_COURSE);
        $this->assertTrue($rc->execute_precheck());
        $rc->execute_plan();
        $rc->destroy();

        $newcourse = get_course($newcourseid);
        $this->assertStringStartsWith('cardimage', $this->course_image($newcourse));
        $newcover = local::course_coverimage($newcourseid, true);
        $this->assertNotFalse($newcover);
        $this->assertEquals($cover->get_contenthash(), $newcover->get_contenthash());
        $this->assertEquals('croppedimage', local::course_coverimage($newcourseid)->get_filearea());
    }
}
