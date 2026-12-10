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

defined('MOODLE_INTERNAL') || die;// Main settings.
use theme_snap\admin_setting_configradiobuttons;

$snapsettings = new admin_settingpage('themesnapcoverdisplay', get_string('coverdisplay', 'theme_snap'));

$name = 'theme_snap/cover_image';
$heading = new \core\lang_string('poster', 'theme_snap');
$description = '';
$setting = new admin_setting_heading($name, $heading, $description);
$snapsettings->add($setting);

// Cover image file setting.
$name = 'theme_snap/poster';
$title = new \core\lang_string('poster', 'theme_snap');
$description = new \core\lang_string('posterdesc', 'theme_snap');
$opts = array('accepted_types' => array('.png', '.jpg', '.gif', '.webp', '.svg'));
$setting = new admin_setting_configstoredfile($name, $title, $description, 'poster', 0, $opts);
$setting->set_updatedcallback('theme_snap_process_site_coverimage');
$snapsettings->add($setting);

// The page header band's gradient, for pages without a cover image. Empty: the brand colour to a lighter shade of it.
$name = 'theme_snap/header_gradient_heading';
$heading = new \core\lang_string('headergradient', 'theme_snap');
$description = new \core\lang_string('headergradientdesc', 'theme_snap');
$snapsettings->add(new admin_setting_heading($name, $heading, $description));

foreach (['start', 'end'] as $end) {
    $name = 'theme_snap/headergradient' . $end;
    $title = new \core\lang_string('headergradient' . $end, 'theme_snap');
    $description = new \core\lang_string('headergradient' . $end . 'desc', 'theme_snap');
    $setting = new admin_setting_configcolourpicker($name, $title, $description, '', null, false);
    $setting->set_updatedcallback('theme_reset_all_caches');
    $snapsettings->add($setting);
}

// Cover carousel.
// What all the slides share is said once here, not under each slide: the image types (from the list the file pickers
// accept; Moodle's own lists of them are hidden on the slides, _themesettings.scss) and the image for small screens.
$opts = ['accepted_types' => ['.png', '.jpg', '.gif', '.webp', '.svg']];
$types = $opts['accepted_types'];
sort($types);
$name = 'theme_snap/cover_carousel_heading';
$heading = new \core\lang_string('covercarousel', 'theme_snap');
$description = get_string('covercarouseldescription', 'theme_snap') .
    \html_writer::tag('p', get_string('coverslidefiletypes', 'theme_snap', implode(', ', $types))) .
    \html_writer::tag('p', get_string('coverimagesmall_desc', 'theme_snap'));
$setting = new admin_setting_heading($name, $heading, $description);
$snapsettings->add($setting);

$name = 'theme_snap/cover_carousel';
$title = new \core\lang_string('covercarouselon', 'theme_snap');
$description = '';
$default = $unchecked;
$setting = new admin_setting_configcheckbox($name, $title, $description, $default, $checked, $unchecked);
$snapsettings->add($setting);

// Hero: tall photos with the title over them. Banner: each slide the shape of its image, for images that carry
// their own text.
$snapsettings->add(new admin_setting_configselect('theme_snap/cover_carousel_style',
    new \core\lang_string('covercarouselstyle', 'theme_snap'),
    new \core\lang_string('covercarouselstyle_desc', 'theme_snap'), 'hero', [
        'hero' => new \core\lang_string('covercarouselstylehero', 'theme_snap'),
        'banner' => new \core\lang_string('covercarouselstylebanner', 'theme_snap'),
    ]));

// Each slide's settings together, under its own heading: on wide screens the slides sit side by side, one column each
// (_themesettings.scss), and on narrow screens one after another.
foreach (['one', 'two', 'three'] as $number => $slide) {
    $snapsettings->add(new \theme_snap\admin_setting_subheading("theme_snap/slide_{$slide}_heading",
        new \core\lang_string('coverslide', 'theme_snap', $number + 1)));

    $snapsettings->add(new admin_setting_configstoredfile("theme_snap/slide_{$slide}_image",
        new \core\lang_string('coverimage', 'theme_snap'), '', "slide_{$slide}_image", 0, $opts));

    // Optional image for small screens (below 768px), shown there instead: explained in the carousel's description.
    $snapsettings->add(new admin_setting_configstoredfile("theme_snap/slide_{$slide}_image_small",
        new \core\lang_string('coverimagesmall', 'theme_snap'), '',
        "slide_{$slide}_image_small", 0, $opts));

    $snapsettings->add(new admin_setting_configtext_with_maxlength("theme_snap/slide_{$slide}_title",
        new \core\lang_string('title', 'theme_snap'), '', '', PARAM_RAW_TRIMMED, null, 60));

    $snapsettings->add(new admin_setting_configtext_with_maxlength("theme_snap/slide_{$slide}_subtitle",
        new \core\lang_string('subtitle', 'theme_snap'), '', '', PARAM_RAW_TRIMMED, null, 130));
}

$settings->add($snapsettings);
