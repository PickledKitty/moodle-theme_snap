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

defined('MOODLE_INTERNAL') || die();

require_once($CFG->dirroot.'/theme/snap/lib.php');

/**
 * Theme upgrade
 *
 * @package   theme_snap
 * @copyright Copyright (c) 2015 Open LMS (https://www.openlms.net)
 * @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

function xmldb_theme_snap_upgrade($oldversion) {
    global $DB;

    $dbman = $DB->get_manager();

    if ($oldversion < 2014080400) {
        if (get_config('core', 'theme') == 'snap') {
            set_config('deadlinestoggle', 0, 'theme_snap');
            set_config('messagestoggle', 0, 'theme_snap');
        }
        upgrade_plugin_savepoint(true, 2014080400, 'theme', 'snap');
    }

    if ($oldversion < 2014090900) {
        if (get_config('core', 'theme') == 'snap') {
            set_config('coursefootertoggle', 0, 'theme_snap');
        }
        upgrade_plugin_savepoint(true, 2014090900, 'theme', 'snap');
    }

    if ($oldversion < 2014110404) {
        theme_snap_process_site_coverimage();
        upgrade_plugin_savepoint(true, 2014110404, 'theme', 'snap');
    }

    if ($oldversion < 2016042900) {
        // Set default value for showing personal menu on login.
        if (get_config('core', 'theme') == 'snap') {
            set_config('personalmenulogintoggle', 0, 'theme_snap');
        }

        // Snap savepoint reached.
        upgrade_plugin_savepoint(true, 2016042900, 'theme', 'snap');
    }

    if ($oldversion < 2016042904) {
        // Define table theme_snap_course_favorites to be created.
        $table = new xmldb_table('theme_snap_course_favorites');

        // Adding fields to table theme_snap_course_favorites.
        $table->add_field('id', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, XMLDB_SEQUENCE, null);
        $table->add_field('courseid', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, null, null);
        $table->add_field('userid', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, null, null);
        $table->add_field('timefavorited', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, null, null);

        // Adding keys to table theme_snap_course_favorites.
        $table->add_key('primary', XMLDB_KEY_PRIMARY, array('id'));

        // Adding indexes to table theme_snap_course_favorites.
        $table->add_index('userid-courseid', XMLDB_INDEX_UNIQUE, array('userid', 'courseid'));

        // Conditionally launch create table for theme_snap_course_favorites.
        if (!$dbman->table_exists($table)) {
            $dbman->create_table($table);
        }

        // Snap savepoint reached.
        upgrade_plugin_savepoint(true, 2016042904, 'theme', 'snap');
    }

    if ($oldversion < 2016121309) {
        if (get_config('core', 'theme') === 'snap') {
            set_config('showcoursegradepersonalmenu', 0, 'theme_snap');
        }
        upgrade_plugin_savepoint(true, 2016121309, 'theme', 'snap');
    }

    if ($oldversion < 2017122801) {
        if (!is_null(get_config('theme_snap', 'hidenavblock'))) {
            unset_config('hidenavblock', 'theme_snap');
        }
        upgrade_plugin_savepoint(true, 2017122801, 'theme', 'snap');
    }

    if ($oldversion < 2019051501) {
        $favourites = $DB->get_records('theme_snap_course_favorites');
        foreach ($favourites as $key => $favourite) {
            $userid = $favourite->userid;
            $usercontext = \context_user::instance($userid, IGNORE_MISSING);
            $courseid = $favourite->courseid;
            $coursecontext = \context_course::instance($courseid, IGNORE_MISSING);
            if ($usercontext !== false && $coursecontext !== false) {
                $conditions = ['component' => 'core_course',
                    'itemtype' => 'courses',
                    'itemid' => $courseid,
                    'userid' => $userid,
                ];
                // Checks if the user already has marked as favourite that course via dashboard.
                if (!$DB->record_exists('favourite', $conditions)) {
                    $ufservice = \core_favourites\service_factory::get_service_for_user_context($usercontext);
                    $ufservice->create_favourite('core_course', 'courses', $courseid, $coursecontext);
                }
            }
        }
        upgrade_plugin_savepoint(true, 2019051501, 'theme', 'snap');
    }

    if ($oldversion < 2022042800) {
        unset_config('design_activity_chooser', 'theme_snap');
        upgrade_plugin_savepoint(true, 2022042800, 'theme', 'snap');
    }

    if ($oldversion < 2024020100) {
        if (!is_null(get_config('theme_snap', 'design_mod_page'))) {
            $previous = get_config('theme_snap', 'design_mod_page');
            set_config('behavior_mod_page', $previous, 'theme_snap');
            unset_config('design_mod_page', 'theme_snap');
        }
        upgrade_plugin_savepoint(true, 2024020100, 'theme', 'snap');
    }

    if ($oldversion < 2024030700) {
        unset_config('behavior_mod_page', 'theme_snap');
        upgrade_plugin_savepoint(true, 2024030700, 'theme', 'snap');
    }

    // Snap Personal Menu is now deprecated and will be completely removed in Moodle 4.5.
    if ($oldversion < 2025011002) {
        set_config('personalmenuenablepersonalmenu', 0, 'theme_snap');
        set_config('personalmenulogintoggle', 0, 'theme_snap');
        set_config('showcoursegradepersonalmenu', 0, 'theme_snap');
        upgrade_plugin_savepoint(true, 2025011002, 'theme', 'snap');
    }

    if ($oldversion < 2025041400) {
        unset_config('personalmenuenablepersonalmenu', 'theme_snap');
        unset_config('personalmenulogintoggle', 'theme_snap');
        unset_config('showcoursegradepersonalmenu', 'theme_snap');
        upgrade_plugin_savepoint(true, 2025041400, 'theme', 'snap');
    }

    if ($oldversion < 2025042100) {
        // Rename Personal menu settings.
        if (!is_null(get_config('theme_snap', 'personalmenuadvancedfeedsenable'))) {
            $previous = get_config('theme_snap', 'personalmenuadvancedfeedsenable');
            set_config('advancedfeedsenable', $previous, 'theme_snap');
            unset_config('personalmenuadvancedfeedsenable', 'theme_snap');
        }
        if (!is_null(get_config('theme_snap', 'personalmenuadvancedfeedsperpage'))) {
            $previous = get_config('theme_snap', 'personalmenuadvancedfeedsperpage');
            set_config('advancedfeedsperpage', $previous, 'theme_snap');
            unset_config('personalmenuadvancedfeedsperpage', 'theme_snap');
        }
        if (!is_null(get_config('theme_snap', 'personalmenuadvancedfeedslifetime'))) {
            $previous = get_config('theme_snap', 'personalmenuadvancedfeedslifetime');
            set_config('advancedfeedslifetime', $previous, 'theme_snap');
            unset_config('personalmenuadvancedfeedslifetime', 'theme_snap');
        }
        if (!is_null(get_config('theme_snap', 'personalmenurefreshdeadlines'))) {
            $previous = get_config('theme_snap', 'personalmenurefreshdeadlines');
            set_config('refreshdeadlines', $previous, 'theme_snap');
            unset_config('personalmenurefreshdeadlines', 'theme_snap');
        }
        upgrade_plugin_savepoint(true, 2025042100, 'theme', 'snap');
    }

    if ($oldversion < 2025111000) {
        // Remove snap settings related to Refactor of deprecated code.
        unset_config('leftnav', 'theme_snap');
        unset_config('displaydescription', 'theme_snap');
        unset_config('coursepartialrender', 'theme_snap');
        upgrade_plugin_savepoint(true, 2025111000, 'theme', 'snap');
    }

    if ($oldversion < 2025121900) {
        // Define table theme_snap_toc_hidden to be created.
        $table = new xmldb_table('theme_snap_toc_hidden');

        $table->add_field('id', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, XMLDB_SEQUENCE, null);
        $table->add_field('cmid', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, null, null);
        $table->add_field('timecreated', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, null, null);

        $table->add_key('primary', XMLDB_KEY_PRIMARY, array('id'));

        $table->add_index('cmid', XMLDB_INDEX_UNIQUE, array('cmid'));

        if (!$dbman->table_exists($table)) {
            $dbman->create_table($table);
        }

        upgrade_plugin_savepoint(true, 2025121900, 'theme', 'snap');
    }

    if ($oldversion < 2026112600) {
        // The feature spot titles' default orange, #ff7f41, was 2.5:1 on their white card; the new default, #b84a0f, is
        // 5.2:1. Sites still on the old default (saved when Snap was installed) get the new one.
        if (strtolower((string)get_config('theme_snap', 'feature_spot_title_color')) === '#ff7f41') {
            set_config('feature_spot_title_color', '#b84a0f', 'theme_snap');
            theme_reset_all_caches();
        }
        upgrade_plugin_savepoint(true, 2026112600, 'theme', 'snap');
    }

    if ($oldversion < 2026112601) {
        // Each feature spot's new Show checkbox: on, so the spots that show now still do. Saved here, since the
        // settings tab shows an unsaved checkbox as off, and saving the tab like that would hide every spot.
        foreach (['one', 'two', 'three', 'four', 'five', 'six'] as $spot) {
            if (get_config('theme_snap', "fs_{$spot}_show") === false) {
                set_config("fs_{$spot}_show", 1, 'theme_snap');
            }
        }
        upgrade_plugin_savepoint(true, 2026112601, 'theme', 'snap');
    }

    if ($oldversion < 2026113000) {
        // How sections show in the course index: folded into the section above, a line above them.
        $table = new xmldb_table('theme_snap_toc_sections');
        $table->add_field('id', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, XMLDB_SEQUENCE, null);
        $table->add_field('sectionid', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, null, null);
        $table->add_field('folded', XMLDB_TYPE_INTEGER, '1', null, XMLDB_NOTNULL, null, '0');
        $table->add_field('divider', XMLDB_TYPE_INTEGER, '1', null, XMLDB_NOTNULL, null, '0');
        $table->add_field('timemodified', XMLDB_TYPE_INTEGER, '10', null, XMLDB_NOTNULL, null, '0');
        $table->add_key('primary', XMLDB_KEY_PRIMARY, ['id']);
        $table->add_key('sectionid', XMLDB_KEY_FOREIGN_UNIQUE, ['sectionid'], 'course_sections', ['id']);
        if (!$dbman->table_exists($table)) {
            $dbman->create_table($table);
        }
        upgrade_plugin_savepoint(true, 2026113000, 'theme', 'snap');
    }

    if ($oldversion < 2026120200) {
        // Course cards now have their own card image, Moodle's Course image. Until now that was always also the cover
        // image, so each course's is marked as a copy of the cover, and its cards keep following the cover image.
        $contextids = $DB->get_fieldset_sql("SELECT DISTINCT contextid FROM {files}
            WHERE component = 'course' AND filearea = 'overviewfiles' AND filename <> '.'
                  AND " . $DB->sql_like('filename', ':raw', false, false, true), ['raw' => '%rawcoverimage%']);
        foreach ($contextids as $contextid) {
            $context = context::instance_by_id($contextid, IGNORE_MISSING);
            if ($context instanceof context_course) {
                \theme_snap\local::course_image_is_cover($context);
            }
        }
        upgrade_plugin_savepoint(true, 2026120200, 'theme', 'snap');
    }

    return true;
}
