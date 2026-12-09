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
# Tests for the Recent activity page (course/recent.php): each activity says how many updates it has, with its updates
# in a list under it, and the Since date says where it starts.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The Recent activity page shows which activities have updates
  In order to find what has changed in my course
  As a teacher
  I need each activity to say how many updates it has, with its updates under it

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | initsections |
      | Course 1 | C1        | 0        | 1            |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
      | student1 | Student   | 1        | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activities" exist:
      | activity | name        | course | idnumber | section |
      | forum    | Class forum | C1     | forum1   | 1       |
      | assign   | Essay       | C1     | assign1  | 1       |
    And the following forum discussions exist in course "Course 1":
      | user     | forum       | name        | message      |
      | student1 | Class forum | discussion1 | A first post |
    And I am on the "C1" "Course" page logged in as "teacher1"
    And I click on "Show more..." "link" in the "#snap-course-footer" "css_element"

  @javascript @accessibility
  Scenario: By course, each activity says how many updates it has, with its updates in a list under it
    Then I should see "1 update" in the "//li[contains(@class, 'snap-recent-row')][a[normalize-space()='Class forum']]" "xpath_element"
    And "discussion1" "link" should exist in the "//li[contains(@class, 'snap-recent-row')][a[normalize-space()='Class forum']]/ul[contains(@class, 'snap-recent-updates')]/li" "xpath_element"
    And I should see "No updates" in the "//li[contains(@class, 'snap-recent-row')][a[normalize-space()='Essay']]" "xpath_element"
    And "//li[contains(@class, 'snap-recent-row')][a[normalize-space()='Essay']]/ul" "xpath_element" should not exist
    # Each icon in its activity's purpose colour.
    And "//li[contains(@class, 'snap-recent-row')][a[normalize-space()='Class forum']][contains(@class, 'activity-collaboration')]" "xpath_element" should exist
    # The type is written beside the icon, so the icon has no text of its own.
    And ".snap-recent-row > img.icon[alt='']" "css_element" should exist
    And I should see "Starts at your last visit to this course" in the "#snap-recent-since-help" "css_element"
    And the "aria-describedby" attribute of "#id_date" "css_element" should contain "snap-recent-since-help"
    And the page should meet accessibility standards

  @javascript @accessibility
  Scenario: By date, the updates are a list
    When I click on "Show more..." "link" in the "#id_filters" "css_element"
    And I set the field "Sort by" to "Date - most recent first"
    And I press "Show recent activity"
    Then "discussion1" "link" should exist in the "#region-main ul.snap-recent-bydate > li" "css_element"
    And "#region-main .generalbox > li" "css_element" should not exist
    And the page should meet accessibility standards
