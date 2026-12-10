# This file is part of Moodle - http://moodle.org/
#
# Moodle is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# Moodle is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with Moodle.  If not, see <http://www.gnu.org/licenses/>.
#
# Tests for the links on a line of their own in the page footer (Get the mobile app...): big enough to tap.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The page footer's links are big enough to tap
  In order to use the links at the foot of the page on a phone
  As a user
  I need each link on a line of its own to be at least 24 pixels tall

  @javascript @accessibility
  Scenario: Get the mobile app is at least 24 pixels tall on a narrow screen
    Given the following config values are set as admin:
      | enablemobilewebservice | 1 |
    And the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And I change window size to "640x900"
    When I am on the "C1" "enrolled users" page logged in as "admin"
    Then the "min-height" style of "#page-footer .mobilelink" should be "24px"
    And the "#page-footer" "css_element" should meet accessibility standards
