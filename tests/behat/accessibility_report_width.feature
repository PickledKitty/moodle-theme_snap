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
# Reports use the page's full width in Snap, and the forum summary report's Dates and Groups filters fit their panels.
#
# @package   theme_snap
# @copyright Copyright (c) 2026 Open LMS (https://www.openlms.net)
# @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: Reports in Snap use the full width of the page.

  Background:
    Given the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
      | student1 | Student   | 1        | student1@example.com |
    And the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activities" exist:
      | activity | name   | course | idnumber |
      | forum    | forum1 | C1     | forum1   |
    And the following "activities" exist:
      | activity | name   | course | idnumber | groupmode |
      | forum    | forum2 | C1     | forum2   | 2         |
    And the following "groups" exist:
      | name    | course | idnumber |
      | Group A | C1     | GA       |
      | Group B | C1     | GB       |
    And the following "group members" exist:
      | user     | group |
      | student1 | GA    |
    And the following forum discussions exist in course "Course 1":
      | user     | forum  | name        | message      |
      | student1 | forum1 | discussion1 | A first post |

  @javascript @accessibility
  Scenario: The forum summary report uses the full width, and its Dates filter has labels above the dates and a Save button
    Given I change window size to "large"
    And I am on the forum1 "forum activity" page logged in as teacher1
    And I click on "Reports" "link" in the "nav[aria-label='Activity menu']" "css_element"
    Then I should see "Forum summary report"
    And the element "#region-main" should fill its container's width
    When I click on "Dates" "button"
    Then "#filter-dates-popover" "css_element" should be visible
    And "Save" "button" should exist in the "#filter-dates-popover" "css_element"
    And the "#filter-dates-popover" "css_element" should meet accessibility standards
    # Escape closes the panel and puts focus back on its button.
    When I press the escape key
    Then "#filter-dates-popover" "css_element" should not be visible
    And the focused element is "#filter-dates-button" "css_element"
    When I click on "Dates" "button"
    And I click on "Save" "button" in the "#filter-dates-popover" "css_element"
    And "#filter-dates-popover" "css_element" should not be visible

  @javascript @accessibility
  Scenario: The forum summary report's Groups filter has buttons, and its button is named by the text it shows
    Given I change window size to "large"
    And I am on the forum2 "forum activity" page logged in as teacher1
    And I click on "Reports" "link" in the "nav[aria-label='Activity menu']" "css_element"
    When I click on "Groups" "button"
    Then "#filter-groups-popover" "css_element" should be visible
    And "Select all" "button" should exist in the "#filter-groups-popover" "css_element"
    And "Clear" "button" should exist in the "#filter-groups-popover" "css_element"
    And "Save" "button" should exist in the "#filter-groups-popover" "css_element"
    And "#filter-groups-popover .btn-link" "css_element" should not exist
    And the "aria-label" attribute of "#filter-groups-button" "css_element" should not be set
    And the "#filter-groups-popover" "css_element" should meet accessibility standards
    # Escape closes the panel and puts focus back on its button.
    When I press the escape key
    Then "#filter-groups-popover" "css_element" should not be visible
    And the focused element is "#filter-groups-button" "css_element"
    When I click on "Groups" "button"
    And I click on "Group A" "checkbox" in the "#filter-groups-popover" "css_element"
    And I click on "Save" "button" in the "#filter-groups-popover" "css_element"
    Then "Groups (1)" "button" should exist
