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
# Tests for the course page's JavaScript: filters get the content of a page resource opened with Read more, and the
# deprecated core_course/actions module isn't loaded when editing is off.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap
Feature: The course page's JavaScript uses Moodle's current modules
  In order to have filters work on content that loads into the course page, without deprecation warnings
  As a user
  I need Snap to tell filters about the loaded content and not to load deprecated modules

  Background:
    Given the following "courses" exist:
      | fullname | shortname | format | category | initsections |
      | Course 1 | C1        | topics | 0        | 1            |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
      | student1 | Student   | One      | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following config values are set as admin:
      | lazyload_mod_page | 1 | theme_snap |
    And the following "activities" exist:
      | activity | course | idnumber | name       | intro       | content       |
      | page     | C1     | page1    | Test page1 | Test page 1 | page content1 |

  @javascript
  Scenario: Filters are told about a page resource's content when Read more loads it
    Given I am on the "C1" "Course" page logged in as "student1"
    And I start watching for filter content updates
    When I click on "button.pagemod-readmore" "css_element"
    And I wait until "#pagemod-content-container" "css_element" is visible
    Then I should see "page content1"
    And filters should have been told about ".pagemod-content"

  @javascript
  Scenario: With editing off, the course page doesn't load core_course/actions
    When I am on the "C1" "Course" page logged in as "teacher1"
    Then the "core_course/actions" JavaScript module should not be loaded
