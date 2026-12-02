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

/**
 * Similar to theme/boost/layout/drawers.php
 * Used to display the Course Index Drawer on Snap.
 *
 * @package    theme_snap
 * @copyright  2025 Copyright (c) 2024 Open LMS (https://www.openlms.net)
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

use theme_snap\local;
use theme_snap\renderables\course_toc_module;

defined('MOODLE_INTERNAL') || die();

global $CFG, $OUTPUT, $PAGE, $COURSE, $USER;

if (isloggedin()) {
    $courseindexopen = (get_user_preferences('drawer-open-index', true) == true);
} else {
    $courseindexopen = false;
}

$extraclasses = ['uses-drawers'];
if ($courseindexopen) {
    $extraclasses[] = 'drawer-open-index';
}

$bodyattributes = $OUTPUT->body_attributes($extraclasses);

// Load hidden TOC activities for this Course.
$hiddencmids = \theme_snap\toc_hidden::get_cmids_for_course((int) ($COURSE->id ?? 0));

$searchmodule = '';
$tocfooter = '';
$tocformat = ($COURSE->format == 'topics' || $COURSE->format == 'weeks');
// Add TOC search for Weeks & topics formats only.
if ($tocformat) {
    // Add snap activities for course index search.
    $coursetocmodules = get_modules($hiddencmids, !empty($snapactivitycourseindex));
    $tocmodules = (object)[
        'modules' => $coursetocmodules,
    ];
    $searchmodule = $OUTPUT->render_from_template('theme_snap/course_toc_module_search', $tocmodules);
    $canaddnewsection = has_capability('moodle/course:update', context_course::instance($PAGE->course->id));
} else {
    // Other course formats has its own way for adding sections.
    $canaddnewsection = false;
}
// The header: Course Dashboard, the search, then the heading. Create a new section at the foot, after the sections.
// On activity pages Course Dashboard opens the course page's.
$dashboardurl = empty($snapactivitycourseindex) ? '#coursetools'
    : (new moodle_url('/course/view.php', ['id' => $COURSE->id], 'coursetools'))->out(false);
$tocheading = $OUTPUT->render_from_template('theme_snap/course_toc_heading', [
    'dashboardurl' => $dashboardurl,
    'imgurltools' => $OUTPUT->image_url('course_dashboard', 'theme'),
    'search' => $searchmodule,
]);
// Not on activity pages: the new section's form is on the course page.
if ($canaddnewsection && empty($snapactivitycourseindex)) {
    // Create new sections: how many more the site's maximum allows (Moodle's own sub-sections don't count).
    $maxsections = (int) get_config('moodlecourse', 'maxsections') ?: 52;
    $numsections = count(get_fast_modinfo($COURSE)->get_listed_section_info_all()) - 1;
    // Hide all sections: how many of the activities course completion needs are in the sections it hides (all but
    // General, with Moodle's own sub-sections counted in the section they're in), so its confirmation can say so.
    // On a site whose course completion leaves out activities once they've been hidden for a while
    // (completion_rt_hidden_long_enough()), hiding them can complete learners, so it says that, and how long.
    require_once($CFG->libdir . '/completionlib.php');
    $hiddencriteria = 0;
    $completioninfo = new completion_info($COURSE);
    if ($completioninfo->is_enabled()) {
        $modinfo = get_fast_modinfo($COURSE);
        foreach ($completioninfo->get_criteria(COMPLETION_CRITERIA_TYPE_ACTIVITY) as $criterion) {
            $cm = $modinfo->cms[$criterion->moduleinstance] ?? null;
            if (!$cm) {
                continue;
            }
            $section = $cm->get_section_info();
            while ($section && $section->is_delegated()) {
                $section = $section->get_component_instance()?->get_parent_section();
            }
            if ($section && $section->section > 0) {
                $hiddencriteria++;
            }
        }
    }
    $completiondelay = function_exists('completion_rt_hidden_long_enough') && function_exists('completion_rt_delay')
        ? format_time(completion_rt_delay()) : '';
    $tocfooter = $OUTPUT->render_from_template('theme_snap/course_toc_footer', (object) [
        'canaddnewsection' => true,
        'imgurladdnewsection' => $OUTPUT->image_url('pencil', 'theme'),
        'maxnewsections' => max(0, $maxsections - $numsections),
        'hiddencriteria' => $hiddencriteria,
        'completiondelay' => $completiondelay,
    ]);
}

// Add progressbar to course Index.
$progressbar = $OUTPUT->render_from_template('theme_snap/course_toc_progress_bar',
    \theme_snap\local::get_course_completion_data($COURSE, $USER));

$courseindex = $progressbar . core_course_drawer() . $tocfooter;

// Pass hidden TOC activities list to JavaScript, and how sections show in the course index: folded into the section
// above, a line above (theme_snap/toc_sections), and whether this user can change that.
$tocsections = \theme_snap\toc_sections::get_for_course((int) ($COURSE->id ?? 0));
$tocsectionscanedit = !empty($COURSE->id) && has_capability('moodle/course:update', context_course::instance($COURSE->id));
$PAGE->requires->js_amd_inline("
    require(['core/config'], function(cfg) {
        cfg.hiddenTocActivities = " . json_encode($hiddencmids) . ";
        cfg.snapTocSections = " . json_encode((object) $tocsections) . ";
        cfg.snapTocCanEdit = " . json_encode($tocsectionscanedit) . ";
    });
");

if (!empty($snapactivitycourseindex)) {
    // Activity pages: just the drawer and its tab, closed to start with. See layout/default.php.
    echo $OUTPUT->render_from_template('theme_snap/activity_course_index', [
        'courseindexheading' => $tocheading,
        'courseindex' => $courseindex,
    ]);
} else {
    $templatecontext = [
        'iscourseindex' => true,
        // The panel always has its header (Course Dashboard, the heading), even in formats without Moodle's course
        // index (social, single activity), where its list is empty.
        'hascourseindex' => true,
        'courseindexheading' => $tocheading,
        'courseindex' => $courseindex,
        'courseindexopen' => $courseindexopen,
    ];
    echo local::reset_usertours_container(
        $OUTPUT->render_from_template('theme_boost/drawers', $templatecontext)
    );
    if ($courseindexopen) {
        // Size the open course index before the first paint, so it doesn't grow once the page's scripts load. This is
        // the same sum as fitCoursePageIndex() in amd/src/sidebar_menu.js, which takes over on scroll and resize:
        // keep the two the same. Course page only, and not on phones, where the panel opens from the sidebar.
        echo '<script>(function() {
            var d = document.getElementById("theme_boost-drawers-courseindex");
            var header = document.querySelector("header");
            if (!d || !header || !document.body.classList.contains("path-course-view")
                    || window.matchMedia("(max-width: 767.98px)").matches) {
                return;
            }
            var top = Math.max(0, header.getBoundingClientRect().bottom);
            var fit = window.innerHeight - Math.max(top, d.getBoundingClientRect().top);
            var list = d.querySelector("nav.courseindex");
            if (list) {
                var rem = parseFloat(window.getComputedStyle(document.documentElement).fontSize);
                fit = Math.max(fit, d.offsetHeight - list.offsetHeight + Math.min(list.scrollHeight, 6 * rem));
            }
            d.style.top = top + "px";
            d.style.height = d.style.maxHeight = Math.round(fit) + "px";
        })();</script>';
    }
}


/**
 * Get modules for course index search tool.
 * @param array $hiddencmids Activities hidden from the course index.
 * @param bool $onactivitypage On an activity page a result opens the activity; on the course page it scrolls to it.
 * @throws \core\exception\coding_exception
 */
