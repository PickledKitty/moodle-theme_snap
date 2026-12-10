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
 * A heading one level below Moodle's setting headings (an H4 under their H3), for a group of settings within a
 * section, such as each slide's settings under Cover carousel. Not a setting: it saves nothing.
 *
 * @package   theme_snap
 * @copyright 2026 PickledKitty
 * @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */
class admin_setting_subheading extends \admin_setting_heading {
    /**
     * Subheading constructor.
     *
     * @param string $name unique name, 'theme_snap/mysetting': its id on the page is admin-mysetting
     * @param string|\lang_string $heading the heading text
     */
    public function __construct($name, $heading) {
        parent::__construct($name, $heading, '');
    }

    #[\Override]
    public function output_html($data, $query = '') {
        return \html_writer::div(\html_writer::tag('h4', highlight($query, $this->visiblename)),
            'snap-setting-subheading', ['id' => 'admin-' . $this->name]);
    }
}