function get_modules(array $hiddencmids, bool $onactivitypage = false) {
    global $OUTPUT, $PAGE;
    // If course does not have any sections then exit - note, module search is not supported in course formats
    // that don't have sections.
    $numsections = course_get_format($PAGE->course)->get_last_section_number();
    if (empty($numsections)) {
        return;
    }

    $modinfo = get_fast_modinfo($PAGE->course);
    $modules = [];

    foreach ($modinfo->get_cms() as $cm) {
        if ($cm->sectionnum > $numsections) {
            continue; // Module outside of number of sections.
        }
        if (!$cm->uservisible && (empty($cm->availableinfo))) {
            continue; // Hidden completely.
        }

        // Skip modules that are hidden in TOC.
        if (in_array($cm->id, $hiddencmids)) {
            continue;
        }

        $module = new course_toc_module();
        $module->cmid = $cm->id;
        $module->uservisible = $cm->uservisible;
        $module->modname = $cm->modname;
        $module->iconurl = $cm->get_icon_url();
        if ($cm->modname !== 'resource') {
            $module->srinfo = get_string('pluginname', $cm->modname);
        }
        $sectioninfo = $modinfo->get_section_info($cm->sectionnum);
        $targetsectionid = $sectioninfo ? $sectioninfo->id : $cm->sectionnum;
        // On the course page, open its section and scroll to it. On an activity page, open its own page, or for
        // one without a page (a label) the course page there.
        $coursepagehash = 'section-' . $targetsectionid . '&module-' . $cm->id;
        if (!$onactivitypage) {
            $module->url = '#' . $coursepagehash;
        } else if ($cm->url) {
            $module->url = $cm->url->out(false);
        } else {
            $module->url = (new moodle_url('/course/view.php', ['id' => $cm->course], $coursepagehash))->out(false);
        }

        $module->formattedname = $cm->get_formatted_name();
        $modules[] = $module;
    }
    return $modules;
}